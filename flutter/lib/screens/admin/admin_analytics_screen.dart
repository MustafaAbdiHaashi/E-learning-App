import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_state.dart';
import '../../models/course.dart';

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshData();
    });
  }

  Future<void> _refreshData() async {
    final appState = Provider.of<AppState>(context, listen: false);
    await Future.wait([
      appState.fetchAllUsers(),
      appState.fetchAllCourses(),
      appState.fetchAllEnrollments(),
    ]);
  }

  String _getTimeAgo(DateTime? dateTime) {
    if (dateTime == null) return 'Unknown';
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()}y ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()}mo ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  List<_ActivityItem> _getRecentActivity(AppState appState) {
    final List<_ActivityItem> activities = [];

    // 1. New Enrollments
    for (var enrollment in appState.allEnrollments) {
      activities.add(_ActivityItem(
        message:
            '${enrollment.studentName} enrolled in ${enrollment.course.title}',
        timestamp: enrollment.enrolledAt,
        type: ActivityType.enrollment,
      ));
    }

    // 2. NewCourses
    for (var course in appState.allCourses) {
      if (course.createdAt != null) {
        activities.add(_ActivityItem(
          message: '${course.instructor} uploaded ${course.title}',
          timestamp: course.createdAt!,
          type: ActivityType.courseUpload,
        ));
      }
    }

    // 3. New Users
    for (var user in appState.allUsers) {
      if (user.createdAt != null) {
        activities.add(_ActivityItem(
          message: 'New ${user.role.name} ${user.name} joined',
          timestamp: user.createdAt!,
          type: ActivityType.registration,
        ));
      }
    }

    // Sort by timestamp descending
    activities.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    // Return top 20
    return activities.take(20).toList();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final recentActivities = _getRecentActivity(appState);

    final totalRevenue = appState.allCourses
        .fold(0.0, (sum, course) => sum + (course.price * course.studentCount));
    final totalEnrollments =
        appState.allCourses.fold(0, (sum, course) => sum + course.studentCount);

    final totalUsers = appState.allUsers.length;
    final studentCount =
        appState.allUsers.where((u) => u.role == UserRole.student).length;
    final teacherCount =
        appState.allUsers.where((u) => u.role == UserRole.teacher).length;
    final adminCount =
        appState.allUsers.where((u) => u.role == UserRole.admin).length;

    final studentPercentage = totalUsers > 0 ? studentCount / totalUsers : 0.0;
    final teacherPercentage = totalUsers > 0 ? teacherCount / totalUsers : 0.0;
    final adminPercentage = totalUsers > 0 ? adminCount / totalUsers : 0.0;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Admin Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Platform Overview', style: AppTheme.heading3),
              const SizedBox(height: AppTheme.spacingM),
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      'Total Users',
                      '${appState.allUsers.length}',
                      Icons.people,
                      AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                  Expanded(
                    child: _buildStatItem(
                      'Total Courses',
                      '${appState.allCourses.length}',
                      Icons.book,
                      AppTheme.successColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingM),
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      'Revenue',
                      '\$${totalRevenue.toStringAsFixed(0)}',
                      Icons.attach_money,
                      AppTheme.secondaryColor,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                  Expanded(
                    child: _buildStatItem(
                      'Enrollments',
                      '$totalEnrollments',
                      Icons.assignment_turned_in,
                      AppTheme.infoColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingXL),
              const Text('User Distribution', style: AppTheme.heading3),
              const SizedBox(height: AppTheme.spacingM),
              _buildDistributionCard(
                  'Students', studentPercentage, Colors.green),
              _buildDistributionCard(
                  'Teachers', teacherPercentage, Colors.blue),
              _buildDistributionCard('Admins', adminPercentage, Colors.red),
              const SizedBox(height: AppTheme.spacingXL),
              const Text('Recent Activity', style: AppTheme.heading3),
              const SizedBox(height: AppTheme.spacingM),
              if (recentActivities.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppTheme.spacingXL),
                    child: Text('No recent activity'),
                  ),
                )
              else
                ...recentActivities.map((activity) => _buildActivityItem(
                      activity.message,
                      _getTimeAgo(activity.timestamp),
                    )),
            ],
          ),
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

enum ActivityType { enrollment, courseUpload, registration }

class _ActivityItem {
  final String message;
  final DateTime timestamp;
  final ActivityType type;

  _ActivityItem({
    required this.message,
    required this.timestamp,
    required this.type,
  });
}
