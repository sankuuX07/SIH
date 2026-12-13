class CropReport {
  final int? id;
  final String farmerName;
  final String cropName;
  final String cropStage;
  final String detectionType;
  final String detectionName;
  final int confidence;
  final String riskLevel;
  final String riskScore;
  final String weatherSummary;
  final String recommendationSummary;
  final String monitoringAdvice;
  final String? imagePath;
  final DateTime createdAt;

  CropReport({
    this.id,
    required this.farmerName,
    required this.cropName,
    required this.cropStage,
    required this.detectionType,
    required this.detectionName,
    required this.confidence,
    required this.riskLevel,
    required this.riskScore,
    required this.weatherSummary,
    required this.recommendationSummary,
    required this.monitoringAdvice,
    this.imagePath,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'farmerName': farmerName,
      'cropName': cropName,
      'cropStage': cropStage,
      'detectionType': detectionType,
      'detectionName': detectionName,
      'confidence': confidence,
      'riskLevel': riskLevel,
      'riskScore': riskScore,
      'weatherSummary': weatherSummary,
      'recommendationSummary': recommendationSummary,
      'monitoringAdvice': monitoringAdvice,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CropReport.fromMap(Map<String, dynamic> map) {
    return CropReport(
      id: map['id'],
      farmerName: map['farmerName'],
      cropName: map['cropName'],
      cropStage: map['cropStage'],
      detectionType: map['detectionType'],
      detectionName: map['detectionName'],
      confidence: map['confidence'],
      riskLevel: map['riskLevel'],
      riskScore: map['riskScore'],
      weatherSummary: map['weatherSummary'],
      recommendationSummary: map['recommendationSummary'],
      monitoringAdvice: map['monitoringAdvice'],
      imagePath: map['imagePath'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
