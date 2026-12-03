import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

mixin ImageCompressorMixin {
  Future<XFile> compressImage(XFile file) async {
    final targetSizeInBytes = await _getTargetSize(file);
    final bytes = await file.readAsBytes();
    final decodedImage = img.decodeImage(bytes);

    if (decodedImage == null) {
      throw Exception('Failed to decode image.');
    }

    var quality = 100;
    Uint8List compressedBytes;

    do {
      quality -= 5;
      compressedBytes = Uint8List.fromList(
        img.encodeJpg(decodedImage, quality: quality),
      );
    } while (compressedBytes.length > targetSizeInBytes && quality > 5);

    final tempDir = await getTemporaryDirectory();
    final compressedFile = File(
      '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await compressedFile.writeAsBytes(compressedBytes);

    return XFile(compressedFile.path);
  }

  Future<String> getFileSizeReadable(XFile file) async {
    final fileData = File(file.path);
    final sizeInBytes = await fileData.length();

    if (sizeInBytes < 1024) {
      return '$sizeInBytes B';
    } else if (sizeInBytes < 1024 * 1024) {
      final sizeInKB = (sizeInBytes / 1024).toStringAsFixed(2);

      return '$sizeInKB KB';
    } else {
      final sizeInMB = (sizeInBytes / (1024 * 1024)).toStringAsFixed(2);

      return '$sizeInMB MB';
    }
  }

  Future<int> _getTargetSize(XFile file) async {
    final originalFileSize = await file.length();

    if (originalFileSize <= 800 * 1024) {
      return originalFileSize;
    } else if (originalFileSize <= 1 * 1024 * 1024) {
      return 700 * 1024;
    } else if (originalFileSize <= 5 * 1024 * 1024) {
      return 800 * 1024;
    } else {
      return 1 * 1024 * 1024;
    }
  }
}
