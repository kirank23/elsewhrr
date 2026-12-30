#!/usr/bin/env bash
# Runs every database check on throwaway databases in a local Postgres 17, a few seconds in all.
# Needs PGHOST and PGUSER pointing at a server you don't mind using; never a real one.
# Name suites to run only those: run.sh app flow
# It only makes and drops databases named els_test_*.
set -u
cd "$(dirname "$0")/.."
M=migrations; T=tests; OUT=$(mktemp -d); SEED=$T/rls_tests/rls_test_data.sql; FSEED=$T/flow_tests/flow_test_data.sql
m() { for n in "$@"; do ls $M/${n}_*.sql; done; }
new() { dropdb --if-exists "els_test_$1" 2>/dev/null; createdb ${2:+-T "els_test_$2"} "els_test_$1"; }
load() { local d=$1; shift; for f in "$@"; do
  psql -X -q -v ON_ERROR_STOP=1 -d "els_test_$d" -f "$f" >"$OUT/$d" 2>&1 || { echo "$d: STOPPED at $f: $(grep -m1 ERROR "$OUT/$d")"; return 1; }; done; }
ONLY=" $* "
suite() { local d=$1 want=$2; shift 2; [ "$ONLY" = "  " ] || [[ "$ONLY" == *" $d "* ]] || return 0; load "$d" "$@" || { touch "$OUT/bad"; return; }
  local r; r=$(psql -XAt -d "els_test_$d" -c "select count(*) || ' checks, ' || count(*) filter (where not ok) || ' failed' from t.log")
  echo "$d: $r"; [ "$r" = "$want checks, 0 failed" ] || { touch "$OUT/bad"; psql -XAt -d "els_test_$d" -c "select '  ' || label || ': ' || coalesce(detail, '') from t.log where not ok"; }; }

new base; load base $(m 0001 0003) $T/rls_tests/rls_test_setup.sql $(m 0004 0005) || exit 1
new rls base; new six base; load six $(m 0006) || exit 1
new disc six; new seven six; load seven $(m 0007) || exit 1
for d in flow passport discover referral app; do new $d seven; done
sed -n 1,41p $T/disc_tests/disc_test.sql >"$OUT/helpers.sql"
sed -n '/^create schema t;/,/^-- -* sign-up/p' $T/flow_tests/flow_test.sql >"$OUT/app_helpers.sql"

suite rls 226 $SEED $T/rls_tests/rls_test.sql &
suite disc 90 $T/disc_tests/disc_test_data.sql $T/disc_tests/disc_test.sql &
suite flow 81 $(m 0013) $SEED $FSEED $T/flow_tests/flow_test.sql &
suite passport 53 $SEED $FSEED $(m 0008 0021 0022) $T/passport_tests/passport_test.sql &
suite discover 8 $T/disc_tests/disc_test_data.sql $(m 0008) "$OUT/helpers.sql" $T/passport_tests/discover_test.sql &
suite referral 20 $SEED $(m 0013 0014) $T/referral_tests/referral_test.sql &
suite app 46 $SEED $FSEED $(m 0008 0009 0010 0011 0013 0014 0015 0016 0017 0018 0019 0020 0021 0022) "$OUT/app_helpers.sql" $T/app_tests/app_test.sql &
wait
for d in base rls six disc seven flow passport discover referral app; do dropdb --if-exists "els_test_$d" 2>/dev/null; done
[ ! -e "$OUT/bad" ] && echo "All passed."
