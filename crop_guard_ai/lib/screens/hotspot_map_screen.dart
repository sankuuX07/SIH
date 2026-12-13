import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:crop_guard_ai/models/hotspot.dart';
import 'package:crop_guard_ai/services/hotspot_service.dart';
import 'package:crop_guard_ai/services/connectivity_service.dart';
import 'package:crop_guard_ai/widgets/offline_status_banner.dart';
import 'package:crop_guard_ai/theme/app_theme.dart';

class HotspotMapScreen extends StatefulWidget {
  const HotspotMapScreen({super.key});

  @override
  State<HotspotMapScreen> createState() => _HotspotMapScreenState();
}

class _HotspotMapScreenState extends State<HotspotMapScreen> {
  final MockHotspotService _hotspotService = MockHotspotService();
  List<Hotspot> _allHotspots = [];
  List<Hotspot> _filtered = [];
  bool _isLoading = true;
  bool _isOffline = false;
  String _selectedType = 'All';
  String _selectedRisk = 'All';

  @override
  void initState() {
    super.initState();
    _loadHotspots();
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

  Future<void> _loadHotspots() async {
    final data = await _hotspotService.getHotspots();
    if (mounted) setState(() { _allHotspots = data; _isLoading = false; _applyFilters(); });
  }

  void _applyFilters() {
    setState(() {
      _filtered = _allHotspots.where((h) {
        final matchType = _selectedType == 'All' ||
            h.issueType.toUpperCase() == _selectedType.toUpperCase();
        final matchRisk = _selectedRisk == 'All' ||
            h.riskLevel.toUpperCase() == _selectedRisk.toUpperCase();
        return matchType && matchRisk;
      }).toList();
    });
  }

  void _showDetails(Hotspot h) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                    color: AppTheme.sageGreen.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),

            // Demo label
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, color: AppTheme.accent, size: 13),
                  SizedBox(width: 6),
                  Text('Demo / Prototype Data — not real surveillance',
                      style: TextStyle(fontSize: 11, color: AppTheme.accent)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(h.cropName,
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary)),
                      const SizedBox(height: 4),
                      Text(h.issueName,
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary)),
                    ],
                  ),
                ),
                AppTheme.riskBadge(h.riskLevel),
              ],
            ),
            const SizedBox(height: 16),

            _detailRow('Location',   h.locationName),
            _detailRow('Type',       h.issueType),
            _detailRow('Reports',    h.reportCount.toString()),
            _detailRow('Date',
                '${h.reportedDate.day.toString().padLeft(2,'0')} '
                '${_month(h.reportedDate.month)} '
                '${h.reportedDate.year}'),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Close', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total    = _filtered.length;
    final highRisk = _filtered.where((h) => h.riskLevel.toUpperCase() == 'HIGH').length;
    final disease  = _filtered.where((h) => h.issueType.toUpperCase() == 'DISEASE').length;
    final pest     = _filtered.where((h) => h.issueType.toUpperCase() == 'PEST').length;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Disease & Pest Hotspots'),
        backgroundColor: AppTheme.surface,
      ),
      body: Column(
        children: [
          if (_isOffline) const OfflineStatusBanner(),

          // Demo disclaimer
          Container(
            color: AppTheme.background,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                const Icon(Icons.map_outlined,
                    color: AppTheme.textSecondary, size: 14),
                const SizedBox(width: 6),
                const Text('Demo / Prototype Data only',
                    style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),

          // Summary stats
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8)
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _stat('Total',     total.toString(),     AppTheme.primaryGreen),
                _vDiv(),
                _stat('High Risk', highRisk.toString(),  AppTheme.danger),
                _vDiv(),
                _stat('Disease',   disease.toString(),   AppTheme.warning),
                _vDiv(),
                _stat('Pest',      pest.toString(),      const Color(0xFF7B5EA7)),
              ],
            ),
          ),

          // Filters
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(child: _filterDropdown('Type', ['All', 'Disease', 'Pest'],
                    _selectedType, (v) {
                  setState(() => _selectedType = v!);
                  _applyFilters();
                })),
                const SizedBox(width: 12),
                Expanded(child: _filterDropdown('Risk', ['All', 'High', 'Medium', 'Low'],
                    _selectedRisk, (v) {
                  setState(() => _selectedRisk = v!);
                  _applyFilters();
                })),
              ],
            ),
          ),

          // Map
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.primaryGreen))
                : Stack(
                    children: [
                      FlutterMap(
                        options: const MapOptions(
                          initialCenter: LatLng(19.7515, 75.7139),
                          initialZoom: 6.0,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.crop_guard_ai',
                          ),
                          MarkerLayer(
                            markers: _filtered.map((h) => Marker(
                              point: LatLng(h.latitude, h.longitude),
                              width: 44,
                              height: 44,
                              child: GestureDetector(
                                onTap: () => _showDetails(h),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppTheme.riskColor(h.riskLevel),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                    boxShadow: [
                                      BoxShadow(
                                          color: AppTheme.riskColor(h.riskLevel)
                                              .withValues(alpha: 0.4),
                                          blurRadius: 8)
                                    ],
                                  ),
                                  child: const Icon(Icons.warning_rounded,
                                      color: Colors.white, size: 20),
                                ),
                              ),
                            )).toList(),
                          ),
                        ],
                      ),
                      // Demo watermark
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text('Demo Data',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color)),
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _vDiv() =>
      Container(width: 1, height: 32, color: AppTheme.sageGreen.withValues(alpha: 0.3));

  Widget _filterDropdown(String label, List<String> options, String value,
      ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.sageGreen.withValues(alpha: 0.4)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: Text(label,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          items: options
              .map((o) => DropdownMenuItem(
                    value: o,
                    child: Text(o,
                        style: const TextStyle(
                            fontSize: 14, color: AppTheme.textPrimary)),
                  ))
              .toList(),
          onChanged: onChanged,
          dropdownColor: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13, color: AppTheme.textSecondary)),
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
