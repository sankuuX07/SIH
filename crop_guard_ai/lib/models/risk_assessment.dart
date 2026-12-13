class RiskAssessment {
  final String riskLevel; // 'LOW', 'MEDIUM', 'HIGH'
  final String riskScore; // e.g. '5/6'
  final List<String> reasons;
  final DateTime createdAt;

  RiskAssessment({
    required this.riskLevel,
    required this.riskScore,
    required this.reasons,
    required this.createdAt,
  });
}
