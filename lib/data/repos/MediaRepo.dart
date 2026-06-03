import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class MediaRepo {
  final ImagePicker _picker = ImagePicker();

  Future<Uint8List?> pickImageBytes() async {
    final ImageSource source = ImageSource.gallery;

    final XFile? file = await _picker.pickImage(
      source: source,
      maxWidth: 1200,
      imageQuality: kIsWeb ? null : 85,
    );

    if (file == null) return null;
    return await file.readAsBytes();
  }
}

