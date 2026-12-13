import 'package:crop_guard_ai/models/crop_health_result.dart';

abstract class CropDetectionService {
  Future<CropHealthResult> analyzeImage(String imagePath, String cropName);
}

class MockCropDetectionService implements CropDetectionService {
  @override
  Future<CropHealthResult> analyzeImage(String imagePath, String cropName) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 3));

    // For prototype purposes, we'll randomize between 3 outcomes, 
    // or just return a disease for a strong presentation.
    // Let's use a simple deterministic approach based on the timestamp 
    // to occasionally show different results, but heavily skewed to disease.
    final randomVal = DateTime.now().second % 3;

    if (randomVal == 0) {
      // Healthy result
      return CropHealthResult(
        crop: cropName,
        detectionType: 'healthy',
        name: 'Healthy',
        confidence: 95,
        riskLevel: 'LOW',
        symptoms: 'No major visible symptoms detected.',
        recommendation: 'Continue regular watering and monitoring.',
        createdAt: DateTime.now(),
      );
    } else if (randomVal == 1) {
      // Pest result
      return CropHealthResult(
        crop: cropName,
        detectionType: 'pest',
        name: 'Aphid',
        confidence: 89,
        riskLevel: 'MEDIUM',
        symptoms: 'Small green insects visible on the underside of leaves.',
        recommendation: 'Use neem oil spray and monitor nearby plants.',
        createdAt: DateTime.now(),
      );
    } else {
      // Disease result (Default for presentation)
      return CropHealthResult(
        crop: cropName,
        detectionType: 'disease',
        name: 'Early Blight',
        confidence: 92,
        riskLevel: 'HIGH',
        symptoms: 'Dark spots with concentric rings visible on the affected leaves.',
        recommendation: 'Inspect nearby plants, remove heavily affected leaves where appropriate, and follow recommended integrated pest-management practices.',
        createdAt: DateTime.now(),
      );
    }
  }
}
