import 'package:crop_guard_ai/models/farmer_profile.dart';
import 'package:crop_guard_ai/models/crop_health_result.dart';
import 'package:crop_guard_ai/models/risk_assessment.dart';

abstract class AiProvider {
  Future<String> sendMessage(
    String message, {
    FarmerProfile? profile,
    CropHealthResult? latestResult,
    RiskAssessment? latestRisk,
  });
}

class MockAiAssistantService implements AiProvider {
  @override
  Future<String> sendMessage(
    String message, {
    FarmerProfile? profile,
    CropHealthResult? latestResult,
    RiskAssessment? latestRisk,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    final lowerMessage = message.toLowerCase();

    if (lowerMessage.contains('dark spots') || lowerMessage.contains('identify')) {
      return "Please upload a clear image of the affected leaf so I can help identify the possible crop-health issue.";
    } else if (lowerMessage.contains('when') && lowerMessage.contains('inspect')) {
      return "Inspect the crop regularly, especially after periods of high humidity or rainfall. Look closely at older leaves first.";
    } else if (lowerMessage.contains('risk')) {
      if (latestRisk != null) {
        return "Your latest report shows ${latestRisk.riskLevel} risk. The result was based on the detected issue (${latestResult?.name ?? 'unknown'}) and the available crop/weather context.";
      }
      return "You haven't run a risk assessment yet. Please go to the Crop Health tab to analyze an image.";
    } else if (lowerMessage.contains('hello') || lowerMessage.contains('hi')) {
      final name = profile?.name ?? 'there';
      return "Hello, $name! How can I help you with your farm today?";
    } else {
      return "Based on the available information, I recommend continuing to monitor the situation. Ensure you verify any specific diagnosis before applying treatment.";
    }
  }
}
