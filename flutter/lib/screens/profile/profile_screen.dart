import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_state.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';
import 'notifications_screen.dart';
import 'help_screen.dart';
import 'about_screen.dart';
import '../admin/admin_dashboard.dart';
import '../admin/admin_analytics_screen.dart';
import '../courses/course_list_screen.dart';
import '../teacher/add_course_screen.dart';
import '../auth/signin_screen.dart';
import '../../models/course.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final user = appState.userProfile;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingXL),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppTheme.primaryColor,
                    backgroundImage: user.avatar.startsWith('http')
                        ? NetworkImage(user.avatar)
                        : null,
                    child: user.avatar.startsWith('http')
                        ? null
                        : Text(
                            user.avatar,
                            style: const TextStyle(fontSize: 50),
                          ),
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  Text(
                    user.name,
                    style: AppTheme.heading2,
                  ),
                  const SizedBox(height: AppTheme.spacingS),
                  Text(
                    user.email,
                    style: AppTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppTheme.spacingS),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: user.role == UserRole.admin
                          ? Colors.red.withOpacity(0.1)
                          : user.role == UserRole.teacher
                              ? Colors.blue.withOpacity(0.1)
                              : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      user.role.name.toUpperCase(),
                      style: TextStyle(
                        color: user.role == UserRole.admin
                            ? Colors.red
                            : user.role == UserRole.teacher
                                ? Colors.blue
                                : Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Stats Cards
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingL,
              ),
              child: Row(
                children: [
                  if (user.role == UserRole.student) ...[
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.school,
                        value: '${appState.enrolledCourses.length}',
                        label: 'Enrolled',
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ] else if (user.role == UserRole.teacher) ...[
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.upload_file,
                        value:
                            '${appState.allCourses.where((c) => c.teacherId == user.id).length}',
                        label: 'My Uploads',
                        color: AppTheme.infoColor,
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.people,
                        value: '${appState.allUsers.length}',
                        label: 'Total Users',
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                  const SizedBox(width: AppTheme.spacingM),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.check_circle,
                      value: user.role == UserRole.student
                          ? '${appState.completedCourses.length}'
                          : '${appState.allCourses.length}',
                      label: user.role == UserRole.student
                          ? 'Completed'
                          : 'All Courses',
                      color: AppTheme.successColor,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.favorite,
                      value: '${user.favoriteCourses.length}',
                      label: 'Favorites',
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingXL),

            // Menu Items
            // Role-Specific Section
            if (user.role == UserRole.admin) ...[
              _buildMenuItem(
                context,
                icon: Icons.admin_panel_settings,
                title: 'User Management',
                subtitle: 'Register teachers & manage users',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AdminDashboard(),
                    ),
                  );
                },
              ),
              _buildMenuItem(
                context,
                icon: Icons.dashboard,
                title: 'Admin Analytics',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AdminAnalyticsScreen(),
                    ),
                  );
                },
              ),
            ],

            if (user.role == UserRole.teacher) ...[
              _buildMenuItem(
                context,
                icon: Icons.library_add,
                title: 'Create New Course',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AddCourseScreen(),
                    ),
                  );
                },
              ),
              _buildMenuItem(
                context,
                icon: Icons.my_library_books,
                title: 'My Managed Courses',
                onTap: () {
                  final managedCourses = appState.allCourses
                      .where((c) => c.teacherId == user.id)
                      .toList();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CourseListScreen(
                        title: 'My Managed Courses',
                        courses: managedCourses,
                      ),
                    ),
                  );
                },
              ),
            ],

            _buildMenuItem(
              context,
              icon: Icons.person_outline,
              title: 'Edit Profile',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const EditProfileScreen(),
                  ),
                );
              },
            ),
            if (user.role == UserRole.student)
              _buildMenuItem(
                context,
                icon: Icons.favorite_outlined,
                title: 'My Favorites',
                subtitle: '${user.favoriteCourses.length} courses',
                onTap: () {
                  final favoriteCourses = appState.allCourses
                      .where((c) => user.favoriteCourses.contains(c.id))
                      .toList();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CourseListScreen(
                        title: 'My Favorites',
                        courses: favoriteCourses,
                      ),
                    ),
                  );
                },
              ),
            _buildMenuItem(
              context,
              icon: Icons.notifications_outlined,
              title: 'Notifications',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                );
              },
            ),
            _buildMenuItem(
              context,
              icon: Icons.settings_outlined,
              title: 'Settings',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SettingsScreen(),
                  ),
                );
              },
            ),
            _buildMenuItem(
              context,
              icon: Icons.help_outlined,
              title: 'Help & Support',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const HelpSupportScreen(),
                  ),
                );
              },
            ),
            _buildMenuItem(
              context,
              icon: Icons.info_outlined,
              title: 'About',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AboutScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: AppTheme.spacingL),

            // Danger Zone
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingL,
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        _showDeleteAccountDialog(context);
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.errorColor),
                        foregroundColor: AppTheme.errorColor,
                      ),
                      child: const Text('Delete Account'),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        _showLogoutDialog(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.errorColor,
                      ),
                      child: const Text('Logout'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingXL),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTheme.heading3.copyWith(color: color),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingL,
        vertical: 4,
      ),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryColor),
        title: Text(title, style: AppTheme.bodyLarge),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Provider.of<AppState>(context, listen: false).logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const SignInScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Account deletion requested'),
                  backgroundColor: AppTheme.errorColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
