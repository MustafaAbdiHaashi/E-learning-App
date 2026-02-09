import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_state.dart';

class AdminAnalyticsScreen extends StatelessWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Admin Analytics'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Platform Overview', style: AppTheme.heading3),
            const SizedBox(height: AppTheme.spacingM),
            Row(
              children: [
                Expanded(
                    child: _buildStatItem(
                        'Total Users',
                        '${appState.allUsers.length}',
                        Icons.people,
                        AppTheme.primaryColor)),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                    child: _buildStatItem(
                        'Total Courses',
                        '${appState.allCourses.length}',
                        Icons.book,
                        AppTheme.successColor)),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            Row(
              children: [
                Expanded(
                    child: _buildStatItem('Revenue', '\$12,450',
                        Icons.attach_money, AppTheme.secondaryColor)),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                    child: _buildStatItem('Enrollments', '458',
                        Icons.assignment_turned_in, AppTheme.infoColor)),
              ],
            ),
            const SizedBox(height: AppTheme.spacingXL),
            Text('User Distribution', style: AppTheme.heading3),
            const SizedBox(height: AppTheme.spacingM),
            _buildDistributionCard('Students', 0.75, Colors.green),
            _buildDistributionCard('Teachers', 0.20, Colors.blue),
            _buildDistributionCard('Admins', 0.05, Colors.red),
            const SizedBox(height: AppTheme.spacingXL),
            Text('Recent Activity', style: AppTheme.heading3),
            const SizedBox(height: AppTheme.spacingM),
            _buildActivityItem(
                'Alice enrolled in Flutter Basics', '2 mins ago'),
            _buildActivityItem(
                'Sarah (Teacher) uploaded New Course', '15 mins ago'),
            _buildActivityItem('John updated his profile', '1h ago'),
            _buildActivityItem('New user Bob registered', '3h ago'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(value, style: AppTheme.heading2),
            Text(label, style: AppTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _buildDistributionCard(String label, double percentage, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTheme.bodyMedium),
              Text('${(percentage * 100).toInt()}%',
                  style:
                      AppTheme.bodySmall.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: color.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String message, String time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 8, color: AppTheme.primaryColor),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: AppTheme.bodyMedium)),
          Text(time, style: AppTheme.bodySmall),
        ],
      ),
    );
  }
}
