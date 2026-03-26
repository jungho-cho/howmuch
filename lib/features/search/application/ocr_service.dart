import 'dart:typed_data';
import 'dart:ui' show Size;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../data/models/ocr_result.dart';

class OcrService {
  final TextRecognizer _recognizer = TextRecognizer(
    script: TextRecognitionScript.korean,
  );

  Future<OcrResult> recognize(Uint8List imageBytes) async {
    try {
      final inputImage = InputImage.fromBytes(
        bytes: imageBytes,
        metadata: InputImageMetadata(
          size: const Size(1080, 1920),
          rotation: InputImageRotation.rotation0deg,
          format: InputImageFormat.nv21,
          bytesPerRow: 1080,
        ),
      );

      final recognizedText = await _recognizer.processImage(inputImage);
      final allText = recognizedText.text;

      if (allText.isEmpty) {
        return const OcrResult(productName: null, confidence: 0.0);
      }

      final confidence = allText.length > 10 ? 0.8 : 0.3;
      final productName = _extractProductName(recognizedText.blocks);

      return OcrResult(
        productName: productName,
        confidence: confidence,
      );
    } catch (e) {
      return const OcrResult(productName: null, confidence: 0.0);
    }
  }

  String? _extractProductName(List<TextBlock> blocks) {
    if (blocks.isEmpty) return null;

    // Find the longest non-price text line
    String? bestLine;
    int bestLength = 0;

    for (final block in blocks) {
      for (final line in block.lines) {
        final text = line.text.trim();
        // Skip price-like patterns (numbers with 원, commas)
        if (_isPriceLine(text)) continue;
        if (text.length > bestLength) {
          bestLength = text.length;
          bestLine = text;
        }
      }
    }

    return bestLine;
  }

  bool _isPriceLine(String text) {
    // Match patterns like "50,000원", "5만원", "₩50000"
    final pricePattern = RegExp(r'[\d,]+\s*원|₩\s*[\d,]+|\d+\s*만원');
    return pricePattern.hasMatch(text) && text.replaceAll(RegExp(r'[^가-힣a-zA-Z]'), '').length < 4;
  }

  void dispose() {
    _recognizer.close();
  }
}
