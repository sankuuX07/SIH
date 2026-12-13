class Recommendation {
  final String summary;
  final List<String> immediateActions;
  final String monitoringAdvice;
  final String caution;
  final DateTime createdAt;

  Recommendation({
    required this.summary,
    required this.immediateActions,
    required this.monitoringAdvice,
    required this.caution,
    required this.createdAt,
  });
}
