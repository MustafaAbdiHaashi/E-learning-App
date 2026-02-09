import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('About'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Column(
          children: [
            const SizedBox(height: AppTheme.spacingXL),
            const Icon(Icons.school, size: 80, color: AppTheme.primaryColor),
            const SizedBox(height: AppTheme.spacingM),
            Text('E-Learning App', style: AppTheme.heading2),
            Text('Version 1.0.0', style: AppTheme.bodySmall),
            const SizedBox(height: AppTheme.spacingXXL),
            const Text(
              'Our platform is dedicated to providing high-quality educational content to students worldwide. Whether you are looking to master a new skill or advance in your career, we have the right courses for you.',
              textAlign: TextAlign.center,
              style: AppTheme.bodyLarge,
            ),
            const SizedBox(height: AppTheme.spacingXXL),
            _buildAboutTile('Website', 'www.elearning.com'),
            _buildAboutTile('Contact Us', 'hello@elearning.com'),
            _buildAboutTile('Follow Us', '@elearning_app'),
            const SizedBox(height: AppTheme.spacingXXL),
            Text(
              '© 2026 E-Learning Platform. All rights reserved.',
              style: AppTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutTile(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
          Text(value,
              style:
                  AppTheme.bodyMedium.copyWith(color: AppTheme.primaryColor)),
        ],
      ),
    );
  }
}
