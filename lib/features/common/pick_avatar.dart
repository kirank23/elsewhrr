import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../widgets/widgets.dart';

/// Lets the user choose a profile photo. Returns a file URL, or null when
/// nothing was picked.
Future<String?> pickAvatar(BuildContext context) async {
  if (kIsWeb) {
    Toast.show(context, 'Photo upload works in the mobile app.');
    return null;
  }
  try {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
    return file == null ? null : Uri.file(file.path).toString();
  } on PlatformException {
    if (context.mounted) Toast.show(context, 'Allow photo access in Settings to choose a picture.', kind: ToastKind.error);
    return null;
  }
}
