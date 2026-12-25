class DetectionResult {
  final int classId;
  final String label;
  final double confidence;
  // Koordinat dalam piksel gambar asli
  final double left, top, right, bottom;

  const DetectionResult({
    required this.classId,
    required this.label,
    required this.confidence,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  double get width => right - left;
  double get height => bottom - top;
}

class DetectionOutput {
  final List<DetectionResult> results;
  final int imageWidth;
  final int imageHeight;
  final int inferenceMs;

  const DetectionOutput({
    required this.results,
    required this.imageWidth,
    required this.imageHeight,
    required this.inferenceMs,
  });
}