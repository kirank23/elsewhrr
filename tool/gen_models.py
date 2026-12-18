#!/usr/bin/env python3
"""Generates Dart enums + freezed models + the mock table registry from
supabase/migrations/0001_init.sql, so the models always match the schema.

Run from the repo root:  python3 tool/gen_models.py
Then:                     dart run build_runner build -d
"""
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SQL = open(os.path.join(ROOT, 'supabase/migrations/0001_init.sql')).read()
MODELS_DIR = os.path.join(ROOT, 'lib/data/models')
ENUMS_DIR = os.path.join(ROOT, 'lib/data/enums')
MOCK_DIR = os.path.join(ROOT, 'lib/data/mock')

# Table class names. Singular PascalCase of the table, except where the name
# would clash with a Flutter SDK class (see DECISIONS.md).
CLASS_NAMES = {
    'profiles': 'Profile', 'user_roles': 'UserRole', 'devices': 'Device',
    'emergency_contacts': 'EmergencyContact', 'cities': 'City',
    'neighbourhoods': 'Neighbourhood', 'host_applications': 'HostApplication',
    'hosts': 'Host', 'categories': 'ExperienceCategory', 'experiences': 'Experience',
    'experience_photos': 'ExperiencePhoto', 'experience_versions': 'ExperienceVersion',
    'listing_reviews': 'ListingReview', 'slots': 'Slot', 'slot_discounts': 'SlotDiscount',
    'price_history': 'PriceHistory', 'wishlists': 'Wishlist', 'waitlist': 'Waitlist',
    'commission_rules': 'CommissionRule', 'commission_notices': 'CommissionNotice',
    'promo_codes': 'PromoCode', 'bookings': 'Booking', 'booking_guests': 'BookingGuest',
    'payment_shares': 'PaymentShare', 'payments': 'Payment', 'refunds': 'Refund', 'booking_changes': 'BookingChange',
    'payouts': 'Payout', 'promo_redemptions': 'PromoRedemption',
    'credit_ledger': 'CreditLedger', 'payment_methods': 'PaymentMethod',
    'exchange_rates': 'ExchangeRate', 'webhook_events': 'WebhookEvent',
    'reviews': 'Review', 'review_votes': 'ReviewVote', 'levels': 'Level',
    'level_perks': 'LevelPerk', 'badges': 'AppBadge', 'quests': 'Quest',
    'quest_items': 'QuestItem', 'user_quest_progress': 'UserQuestProgress',
    'user_badges': 'UserBadge', 'xp_events': 'XpEvent', 'streaks': 'Streak',
    'user_neighbourhoods': 'UserNeighbourhood', 'squads': 'Squad',
    'squad_members': 'SquadMember', 'trivia_questions': 'TriviaQuestion',
    'trivia_attempts': 'TriviaAttempt', 'guess_games': 'GuessGame',
    'guess_attempts': 'GuessAttempt', 'story_cards': 'StoryCard',
    'user_story_cards': 'UserStoryCard', 'phrases': 'Phrase',
    'great_guest_awards': 'GreatGuestAward', 'star_host_progress': 'StarHostProgress',
    'referrals': 'Referral', 'friend_requests': 'FriendRequest',
    'friendships': 'Friendship', 'blocks': 'Block', 'reports': 'Report',
    'conversations': 'Conversation', 'messages': 'Message',
    'conversation_members': 'ConversationMember', 'sos_alerts': 'SosAlert',
    'notifications': 'AppNotification',
    'notification_preferences': 'NotificationPreference',
    'support_tickets': 'SupportTicket', 'faq_articles': 'FaqArticle',
    'faq_votes': 'FaqVote', 'legal_documents': 'LegalDocument',
    'legal_acceptances': 'LegalAcceptance', 'consents': 'Consent',
    'data_export_requests': 'DataExportRequest', 'deletion_requests': 'DeletionRequest',
    'admin_audit_log': 'AdminAuditLog', 'feature_flags': 'FeatureFlag',
    'app_config': 'AppConfig', 'sponsored_placements': 'SponsoredPlacement',
    'payment_issues': 'PaymentIssue', 'weekend_drops': 'WeekendDrop',
}

# Enum names that would clash with a table class.
ENUM_NAME_OVERRIDES = {'user_role': 'AppRole'}
ENUM_VALUE_OVERRIDES = {'default': 'standard'}

# Typed jsonb columns: (table, column) -> (dart type, default literal or None)
JSONB_TYPES = {
    ('neighbourhoods', 'polygon'): 'List<List<double>>',
    ('hosts', 'onboarding_steps'): 'Map<String, bool>',
    ('listing_reviews', 'ai_flags'): 'List<Map<String, dynamic>>',
    ('listing_reviews', 'requested_changes'): 'List<Map<String, dynamic>>',
    ('app_config', 'value'): 'Object',
}


def pascal(s):
    return ''.join(p[:1].upper() + p[1:] for p in s.split('_'))


