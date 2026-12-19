import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/models/models.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import 'category_art.dart';

/// Every category as a small still picture. Picking one opens search with it selected.
Future<void> showCategoryPicker(BuildContext context) async {
  final picked = await BottomSheetX.show<String>(
    context,
    title: 'What are you into?',
    overNav: true,
    builder: (ctx) => Consumer(
      builder: (ctx, ref, _) => AsyncView<List<ExperienceCategory>>(
        value: ref.watch(categoriesProvider),
        onRetry: () => ref.invalidate(categoriesProvider),
        skeleton: const SkeletonList(count: 2, withAvatar: false),
        builder: (ctx, list) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxl),
          child: LayoutBuilder(
            builder: (ctx, c) {
              final columns = (c.maxWidth / MediaQuery.textScalerOf(ctx).scale(84)).floor().clamp(2, 4);
              return Wrap(
                runSpacing: AppSpacing.md,
                children: <Widget>[for (final cat in list) SizedBox(width: c.maxWidth / columns, child: _CategoryButton(cat))],
              );
            },
          ),
        ),
      ),
    ),
  );
  if (picked != null && context.mounted) await context.push(Routes.search('', picked));
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton(this.category);

  final ExperienceCategory category;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      borderRadius: AppRadii.mdR,
      onTap: () => Navigator.of(context).pop(category.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          children: <Widget>[
            CategoryArt(category.icon),
            const SizedBox(height: AppSpacing.sm),
            Text(
              category.name,
              style: AppText.small.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ),
  );
}
