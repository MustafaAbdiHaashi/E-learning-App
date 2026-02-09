import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Help & Support'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSupportCard(
              context,
              Icons.chat_bubble_outline,
              'Live Chat',
              'Speak with our support team',
              AppTheme.infoColor,
            ),
            const SizedBox(height: AppTheme.spacingM),
            _buildSupportCard(
              context,
              Icons.email_outlined,
              'Email Support',
              'support@elearning.com',
              AppTheme.primaryColor,
            ),
            const SizedBox(height: AppTheme.spacingXL),
            Text('Frequently Asked Questions', style: AppTheme.heading3),
            const SizedBox(height: AppTheme.spacingM),
            _buildFAQTile('How do I reset my password?'),
            _buildFAQTile('How many courses can I enroll in?'),
            _buildFAQTile('Can I access courses offline?'),
            _buildFAQTile('How do I get a certificate?'),
            _buildFAQTile('Is there a refund policy?'),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportCard(BuildContext context, IconData icon, String title,
      String subtitle, Color color) {
    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title,
            style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: AppTheme.bodySmall),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {},
      ),
    );
  }

  Widget _buildFAQTile(String question) {
    return ExpansionTile(
      title: Text(question, style: AppTheme.bodyLarge),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
            style: AppTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