def camel(s):
    p = pascal(s)
    return p[:1].lower() + p[1:]


def split_top(s):
    out, depth, cur = [], 0, ''
    for ch in s:
        if ch == '(':
            depth += 1
        elif ch == ')':
            depth -= 1
        if ch == ',' and depth == 0:
            out.append(cur)
            cur = ''
        else:
            cur += ch
    if cur.strip():
        out.append(cur)
    return out


def strip_comments(s):
    return '\n'.join(re.sub(r'--.*$', '', line) for line in s.split('\n'))


sql = strip_comments(SQL)

enums = {}
for m in re.finditer(r"create type (\w+)\s+as enum \(([^)]*)\)", sql):
    enums[m.group(1)] = re.findall(r"'([^']*)'", m.group(2))

tables = []
for m in re.finditer(r"create table (\w+)\s*\(", sql):
    name = m.group(1)
    i = m.end()
    depth = 1
    j = i
    while depth:
        if sql[j] == '(':
            depth += 1
        elif sql[j] == ')':
            depth -= 1
        j += 1
    body = sql[i:j - 1]
    parts = [p.strip() for p in split_top(body) if p.strip()]
    pk = []
    cols = []
    for p in parts:
        low = p.lower()
        mpk = re.match(r'primary key\s*\(([^)]*)\)', low)
        if mpk:
            pk = [c.strip() for c in mpk.group(1).split(',')]
            continue
        if re.match(r'(unique|check|constraint)\s*\(', low) or low.startswith('constraint '):
            continue
        toks = p.split()
        col, typ = toks[0], toks[1]
        rest = ' '.join(toks[2:])
        is_pk = 'primary key' in rest
        if is_pk:
            pk = [col]
        dm = re.search(r"default\s+('(?:[^']*)'|[^\s,]+(?:\(\))?)", rest)
        cols.append({
            'name': col, 'type': typ, 'not_null': 'not null' in rest or is_pk,
            'default': dm.group(1) if dm else None,
        })
    for c in cols:
        if c['name'] in pk:
            c['not_null'] = True
    tables.append({'name': name, 'cols': cols, 'pk': pk})


def dart_type(table, c):
    t = c['type']
    if (table, c['name']) in JSONB_TYPES:
        return JSONB_TYPES[(table, c['name'])], None
    if t in ('uuid', 'text'):
        return 'String', None
    if t in ('integer', 'bigint'):
        return 'int', None
    if t == 'numeric':
        return 'double', None
    if t == 'boolean':
        return 'bool', None
    if t == 'timestamptz':
        return 'DateTime', None
    if t == 'date':
        return 'DateTime', '@DateOnlyConverter()'
    if t == 'jsonb':
        return 'Map<String, dynamic>', None
    if t in ('text[]', 'uuid[]'):
        return 'List<String>', None
    if t in enums:
        return enum_class(t), None
    raise ValueError(f'Unknown type {t} in {table}.{c["name"]}')


def enum_class(t):
    return ENUM_NAME_OVERRIDES.get(t, pascal(t))


def enum_value(v):
    return ENUM_VALUE_OVERRIDES.get(v, camel(v))


def default_literal(table, c, dtype):
    d = c['default']
    if d is None or not c['not_null']:
        return None
    if d.startswith(('now()', 'gen_random_uuid')):
        return None
    if dtype == 'bool':
        return d
    if dtype == 'int':
        return d
    if dtype == 'double':
        return d + '.0' if '.' not in d else d
    if dtype == 'String':
        return d
    if dtype == 'List<String>' and d == "'{}'":
        return '<String>[]'
    if dtype.startswith('Map') and d == "'{}'":
        return '<String, %s>{}' % dtype[len('Map<String, '):-1]
    if dtype.startswith('List') and d == "'[]'":
        return '<%s>[]' % dtype[5:-1]
    if c['type'] in enums:
        return '%s.%s' % (enum_class(c['type']), enum_value(d.strip("'")))
    raise ValueError(f'Unhandled default {d} for {table}.{c["name"]}')


def snake_file(cls_table):
    return cls_table


os.makedirs(ENUMS_DIR, exist_ok=True)
os.makedirs(MODELS_DIR, exist_ok=True)

HEADER = '// GENERATED by tool/gen_models.py from supabase/migrations/0001_init.sql.\n// Edit the SQL or the generator, not this file.\n'

# ----- enums -----
enum_lines = [HEADER, "import 'package:json_annotation/json_annotation.dart';\n"]
for t, vals in enums.items():
    enum_lines.append(f"/// Postgres enum `{t}`.")
    enum_lines.append(f"enum {enum_class(t)} {{")
    for v in vals:
        enum_lines.append(f"  @JsonValue('{v}')\n  {enum_value(v)}('{v}'),")
    enum_lines[-1] = enum_lines[-1][:-1] + ';'
    enum_lines.append(f"\n  const {enum_class(t)}(this.dbValue);\n\n  /// The exact Postgres value.\n  final String dbValue;\n}}\n")
