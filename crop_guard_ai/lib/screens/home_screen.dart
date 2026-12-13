import 'package:flutter/material.dart';
import 'package:crop_guard_ai/theme/app_theme.dart';
import 'package:crop_guard_ai/models/farmer_profile.dart';
import 'package:crop_guard_ai/screens/home_dashboard_view.dart';
import 'package:crop_guard_ai/screens/crop_health_screen.dart';
import 'package:crop_guard_ai/screens/ai_assistant_screen.dart';
import 'package:crop_guard_ai/screens/reports_screen.dart';
import 'package:crop_guard_ai/screens/farmer_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final FarmerProfile? farmerProfile;
  const HomeScreen({super.key, this.farmerProfile});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomeDashboardView(farmerProfile: widget.farmerProfile, onTabChange: _onTabTapped),
      CropHealthScreen(farmerProfile: widget.farmerProfile),
      AIAssistantScreen(farmerProfile: widget.farmerProfile),
      const ReportsScreen(),
      _ProfileSummaryView(profile: widget.farmerProfile),
    ];
  }

  void _onTabTapped(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 16,
              offset: const Offset(0, -2),
            )
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppTheme.primaryGreen,
          unselectedItemColor: const Color(0xFF9CA8A0),
          backgroundColor: AppTheme.surface,
          elevation: 0,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w400, fontSize: 11),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined),   activeIcon: Icon(Icons.home),           label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.eco_outlined),    activeIcon: Icon(Icons.eco),            label: 'Health'),
            BottomNavigationBarItem(icon: Icon(Icons.auto_awesome_outlined), activeIcon: Icon(Icons.auto_awesome), label: 'AI'),
            BottomNavigationBarItem(icon: Icon(Icons.article_outlined),activeIcon: Icon(Icons.article),        label: 'Reports'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline),  activeIcon: Icon(Icons.person),         label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

// ── Profile Summary ──────────────────────────────────────────────────────────
class _ProfileSummaryView extends StatelessWidget {
  final FarmerProfile? profile;
  const _ProfileSummaryView({required this.profile});

  @override
  Widget build(BuildContext context) {
    final p = profile;
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('My Farm Profile'),
        backgroundColor: AppTheme.surface,
      ),
      body: p == null
          ? const Center(child: Text('No profile found.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Avatar card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primaryGreen, const Color(0xFF0D5238)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.person, color: Colors.white, size: 30),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              const Text('CropGuard AI Farmer',
                                  style: TextStyle(color: Colors.white70, fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _infoCard([
                    _row(Icons.grass_outlined,        'Crop',      p.crop),
                    _row(Icons.timeline_outlined,     'Crop Stage',p.cropStage),
                    _row(Icons.location_on_outlined,  'Location',  '${p.district}, ${p.state}'),
                    _row(Icons.landscape_outlined,    'Land Area', '${p.landArea} acres'),
                  ]),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Start New Demo / Re-enter Profile'),
                    onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const FarmerProfileScreen()),
                      (r) => false,
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      foregroundColor: AppTheme.primaryGreen,
                      side: const BorderSide(color: AppTheme.primaryGreen),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _infoCard(List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)],
      ),
      child: Column(children: rows),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryGreen, size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label,
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          ),
          Text(value,
              style: const TextStyle(
                  color: AppTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
