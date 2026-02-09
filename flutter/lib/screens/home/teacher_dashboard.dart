import 'package:flutter/material.dart';
import '../../widgets/course_image.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_state.dart';
import '../../models/course.dart';
import '../course/course_detail_screen.dart';
import '../teacher/add_course_screen.dart';
import '../chat/conversation_list_screen.dart';
import '../../widgets/home_sections.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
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
      appState.fetchAllCourses(),
      // Add other relevant fetches for teacher if any (e.g. notifications, messages)
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final user = appState.userProfile;
    final myCourses = appState.allCourses
        .where((c) => c.teacherId == user.id || user.role == UserRole.admin)
        .toList();

    // Stats calculation
    int totalStudents = 0;
    double totalRating = 0;
    int ratedCourses = 0;
    for (var c in myCourses) {
      totalStudents += c.studentCount;
      if (c.rating > 0) {
        totalRating += c.rating;
        ratedCourses++;
      }
    }
    double avgRating = ratedCourses == 0 ? 0 : totalRating / ratedCourses;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppTheme.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, user),
                const SearchBarSection(),
                const PromotionalBanner(),
                const SizedBox(height: AppTheme.spacingXL),
                const CategorySection(),
                const SizedBox(height: AppTheme.spacingXL),
                _buildStats(myCourses.length, totalStudents, avgRating),
                const SizedBox(height: AppTheme.spacingXL),
                _buildSectionLabel('My Uploaded Courses', () {
                  // Navigate to more if needed
                }),
                const SizedBox(height: AppTheme.spacingM),
                if (myCourses.isEmpty)
                  _buildEmptyState(context)
                else
                  _buildCourseGrid(context, myCourses),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddCourseScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New Course'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserProfile user) {
    return Row(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: AppTheme.infoColor.withOpacity(0.2),
          child: Text(user.avatar, style: const TextStyle(fontSize: 30)),
        ),
        const SizedBox(width: AppTheme.spacingM),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Instructor Portal',
                style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.infoColor, fontWeight: FontWeight.bold)),
            Text(user.name, style: AppTheme.heading2),
          ],
        ),
        const Spacer(),
        IconButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ConversationListScreen()),
            );
          },
          icon: const Icon(Icons.message_outlined),
          tooltip: 'Messages',
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.cardColor,
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: () {
            _refreshData();
          },
          icon: const Icon(Icons.analytics_outlined),
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.cardColor,
          ),
        ),
      ],
    );
  }

  Widget _buildStats(int courseCount, int studentCount, double avgRating) {
    String studentDisplay;
    if (studentCount >= 1000) {
      studentDisplay = '${(studentCount / 1000).toStringAsFixed(1)}k';
    } else {
      studentDisplay = studentCount.toString();
    }

    return Row(
      children: [
        _buildStatCard('Courses', courseCount.toString(), Icons.library_books,
            Colors.blue),
        const SizedBox(width: AppTheme.spacingM),
        _buildStatCard('Students', studentDisplay, Icons.people, Colors.orange),
        const SizedBox(width: AppTheme.spacingM),
        _buildStatCard(
            'Rating', avgRating.toStringAsFixed(1), Icons.star, Colors.amber),
      ],
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: AppTheme.spacingL, horizontal: AppTheme.spacingS),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusL),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(value, style: AppTheme.heading3),
            Text(label,
                style: AppTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTheme.heading3),
        TextButton(onPressed: onTap, child: const Text('View All')),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXL),
        child: Column(
          children: [
            const Icon(Icons.cloud_upload_outlined,
                size: 64, color: AppTheme.textLight),
            const SizedBox(height: AppTheme.spacingM),
            Text('No courses uploaded yet', style: AppTheme.bodyLarge),
            const SizedBox(height: 8),
            Text('Start sharing your knowledge with the world',
                style: AppTheme.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseGrid(BuildContext context, List<Course> courses) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: courses.length,
      itemBuilder: (context, index) {
        final course = courses[index];
        return Card(
          margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
          child: ListTile(
            contentPadding: const EdgeInsets.all(AppTheme.spacingM),
            leading: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppTheme.infoColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
                child: CourseImage(
                  thumbnail: course.thumbnail,
                  iconSize: 30,
                ),
              ),
            ),
            title: Text(course.title,
                style:
                    AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('${course.studentCount} students • ${course.rating} ⭐',
                    style: AppTheme.bodySmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('ACTIVE',
                          style: TextStyle(
                              color: AppTheme.successColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold)),
                    ),
                    const Spacer(),
                    Text('\$${course.price}',
                        style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => CourseDetailScreen(course: course)),
              );
            },
          ),
        );
      },
    );
  }
}
