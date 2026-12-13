import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:crop_guard_ai/models/farmer_profile.dart';
import 'package:crop_guard_ai/services/crop_detection_service.dart';
import 'package:crop_guard_ai/theme/app_theme.dart';
import 'package:crop_guard_ai/screens/disease_result_screen.dart';

class CropHealthScreen extends StatefulWidget {
  final FarmerProfile? farmerProfile;
  const CropHealthScreen({super.key, this.farmerProfile});

  @override
  State<CropHealthScreen> createState() => _CropHealthScreenState();
}

class _CropHealthScreenState extends State<CropHealthScreen> {
  File? _selectedImage;
  bool _isAnalyzing = false;
  final ImagePicker _picker = ImagePicker();
  final CropDetectionService _detectionService = MockCropDetectionService();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(source: source, imageQuality: 85);
      if (file != null && mounted) {
        setState(() => _selectedImage = File(file.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to load image. Please try again.')),
        );
      }
    }
  }

  Future<void> _analyzeCrop() async {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or capture a crop image first.')),
      );
      return;
    }
    if (_isAnalyzing) return;
    setState(() => _isAnalyzing = true);
    try {
      final cropName = widget.farmerProfile?.crop ?? 'Tomato';
      final result = await _detectionService.analyzeImage(_selectedImage!.path, cropName);
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => DiseaseResultScreen(
            result: result,
            imageFile: _selectedImage!,
            farmerProfile: widget.farmerProfile,
          ),
        ));
      }
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final crop  = widget.farmerProfile?.crop  ?? '—';
    final stage = widget.farmerProfile?.cropStage ?? '—';

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Crop Health Check'),
        backgroundColor: AppTheme.surface,
      ),
      body: _isAnalyzing ? _buildAnalyzingState() : _buildContent(crop, stage),
    );
  }

  Widget _buildAnalyzingState() {
    return Container(
      color: AppTheme.background,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(
                    strokeWidth: 3, color: AppTheme.primaryGreen),
              ),
            ),
            const SizedBox(height: 24),
            Text('Analyzing crop image...',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: AppTheme.textPrimary)),
            const SizedBox(height: 8),
            const Text('This may take a moment',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(String crop, String stage) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Intro
          Text('Upload or capture a crop image',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: AppTheme.textSecondary)),
          const SizedBox(height: 20),

          // Image picker actions
          Row(
            children: [
              Expanded(
                child: _pickButton(
                  onTap: () => _pickImage(ImageSource.camera),
                  icon: Icons.camera_alt_outlined,
                  label: 'Take Photo',
                  primary: true,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _pickButton(
                  onTap: () => _pickImage(ImageSource.gallery),
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  primary: false,
                ),
              ),
            ],
          ),

          // Image preview
          if (_selectedImage != null) ...[
            const SizedBox(height: 24),
            _sectionLabel('IMAGE PREVIEW'),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.file(
                  _selectedImage!,
                  height: 240,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Crop context
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.grass_outlined,
                      color: AppTheme.primaryGreen, size: 18),
                  const SizedBox(width: 10),
                  Text('$crop  •  $stage',
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Analyze button
            ElevatedButton(
              onPressed: _analyzeCrop,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.biotech_outlined, color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Text('Analyze Crop',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ] else ...[
            const SizedBox(height: 32),
            // Empty placeholder
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: AppTheme.sageGreen.withValues(alpha: 0.4),
                    style: BorderStyle.solid),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined,
                      size: 48,
                      color: AppTheme.textSecondary.withValues(alpha: 0.4)),
                  const SizedBox(height: 12),
                  Text('No image selected',
                      style: TextStyle(
                          color: AppTheme.textSecondary.withValues(alpha: 0.6),
                          fontSize: 14)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _pickButton({
    required VoidCallback onTap,
    required IconData icon,
    required String label,
    required bool primary,
  }) {
    return Material(
      color: primary ? AppTheme.primaryGreen : AppTheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: primary
                ? null
                : Border.all(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.4)),
            boxShadow: primary
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                    )
                  ],
          ),
          child: Column(
            children: [
              Icon(icon,
                  color: primary ? Colors.white : AppTheme.primaryGreen,
                  size: 28),
              const SizedBox(height: 6),
              Text(label,
                  style: TextStyle(
                      color: primary ? Colors.white : AppTheme.primaryGreen,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(label,
        style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
            letterSpacing: 1.2));
  }
}
