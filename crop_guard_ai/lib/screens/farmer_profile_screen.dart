import 'package:flutter/material.dart';
import 'package:crop_guard_ai/screens/home_screen.dart';
import 'package:crop_guard_ai/theme/app_theme.dart';
import 'package:crop_guard_ai/models/farmer_profile.dart';

class FarmerProfileScreen extends StatefulWidget {
  const FarmerProfileScreen({super.key});

  @override
  State<FarmerProfileScreen> createState() => _FarmerProfileScreenState();
}

class _FarmerProfileScreenState extends State<FarmerProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _name;
  String? _state = 'Maharashtra';
  String? _district;
  String? _crop;
  String? _cropStage;
  double? _landArea;

  final List<String> _states = [
    'Maharashtra', 'Gujarat', 'Karnataka', 'Punjab', 'Haryana', 'Uttar Pradesh', 'Rajasthan'
  ];
  final List<String> _crops = ['Tomato', 'Potato', 'Soybean', 'Cotton', 'Wheat', 'Rice'];
  final List<String> _cropStages = [
    'Seedling', 'Vegetative', 'Flowering', 'Fruiting', 'Harvest'
  ];

  void _saveAndContinue() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final profile = FarmerProfile(
        name: _name!,
        state: _state!,
        district: _district!,
        crop: _crop!,
        cropStage: _cropStage!,
        landArea: _landArea!,
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomeScreen(farmerProfile: profile)),
      );
    }
  }

  InputDecoration _fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppTheme.textSecondary, size: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top header section
              Container(
                color: AppTheme.primaryGreen,
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.eco_outlined, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Text('CropGuard AI',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('Farmer Profile',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5)),
                    const SizedBox(height: 6),
                    Text('Tell us about your farm to get started',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 15)),
                  ],
                ),
              ),

              // Form
              Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _sectionLabel('PERSONAL DETAILS'),
                      const SizedBox(height: 10),
                      _card([
                        TextFormField(
                          decoration: _fieldDecoration('Farmer Name', Icons.person_outline),
                          textInputAction: TextInputAction.next,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your name' : null,
                          onSaved: (v) => _name = v?.trim(),
                        ),
                      ]),
                      const SizedBox(height: 20),
                      _sectionLabel('LOCATION'),
                      const SizedBox(height: 10),
                      _card([
                        DropdownButtonFormField<String>(
                          decoration: _fieldDecoration('State', Icons.map_outlined),
                          initialValue: _state,
                          items: _states
                              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (v) => setState(() => _state = v),
                          validator: (v) => v == null ? 'Please select a state' : null,
                          onSaved: (v) => _state = v,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          decoration: _fieldDecoration('District', Icons.location_city_outlined),
                          textInputAction: TextInputAction.next,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your district' : null,
                          onSaved: (v) => _district = v?.trim(),
                        ),
                      ]),
                      const SizedBox(height: 20),
                      _sectionLabel('CROP DETAILS'),
                      const SizedBox(height: 10),
                      _card([
                        DropdownButtonFormField<String>(
                          decoration: _fieldDecoration('Crop', Icons.grass_outlined),
                          items: _crops
                              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) => setState(() => _crop = v),
                          validator: (v) => v == null ? 'Please select a crop' : null,
                          onSaved: (v) => _crop = v,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          decoration: _fieldDecoration('Crop Stage', Icons.timeline_outlined),
                          items: _cropStages
                              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (v) => setState(() => _cropStage = v),
                          validator: (v) => v == null ? 'Please select a crop stage' : null,
                          onSaved: (v) => _cropStage = v,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          decoration: _fieldDecoration('Land Area (acres)', Icons.landscape_outlined),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          textInputAction: TextInputAction.done,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Please enter land area';
                            if (double.tryParse(v.trim()) == null) return 'Please enter a valid number';
                            return null;
                          },
                          onSaved: (v) => _landArea = double.tryParse(v?.trim() ?? ''),
                        ),
                      ]),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: _saveAndContinue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Continue', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward, size: 20),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(label,
        style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
            letterSpacing: 1.1));
  }

  Widget _card(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}
