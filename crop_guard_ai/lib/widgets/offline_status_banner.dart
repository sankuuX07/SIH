import 'package:flutter/material.dart';
import 'package:crop_guard_ai/theme/app_theme.dart';

class OfflineStatusBanner extends StatelessWidget {
  const OfflineStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppTheme.warning.withValues(alpha: 0.12),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off_outlined, color: AppTheme.warning, size: 14),
          const SizedBox(width: 8),
          const Text(
            'Offline  •  Local reports available',
            style: TextStyle(
              color: AppTheme.warning,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
