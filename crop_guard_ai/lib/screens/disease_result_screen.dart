import 'dart:io';
import 'package:flutter/material.dart';
import 'package:crop_guard_ai/models/crop_health_result.dart';
import 'package:crop_guard_ai/models/farmer_profile.dart';
import 'package:crop_guard_ai/theme/app_theme.dart';
import 'package:crop_guard_ai/screens/risk_assessment_screen.dart';

class DiseaseResultScreen extends StatelessWidget {
  final CropHealthResult result;
  final File imageFile;
  final FarmerProfile? farmerProfile;

  const DiseaseResultScreen({
    super.key,
    required this.result,
    required this.imageFile,
    this.farmerProfile,
  });

  static final List<CropHealthResult> savedReports = [];

  @override
  Widget build(BuildContext context) {
    final riskColor = AppTheme.riskColor(result.riskLevel);
    final isHealthy = result.detectionType.toLowerCase() == 'healthy';

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Detection Result'),
        backgroundColor: AppTheme.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // ── Image ─────────────────────────────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.file(imageFile,
                  height: 200, width: double.infinity, fit: BoxFit.cover),
            ),
            const SizedBox(height: 20),

            // ── Result Card ────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: riskColor.withValues(alpha: 0.3)),
                boxShadow: [
                  BoxShadow(
                    color: riskColor.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                children: [
                  // Detection type pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: riskColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isHealthy ? 'HEALTHY CROP' : result.detectionType.toUpperCase(),
                      style: TextStyle(
                          color: riskColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Crop name
                  Text(result.crop,
                      style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),

                  // Detection name
                  Text(result.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.5)),
                  const SizedBox(height: 20),

                  // Metrics row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _metric('Confidence', '${result.confidence}%'),
                      Container(width: 1, height: 40, color: Colors.grey.shade200),
                      _metricWidget('Risk Level', AppTheme.riskBadge(result.riskLevel, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Observed Symptoms ─────────────────────────────────────────
            _section(
              'Observed Symptoms',
              Icon(Icons.search_outlined, color: AppTheme.textSecondary, size: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.sageGreen.withValues(alpha: 0.3)),
                ),
                child: Text(result.symptoms,
                    style: const TextStyle(
                        fontSize: 15, height: 1.6, color: AppTheme.textPrimary)),
              ),
            ),
            const SizedBox(height: 20),

            // ── Initial Recommendation ────────────────────────────────────
            _section(
              'Immediate Guidance',
              Icon(Icons.tips_and_updates_outlined, color: AppTheme.primaryGreen, size: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.2)),
                ),
                child: Text(result.recommendation,
                    style: const TextStyle(
                        fontSize: 15, height: 1.6, color: AppTheme.textPrimary)),
              ),
            ),
            const SizedBox(height: 28),

            // ── Primary Action ────────────────────────────────────────────
            ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => RiskAssessmentScreen(
                        healthResult: result,
                        farmerProfile: farmerProfile,
                      ))),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.analytics_outlined, color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Text('View Risk Assessment',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Secondary ─────────────────────────────────────────────────
            OutlinedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    title: const Text('Monitor Again'),
                    content: const Text(
                        'Follow-up monitoring will allow you to compare a future image with this result.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('OK')),
                    ],
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: AppTheme.textSecondary.withValues(alpha: 0.4)),
                foregroundColor: AppTheme.textSecondary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Monitor Again', style: TextStyle(fontSize: 15)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
      ],
    );
  }

  Widget _metricWidget(String label, Widget valueWidget) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        const SizedBox(height: 6),
        valueWidget,
      ],
    );
  }

  Widget _section(String title, Widget icon, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            icon,
            const SizedBox(width: 8),
            Text(title,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary)),
          ],
        ),
        const SizedBox(height: 10),
        content,
      ],
    );
  }
}
