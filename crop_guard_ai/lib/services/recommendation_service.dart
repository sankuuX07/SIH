import 'package:crop_guard_ai/models/crop_health_result.dart';
import 'package:crop_guard_ai/models/risk_assessment.dart';
import 'package:crop_guard_ai/models/farmer_profile.dart';
import 'package:crop_guard_ai/models/recommendation.dart';

class RecommendationService {
  Recommendation getRecommendation({
    required CropHealthResult healthResult,
    required RiskAssessment riskAssessment,
    FarmerProfile? profile,
  }) {
    // Mock mapping for prototype purposes (Tomato + Early Blight)
    if (healthResult.name.toLowerCase().contains('blight') || riskAssessment.riskLevel == 'HIGH') {
      return Recommendation(
        summary: "${healthResult.name} is the likely issue. The crop should be inspected closely.",
        immediateActions: [
          "Inspect nearby plants.",
          "Remove heavily affected leaves where appropriate.",
          "Improve field hygiene.",
          "Follow recommended integrated pest-management practices."
        ],
        monitoringAdvice: "Check the affected area again after a few days.",
        caution: "AI result is a likely identification. Confirm before chemical treatment.",
        createdAt: DateTime.now(),
      );
    } else if (healthResult.detectionType == 'healthy') {
      return Recommendation(
        summary: "Your crop appears healthy based on the provided image.",
        immediateActions: [
          "Continue regular watering schedule.",
          "Maintain proper fertilization.",
        ],
        monitoringAdvice: "Check back next week or if you notice any changes.",
        caution: "Always perform manual inspections periodically.",
        createdAt: DateTime.now(),
      );
    } else {
      // Generic fallback
      return Recommendation(
        summary: "A potential issue was detected.",
        immediateActions: [
          "Isolate the affected area if possible.",
          "Monitor environmental conditions.",
        ],
        monitoringAdvice: "Keep a close eye on the crop over the next 48 hours.",
        caution: "Consult a local agricultural expert before applying treatments.",
        createdAt: DateTime.now(),
      );
    }
  }
}
