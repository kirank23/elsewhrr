import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// Asks why something is being reported. Returns (reason, details) or null.
abstract final class ReportSheet {
  static Future<(String, String?)?> show(BuildContext context, {required String title, required List<String> reasons}) {
    return BottomSheetX.show<(String, String?)>(
      context,
      title: title,
      builder: (_) => _ReportForm(reasons: reasons),
    );
  }
}

class _ReportForm extends StatefulWidget {
  const _ReportForm({required this.reasons});

  final List<String> reasons;

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  final _details = TextEditingController();
  String? _reason;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.xl),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('Reports are private. Our team reviews every one within 24 hours.', style: AppText.smallMuted),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[for (final r in widget.reasons) AppChip(label: r, selected: _reason == r, onTap: () => setState(() => _reason = r))],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(label: 'Anything else? (optional)', controller: _details, maxLines: 3, minLines: 2, maxLength: 300),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Send report',
              onPressed: _reason == null ? null : () => Navigator.of(context).pop((_reason!, _details.text.trim().isEmpty ? null : _details.text.trim())),
            ),
          ],
        ),
      ),
    );
  }
}
