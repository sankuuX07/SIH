class CropHealthResult {
  final String crop;
  final String detectionType; // 'disease', 'pest', 'healthy'
  final String name; // e.g. 'Early Blight', 'Aphid', 'None'
  final int confidence; // 0-100
  final String riskLevel; // 'LOW', 'MEDIUM', 'HIGH'
  final String symptoms;
  final String recommendation;
  final DateTime createdAt;

  CropHealthResult({
    required this.crop,
    required this.detectionType,
    required this.name,
    required this.confidence,
    required this.riskLevel,
    required this.symptoms,
    required this.recommendation,
    required this.createdAt,
  });
}