open(os.path.join(ENUMS_DIR, 'enums.dart'), 'w').write('\n'.join(enum_lines))

# ----- models -----
barrel = [HEADER]
registry_entries = []
for tb in tables:
    cls = CLASS_NAMES[tb['name']]
    fname = tb['name']
    uses_enum = False
    uses_date = False
    fields = []
    for c in tb['cols']:
        dtype, conv = dart_type(tb['name'], c)
        if c['type'] in enums:
            uses_enum = True
        if conv:
            uses_date = True
        lit = default_literal(tb['name'], c, dtype)
        annos = []
        if conv:
            annos.append(conv if c['not_null'] else '@NullableDateOnlyConverter()')
        if lit is not None:
            annos.append(f'@Default({lit})')
            fields.append(f"    {' '.join(annos)} {dtype} {camel(c['name'])},".replace('     ', '    '))
        elif c['not_null']:
            a = ' '.join(annos)
            fields.append(f"    {a + ' ' if a else ''}required {dtype} {camel(c['name'])},")
        else:
            a = ' '.join(annos)
            fields.append(f"    {a + ' ' if a else ''}{dtype}? {camel(c['name'])},")
    imports = ["import 'package:freezed_annotation/freezed_annotation.dart';"]
    if uses_date:
        imports.append("import '../../core/json_converters.dart';")
    if uses_enum:
        imports.append("import '../enums/enums.dart';")
    imports.sort(key=lambda s: (not s.startswith("import 'package"), s))
    pk_cols = [camel(p) for p in tb['pk']]
    key_expr = " + '|' + ".join(
        (f"{p}.dbValue" if any(c['name'] == q and c['type'] in enums for c in tb['cols'] for q in [tb['pk'][i]]) else p)
        for i, p in enumerate(pk_cols))
    key_expr = key_expr.replace('.dbValue', '.dbValue')
    # Convert non-string pk (int) to string
    key_parts = []
    for i, p in enumerate(tb['pk']):
        col = next(c for c in tb['cols'] if c['name'] == p)
        f = camel(p)
        if col['type'] in enums:
            key_parts.append(f'{f}.dbValue')
        elif col['type'] in ('integer', 'bigint'):
            key_parts.append(f'{f}.toString()')
        else:
            key_parts.append(f)
    if len(key_parts) > 1:
        key_expr = "'" + '|'.join('${%s}' % k if '.' in k else '$' + k for k in key_parts) + "'"
    else:
        key_expr = key_parts[0]
    content = f"""{HEADER}{chr(10).join(imports)}

part '{fname}.freezed.dart';
part '{fname}.g.dart';

/// Row of table `{tb['name']}`.
@freezed
abstract class {cls} with _${cls} {{
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory {cls}({{
{chr(10).join(fields)}
  }}) = _{cls};

  const {cls}._();

  factory {cls}.fromJson(Map<String, dynamic> json) => _${cls}FromJson(json);

  /// Table name in Postgres.
  static const String table = '{tb['name']}';

  /// Primary key ({', '.join(tb['pk'])}); composite keys are joined with `|`.
  String get pk => {key_expr};
}}
"""
    open(os.path.join(MODELS_DIR, fname + '.dart'), 'w').write(content)
    barrel.append(f"export '{fname}.dart';")
    registry_entries.append((tb['name'], cls))

barrel = [HEADER] + sorted(barrel[1:] + ["export 'views/views.dart';"])
open(os.path.join(MODELS_DIR, 'models.dart'), 'w').write('\n'.join(barrel) + '\n')

# ----- mock table registry -----
reg = [HEADER, "import '../models/models.dart';", "import 'mock_database.dart';", "import 'table_spec.dart';", '',
       '/// Every table, in schema order. MockDatabase iterates this for persistence.',
       'final List<TableSpec<dynamic>> allTableSpecs = <TableSpec<dynamic>>[']
for name, cls in registry_entries:
    reg.append(f"  TableSpec<{cls}>({cls}.table, {cls}.fromJson, (r) => r.toJson(), (r) => r.pk),")
reg.append('];\n')
reg.append('/// Typed table ids, one per table.')
reg.append('abstract final class Tables {')
for name, cls in registry_entries:
    reg.append(f"  static const String {camel(name)} = '{name}';")
reg.append('}\n')
reg.append('/// Typed table accessors.')
reg.append('extension MockTables on MockDatabase {')
for name, cls in registry_entries:
    reg.append(f"  MockTable<{cls}> get {camel(name)} => table<{cls}>(Tables.{camel(name)});")
reg.append('}\n')
open(os.path.join(MOCK_DIR, 'table_registry.dart'), 'w').write('\n'.join(reg))

print(f'{len(enums)} enums, {len(tables)} tables generated')
