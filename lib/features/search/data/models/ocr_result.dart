class OcrResult {
  final String? productName;
  final double confidence; // 0.0 - 1.0
  final bool success; // true if confidence >= 0.5

  const OcrResult({
    required this.productName,
    required this.confidence,
  }) : success = confidence >= 0.5;
}
