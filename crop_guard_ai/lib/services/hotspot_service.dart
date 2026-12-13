import 'package:crop_guard_ai/models/hotspot.dart';

class MockHotspotService {
  Future<List<Hotspot>> getHotspots() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    return [
      Hotspot(
        id: '1',
        latitude: 20.0110,
        longitude: 73.7903,
        locationName: 'Nashik',
        cropName: 'Tomato',
        issueType: 'Disease',
        issueName: 'Early Blight',
        riskLevel: 'HIGH',
        reportCount: 18,
        reportedDate: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Hotspot(
        id: '2',
        latitude: 18.5204,
        longitude: 73.8567,
        locationName: 'Pune',
        cropName: 'Tomato',
        issueType: 'Pest',
        issueName: 'Aphid',
        riskLevel: 'MEDIUM',
        reportCount: 11,
        reportedDate: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Hotspot(
        id: '3',
        latitude: 21.1458,
        longitude: 79.0882,
        locationName: 'Nagpur',
        cropName: 'Cotton',
        issueType: 'Pest',
        issueName: 'Bollworm',
        riskLevel: 'HIGH',
        reportCount: 23,
        reportedDate: DateTime.now().subtract(const Duration(days: 0)),
      ),
      Hotspot(
        id: '4',
        latitude: 19.0952,
        longitude: 74.7496,
        locationName: 'Ahmednagar',
        cropName: 'Tomato',
        issueType: 'Disease',
        issueName: 'Late Blight',
        riskLevel: 'MEDIUM',
        reportCount: 9,
        reportedDate: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];
  }
}
