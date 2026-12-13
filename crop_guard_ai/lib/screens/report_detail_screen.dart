import 'dart:io';
import 'package:flutter/material.dart';
import 'package:crop_guard_ai/models/crop_report.dart';
import 'package:crop_guard_ai/services/local_database_service.dart';
import 'package:crop_guard_ai/theme/app_theme.dart';

class ReportDetailScreen extends StatelessWidget {
  final CropReport report;
  final VoidCallback onDelete;

  const ReportDetailScreen({
    super.key,
    required this.report,
    required this.onDelete,
  });

  Future<void> _deleteReport(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Report'),
        content: const Text('Are you sure you want to delete this report? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && report.id != null) {
      await LocalDatabaseService().deleteReport(report.id!);
      onDelete();
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report deleted.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr =
        '${report.createdAt.day.toString().padLeft(2, '0')} '
        '${_month(report.createdAt.month)} '
        '${report.createdAt.year}';
    final riskColor = AppTheme.riskColor(report.riskLevel);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Report Detail'),
        backgroundColor: AppTheme.surface,
        actions: [
          IconButton(
            icon: Icon(Icons.delete_outline, color: AppTheme.danger.withValues(alpha: 0.8)),
            onPressed: () => _deleteReport(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // Image if available
            if (report.imagePath != null && File(report.imagePath!).existsSync()) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.file(File(report.imagePath!),
                    height: 200, width: double.infinity, fit: BoxFit.cover),
              ),
              const SizedBox(height: 20),
            ],

            // ── Detection Hero ─────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: riskColor.withValues(alpha: 0.2)),
                boxShadow: [
                  BoxShadow(
                      color: riskColor.withValues(alpha: 0.06),
                      blurRadius: 14,
                      offset: const Offset(0, 4))
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(report.cropName,
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.textSecondary)),
                        const SizedBox(height: 4),
                        Text(report.detectionName,
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary)),
                        const SizedBox(height: 8),
                        Text('${report.confidence}% confidence',
                            style: const TextStyle(
                                color: AppTheme.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                  AppTheme.riskBadge(report.riskLevel),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Farm Info ──────────────────────────────────────────────────
            _card('FARM DETAILS', [
              _row('Farmer',     report.farmerName),
              _row('Crop Stage', report.cropStage),
              _row('Date',       dateStr),
            ]),
            const SizedBox(height: 12),

            // ── Weather / Context ──────────────────────────────────────────
            _card('WEATHER CONTEXT', [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(report.weatherSummary,
                    style: const TextStyle(
                        fontSize: 14, height: 1.5, color: AppTheme.textPrimary)),
              ),
            ]),
            const SizedBox(height: 12),

            // ── Recommendation ─────────────────────────────────────────────
            _card('RECOMMENDATION', [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(report.recommendationSummary,
                    style: const TextStyle(
                        fontSize: 14, height: 1.5, color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w500)),
              ),
              if (report.monitoringAdvice.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Monitoring: ${report.monitoringAdvice}',
                      style: const TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: AppTheme.textSecondary)),
                ),
            ]),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  Widget _card(String sectionLabel, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(sectionLabel,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                  letterSpacing: 1.1)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 14, color: AppTheme.textSecondary)),
          Text(value,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary)),
        ],
      ),
    );
  }

  String _month(int m) => const [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ][m];
}
