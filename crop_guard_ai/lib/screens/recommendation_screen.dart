import 'package:flutter/material.dart';
import 'package:crop_guard_ai/models/crop_health_result.dart';
import 'package:crop_guard_ai/models/risk_assessment.dart';
import 'package:crop_guard_ai/models/farmer_profile.dart';
import 'package:crop_guard_ai/models/recommendation.dart';
import 'package:crop_guard_ai/models/crop_report.dart';
import 'package:crop_guard_ai/services/recommendation_service.dart';
import 'package:crop_guard_ai/services/local_database_service.dart';
import 'package:crop_guard_ai/screens/ai_assistant_screen.dart';
import 'package:crop_guard_ai/theme/app_theme.dart';

class RecommendationScreen extends StatefulWidget {
  final CropHealthResult healthResult;
  final RiskAssessment riskAssessment;
  final FarmerProfile? farmerProfile;

  const RecommendationScreen({
    super.key,
    required this.healthResult,
    required this.riskAssessment,
    this.farmerProfile,
  });

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {
  late Recommendation _recommendation;
  bool _isSaving = false;
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    _recommendation = RecommendationService().getRecommendation(
      healthResult: widget.healthResult,
      riskAssessment: widget.riskAssessment,
      profile: widget.farmerProfile,
    );
  }

  Future<void> _saveReport() async {
    if (_isSaving || _isSaved) return;
    setState(() => _isSaving = true);
    final report = CropReport(
      farmerName:            widget.farmerProfile?.name ?? 'Unknown Farmer',
      cropName:              widget.healthResult.crop,
      cropStage:             widget.farmerProfile?.cropStage ?? 'Unknown',
      detectionType:         widget.healthResult.detectionType,
      detectionName:         widget.healthResult.name,
      confidence:            widget.healthResult.confidence,
      riskLevel:             widget.riskAssessment.riskLevel,
      riskScore:             widget.riskAssessment.riskScore,
      weatherSummary:        widget.riskAssessment.reasons.isNotEmpty
          ? widget.riskAssessment.reasons.first
          : 'No weather data',
      recommendationSummary: _recommendation.summary,
      monitoringAdvice:      _recommendation.monitoringAdvice,
      createdAt:             DateTime.now(),
    );
    try {
      await LocalDatabaseService().insertReport(report);
      if (mounted) {
        setState(() { _isSaved = true; _isSaving = false; });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Report saved successfully!'),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.of(context).popUntil((r) => r.isFirst);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to save report. Please try again.'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Recommended Actions'),
        backgroundColor: AppTheme.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // ── Context Card ───────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.sageGreen.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.healthResult.crop,
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.textSecondary)),
                        const SizedBox(height: 2),
                        Text(widget.healthResult.name,
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary)),
                      ],
                    ),
                  ),
                  AppTheme.riskBadge(widget.riskAssessment.riskLevel),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Recommended Actions ────────────────────────────────────────
            _sectionHeader('What to do now', Icons.check_circle_outline),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.25)),
              ),
              child: Column(
                children: _recommendation.immediateActions.map((action) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle,
                            color: AppTheme.primaryGreen, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(action,
                              style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                  color: AppTheme.textPrimary)),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),

            // ── Monitoring ────────────────────────────────────────────────
            _sectionHeader('How to monitor', Icons.visibility_outlined),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF4A90B8).withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFF4A90B8).withValues(alpha: 0.25)),
              ),
              child: Text(_recommendation.monitoringAdvice,
                  style: const TextStyle(
                      fontSize: 14, height: 1.6, color: AppTheme.textPrimary)),
            ),
            const SizedBox(height: 20),

            // ── Important Note ────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.warning.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppTheme.warning.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: AppTheme.warning, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(_recommendation.caution,
                        style: const TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: AppTheme.textPrimary)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ── Save Report Button ─────────────────────────────────────────
            ElevatedButton(
              onPressed: (_isSaving || _isSaved) ? null : _saveReport,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isSaved ? AppTheme.textSecondary : AppTheme.primaryGreen,
                disabledBackgroundColor:
                    _isSaved ? AppTheme.textSecondary : AppTheme.primaryGreen.withValues(alpha: 0.5),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isSaving)
                    const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white))
                  else
                    Icon(_isSaved ? Icons.check : Icons.save_outlined,
                        color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    _isSaved ? 'Report Saved' : (_isSaving ? 'Saving...' : 'Save Report'),
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Ask AI ────────────────────────────────────────────────────
            OutlinedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => AIAssistantScreen(
                  farmerProfile: widget.farmerProfile,
                  latestResult: widget.healthResult,
                  latestRisk: widget.riskAssessment,
                ),
              )),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                foregroundColor: AppTheme.primaryGreen,
                side: const BorderSide(color: AppTheme.primaryGreen, width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_awesome, size: 18),
                  SizedBox(width: 8),
                  Text('Ask CropGuard AI', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.textSecondary, size: 18),
        const SizedBox(width: 8),
        Text(label,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary)),
      ],
    );
  }
}
