class Hotspot {
  final String id;
  final double latitude;
  final double longitude;
  final String locationName;
  final String cropName;
  final String issueType; // Disease or Pest
  final String issueName;
  final String riskLevel; // LOW, MEDIUM, HIGH
  final int reportCount;
  final DateTime reportedDate;

  Hotspot({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.locationName,
    required this.cropName,
    required this.issueType,
    required this.issueName,
    required this.riskLevel,
    required this.reportCount,
    required this.reportedDate,
  });
}
