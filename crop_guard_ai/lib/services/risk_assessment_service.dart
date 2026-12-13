import 'package:crop_guard_ai/models/crop_health_result.dart';
import 'package:crop_guard_ai/models/weather_data.dart';
import 'package:crop_guard_ai/models/risk_assessment.dart';

class RiskAssessmentService {
  RiskAssessment assessRisk({
    required CropHealthResult healthResult,
    WeatherData? weather,
    required String cropStage,
  }) {
    int score = 0;
    List<String> reasons = [];

    // 1. Disease / Pest Check
    if (healthResult.detectionType != 'healthy') {
      score += 3;
      reasons.add('${healthResult.name} detected');
    }

    // 2. Weather Checks
    if (weather != null) {
      if (weather.humidity > 70) {
        score += 1;
        reasons.add('High humidity (${weather.humidity}%)');
      }
      if (weather.rainProbability > 50) {
        score += 1;
        reasons.add('High rain probability (${weather.rainProbability}%)');
      }
    } else {
      reasons.add('Weather data unavailable (defaulting to lower risk)');
    }

    // 3. Crop Stage Check
    final stageLower = cropStage.toLowerCase();
    if (stageLower == 'flowering' || stageLower == 'fruiting' || stageLower == 'seedling') {
      score += 1;
      reasons.add('Crop is in a susceptible stage ($cropStage)');
    }

    // Determine Risk Level
    String riskLevel = 'LOW';
    if (score >= 5) {
      riskLevel = 'HIGH';
    } else if (score >= 3) {
      riskLevel = 'MEDIUM';
    }

    // Score out of max possible 6
    final maxScore = 6;

    return RiskAssessment(
      riskLevel: riskLevel,
      riskScore: '$score/$maxScore',
      reasons: reasons,
      createdAt: DateTime.now(),
    );
  }
}
