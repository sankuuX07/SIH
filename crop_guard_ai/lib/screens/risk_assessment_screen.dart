import 'package:flutter/material.dart';
import 'package:crop_guard_ai/models/crop_health_result.dart';
import 'package:crop_guard_ai/models/farmer_profile.dart';
import 'package:crop_guard_ai/models/weather_data.dart';
import 'package:crop_guard_ai/models/risk_assessment.dart';
import 'package:crop_guard_ai/services/weather_service.dart';
import 'package:crop_guard_ai/services/risk_assessment_service.dart';
import 'package:crop_guard_ai/screens/recommendation_screen.dart';
import 'package:crop_guard_ai/theme/app_theme.dart';

class RiskAssessmentScreen extends StatefulWidget {
  final CropHealthResult healthResult;
  final FarmerProfile? farmerProfile;

  const RiskAssessmentScreen({
    super.key,
    required this.healthResult,
    required this.farmerProfile,
  });

  @override
  State<RiskAssessmentScreen> createState() => _RiskAssessmentScreenState();
}

class _RiskAssessmentScreenState extends State<RiskAssessmentScreen> {
  final WeatherService _weatherService = OpenMeteoWeatherService();
  final RiskAssessmentService _riskService = RiskAssessmentService();

  bool _isLoadingWeather = true;
  bool _isAssessingRisk = false;

  WeatherData? _weatherData;
  RiskAssessment? _riskAssessment;

  @override
  void initState() {
    super.initState();
    _performAssessment();
  }

  Future<void> _performAssessment() async {
    setState(() => _isLoadingWeather = true);
    _weatherData = await _weatherService.getWeather(widget.farmerProfile);
    if (mounted) setState(() { _isLoadingWeather = false; _isAssessingRisk = true; });
    await Future.delayed(const Duration(milliseconds: 800));
    final cropStage = widget.farmerProfile?.cropStage ?? 'Unknown';
    _riskAssessment = _riskService.assessRisk(
      healthResult: widget.healthResult,
      weather: _weatherData,
      cropStage: cropStage,
    );
    if (mounted) setState(() => _isAssessingRisk = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Risk Assessment'),
        backgroundColor: AppTheme.surface,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoadingWeather) return _loadingState('Getting local weather...');
    if (_isAssessingRisk)  return _loadingState('Calculating risk level...');
    if (_riskAssessment == null) {
      return _errorState('Unable to calculate risk. Please try again.');
    }

    final riskColor = AppTheme.riskColor(_riskAssessment!.riskLevel);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [

          // ── Disclaimer banner ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppTheme.accent, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Illustrative prototype risk estimate — not a certified scientific diagnosis.',
                    style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.accent.withValues(alpha: 0.85)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Risk Hero Card ─────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: riskColor.withValues(alpha: 0.25)),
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
                Text(widget.healthResult.crop,
                    style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(widget.healthResult.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppTheme.riskBadge(_riskAssessment!.riskLevel, fontSize: 14),
                    const SizedBox(width: 16),
                    Column(
                      children: [
                        const Text('Risk Score',
                            style: TextStyle(
                                color: AppTheme.textSecondary, fontSize: 12)),
                        const SizedBox(height: 2),
                        Text(_riskAssessment!.riskScore,
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Weather Context ────────────────────────────────────────────
          if (_weatherData != null) ...[
            _sectionHeader('Weather Context', Icons.cloud_outlined),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.sageGreen.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _weatherStat(Icons.thermostat_outlined,
                      '${_weatherData!.temperature.toStringAsFixed(1)}°C', 'Temperature'),
                  _vDivider(),
                  _weatherStat(Icons.water_drop_outlined,
                      '${_weatherData!.humidity}%', 'Humidity'),
                  _vDivider(),
                  _weatherStat(Icons.umbrella_outlined,
                      '${_weatherData!.rainProbability}%', 'Rain'),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.warning.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.warning.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.cloud_off_outlined,
                      color: AppTheme.warning, size: 18),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('Live weather unavailable offline.',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // ── Risk Reasons ───────────────────────────────────────────────
          _sectionHeader('Why this risk level?', Icons.quiz_outlined),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.sageGreen.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: _riskAssessment!.reasons.map((r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 5),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                          color: riskColor,
                          shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(r,
                            style: const TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: AppTheme.textPrimary))),
                  ],
                ),
              )).toList(),
            ),
          ),
          const SizedBox(height: 28),

          // ── CTA ────────────────────────────────────────────────────────
          ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => RecommendationScreen(
                healthResult: widget.healthResult,
                riskAssessment: _riskAssessment!,
                farmerProfile: widget.farmerProfile,
              ),
            )),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lightbulb_outline, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text('View Recommendations',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ],
            ),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }

  Widget _loadingState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: CircularProgressIndicator(
                  strokeWidth: 3, color: AppTheme.primaryGreen),
            ),
          ),
          const SizedBox(height: 20),
          Text(message,
              style: const TextStyle(
                  fontSize: 16, color: AppTheme.textPrimary, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _errorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppTheme.danger.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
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

  Widget _weatherStat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF4A90B8), size: 22),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: AppTheme.textPrimary)),
        Text(label,
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _vDivider() =>
      Container(width: 1, height: 48, color: AppTheme.sageGreen.withValues(alpha: 0.3));
}
