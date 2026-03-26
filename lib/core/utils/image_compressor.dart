import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class ImageCompressor {
  static const int _maxSizeBytes = 1024 * 1024; // 1MB
  static const int _initialQuality = 85;
  static const int _minQuality = 40;

  static Future<Uint8List> compress(Uint8List imageBytes) async {
    if (imageBytes.length <= _maxSizeBytes) {
      return imageBytes;
    }

    int quality = _initialQuality;
    Uint8List result = imageBytes;

    while (result.length > _maxSizeBytes && quality >= _minQuality) {
      final compressed = await FlutterImageCompress.compressWithList(
        imageBytes,
        quality: quality,
        format: CompressFormat.jpeg,
      );
      result = compressed;
      quality -= 15;
    }

    return result;
  }
}
