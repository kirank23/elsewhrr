import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../widgets/widgets.dart';
import 'avatar_crop_screen.dart';

/// Lets the user choose a profile photo and crop it. Returns a file URL, or
/// null when nothing was picked.
Future<String?> pickAvatar(BuildContext context) async {
  if (kIsWeb) {
    Toast.show(context, 'Photo upload works in the mobile app.');
    return null;
  }
  try {
    // Larger than a profile photo needs, so zooming in stays sharp.
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2000, maxHeight: 2000, imageQuality: 90);
    final bytes = await file?.readAsBytes();
    if (file == null || bytes == null || !context.mounted) return null;
    final cropped = await cropAvatar(context, bytes);
    if (cropped == null) return null;
    // A new name each time, or the old picture would come from the image cache.
    final out = File('${file.path}-${DateTime.now().millisecondsSinceEpoch}.png');
    await out.writeAsBytes(cropped);
    return Uri.file(out.path).toString();
  } on PlatformException {
    if (context.mounted) Toast.show(context, 'Allow photo access in Settings to choose a picture.', kind: ToastKind.error);
    return null;
  } on Object {
    if (context.mounted) Toast.show(context, 'That photo couldn’t be opened. Try another.', kind: ToastKind.error);
    return null;
  }
}
