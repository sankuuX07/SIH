import 'package:flutter/material.dart';
import 'package:crop_guard_ai/theme/app_theme.dart';
import 'package:crop_guard_ai/models/farmer_profile.dart';
import 'package:crop_guard_ai/models/weather_data.dart';
import 'package:crop_guard_ai/services/weather_service.dart';
import 'package:crop_guard_ai/screens/weather_screen.dart';
import 'package:crop_guard_ai/screens/reports_screen.dart';
import 'package:crop_guard_ai/screens/hotspot_map_screen.dart';
import 'package:crop_guard_ai/screens/crop_health_screen.dart';
import 'package:crop_guard_ai/services/connectivity_service.dart';
import 'package:crop_guard_ai/widgets/offline_status_banner.dart';

class HomeDashboardView extends StatefulWidget {
  final FarmerProfile? farmerProfile;
  final Function(int)? onTabChange;

  const HomeDashboardView({super.key, this.farmerProfile, this.onTabChange});

  @override
  State<HomeDashboardView> createState() => _HomeDashboardViewState();
}

class _HomeDashboardViewState extends State<HomeDashboardView> {
  final WeatherService _weatherService = OpenMeteoWeatherService();
  WeatherData? _weatherData;
  bool _isLoadingWeather = true;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
    _checkConnectivity();
  }

  void _checkConnectivity() {
    ConnectivityService().onConnectivityChanged.listen((ok) {
      if (mounted) setState(() => _isOffline = !ok);
    });
    ConnectivityService().isConnected().then((ok) {
      if (mounted) setState(() => _isOffline = !ok);
    });
  }

  Future<void> _fetchWeather() async {
    final data = await _weatherService.getWeather(widget.farmerProfile);
    if (mounted) setState(() { _weatherData = data; _isLoadingWeather = false; });
  }

  @override
  Widget build(BuildContext context) {
    final name     = widget.farmerProfile?.name ?? 'Farmer';
    final crop     = widget.farmerProfile?.crop ?? '—';
    final stage    = widget.farmerProfile?.cropStage ?? '—';
    final location = widget.farmerProfile != null
        ? '${widget.farmerProfile!.district}, ${widget.farmerProfile!.state}'
        : '—';
    final land     = widget.farmerProfile?.landArea.toString() ?? '—';

    return SafeArea(
      child: Column(
        children: [
          if (_isOffline) const OfflineStatusBanner(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  // ── Header ──────────────────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Good morning, $name 👋',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text("Let's check your crop health today.",
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.textSecondary)),
                          ],
                        ),
                      ),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.eco_outlined,
                            color: AppTheme.primaryGreen, size: 22),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Farm Hero Card ───────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primaryGreen, const Color(0xFF0D5238)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryGreen.withValues(alpha: 0.28),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('YOUR FARM',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 11,
                                fontWeight: FontWeight.w600, letterSpacing: 1.4)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _heroStat('Crop', crop),
                            ),
                            Container(width: 1, height: 36, color: Colors.white24),
                            Expanded(child: _heroStat('Stage', stage)),
                            Container(width: 1, height: 36, color: Colors.white24),
                            Expanded(child: _heroStat('Land', '$land ac')),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined,
                                color: Colors.white60, size: 14),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(location,
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 13)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Check Crop Health CTA ────────────────────────────────
                  _ctaButton(
                    onTap: () {
                      if (widget.onTabChange != null) {
                        widget.onTabChange!(1);
                      } else {
                        Navigator.push(context, MaterialPageRoute(
                            builder: (_) => CropHealthScreen(
                                farmerProfile: widget.farmerProfile)));
                      }
                    },
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.center_focus_strong,
                              color: Colors.white, size: 26),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Check Crop Health',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 17,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              Text('Analyze a crop image for diseases or pests',
                                  style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.8),
                                      fontSize: 13)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right,
                            color: Colors.white70, size: 22),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Supporting Grid ──────────────────────────────────────
                  Text('Quick Access',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(color: AppTheme.textSecondary)),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.1,
                    children: [
                      _buildWeatherCard(context),
                      _gridCard(
                        icon: Icons.warning_amber_rounded,
                        iconColor: AppTheme.warning,
                        title: 'Disease Risk',
                        subtitle: 'Prototype check',
                        onTap: () => widget.onTabChange?.call(1),
                      ),
                      _gridCard(
                        icon: Icons.article_outlined,
                        iconColor: AppTheme.primaryGreen,
                        title: 'Reports',
                        subtitle: 'Saved health records',
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const ReportsScreen())),
                      ),
                      _gridCard(
                        icon: Icons.map_outlined,
                        iconColor: const Color(0xFF7B5EA7),
                        title: 'Hotspot Map',
                        subtitle: 'Disease & pest areas',
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const HotspotMapScreen())),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── AI Assistant Card ────────────────────────────────────
                  _aiCard(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Widgets ────────────────────────────────────────────────────────────────

  Widget _heroStat(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white60, fontSize: 11,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 3),
          Text(value,
              style: const TextStyle(color: Colors.white, fontSize: 15,
                  fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _ctaButton({required VoidCallback onTap, required Widget child}) {
    return Material(
      color: AppTheme.primaryGreen,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: child,
        ),
      ),
    );
  }

  Widget _buildWeatherCard(BuildContext context) {
    if (_isLoadingWeather) {
      return _gridCard(
        icon: Icons.cloud_outlined,
        iconColor: const Color(0xFF4A90B8),
        title: 'Weather',
        subtitle: 'Loading...',
        onTap: () {},
        loading: true,
      );
    }
    final temp = _weatherData != null
        ? '${_weatherData!.temperature.toStringAsFixed(1)}°C'
        : 'Unavailable';
    final sub = _weatherData != null ? 'Live weather' : 'Offline';
    return _gridCard(
      icon: Icons.cloud_outlined,
      iconColor: const Color(0xFF4A90B8),
      title: temp,
      subtitle: sub,
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => WeatherScreen(weatherData: _weatherData))),
    );
  }

  Widget _gridCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool loading = false,
  }) {
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 2),
              )
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: loading
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: iconColor))
                    : Icon(icon, color: iconColor, size: 20),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _aiCard(BuildContext context) {
    return Material(
      color: AppTheme.accent.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () => widget.onTabChange?.call(2),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: AppTheme.accent.withValues(alpha: 0.3)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.auto_awesome,
                    color: AppTheme.accent, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ask CropGuard AI',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary)),
                    const SizedBox(height: 2),
                    Text('Get guidance about your crop',
                        style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: AppTheme.textSecondary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
