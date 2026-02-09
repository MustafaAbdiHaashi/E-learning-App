import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('Clear All'),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        itemCount: 5,
        itemBuilder: (context, index) {
          return _buildNotificationItem(
            icon: index % 2 == 0
                ? Icons.local_offer_outlined
                : Icons.school_outlined,
            title: index % 2 == 0 ? 'New Offer Available!' : 'Course Update',
            message: index % 2 == 0
                ? 'Get 50% off on all premium courses. Claim your deal now!'
                : 'A new lesson has been added to your "Flutter Basics" course.',
            time: '${index + 1}h ago',
            isRead: index > 1,
          );
        },
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required String title,
    required String message,
    required String time,
    required bool isRead,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      color:
          isRead ? AppTheme.cardColor : AppTheme.primaryColor.withOpacity(0.05),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppTheme.primaryColor),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style: AppTheme.bodyLarge.copyWith(
                    fontWeight: isRead ? FontWeight.normal : FontWeight.bold)),
            Text(time, style: AppTheme.bodySmall),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(message,
              style: AppTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
        ),
        onTap: () {},
      ),
    );
  }
}
