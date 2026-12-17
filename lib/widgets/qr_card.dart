import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../theme/theme.dart';

/// QR code in a card with a title and caption.
class QrCard extends StatelessWidget {
  const QrCard({super.key, required this.data, required this.title, this.caption, this.size = AppSizes.qr, this.footer});

  final String data;
  final String title;
  final String? caption;
  final double size;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.cardR,
        border: Border.all(width: AppSizes.outline),
        boxShadow: AppShadows.popLarge,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(title, style: AppText.h3, textAlign: TextAlign.center),
          if (caption != null) ...<Widget>[const SizedBox(height: AppSpacing.xs), Text(caption!, style: AppText.smallMuted, textAlign: TextAlign.center)],
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            label: 'QR code. $title',
            image: true,
            child: QrImageView(
              data: data,
              size: size,
              backgroundColor: AppColors.surface,
              eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.ink),
              dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppColors.ink),
            ),
          ),
          if (footer != null) ...<Widget>[const SizedBox(height: AppSpacing.lg), footer!],
        ],
      ),
    );
  }
}
