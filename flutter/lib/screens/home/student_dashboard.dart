import 'package:flutter/material.dart';
import '../../widgets/course_image.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_state.dart';
import '../../models/course.dart';
import '../course/course_detail_screen.dart';
import '../../widgets/home_sections.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final user = appState.userProfile;
    final ongoing = appState.ongoingCourses;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(user),
              const SearchBarSection(),
              const PromotionalBanner(),
              const SizedBox(height: AppTheme.spacingXL),
              const CategorySection(),
              const SizedBox(height: AppTheme.spacingXL),
              _buildStats(appState),
              const SizedBox(height: AppTheme.spacingXL),
              if (ongoing.isNotEmpty) ...[
                _buildSectionLabel('Continue Learning'),
                const SizedBox(height: AppTheme.spacingM),
                _buildOngoingCard(context, ongoing.first),
                const SizedBox(height: AppTheme.spacingXL),
              ],
              _buildSectionLabel('Recommended for You'),
              const SizedBox(height: AppTheme.spacingM),
              _buildRecommendations(context, appState.allCourses),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(UserProfile user) {
    return Row(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
          child: Text(user.avatar, style: const TextStyle(fontSize: 30)),
        ),
        const SizedBox(width: AppTheme.spacingM),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome back,', style: AppTheme.bodySmall),
            Text(user.name, style: AppTheme.heading2),
          ],
        ),
        const Spacer(),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_none),
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.cardColor,
          ),
        ),
      ],
    );
  }

  Widget _buildStats(AppState appState) {
    return Row(
      children: [
        _buildStatCard('Enrolled', appState.enrolledCourses.length.toString(),
            Icons.book, Colors.blue),
        const SizedBox(width: AppTheme.spacingM),
        _buildStatCard('Completed', appState.completedCourses.length.toString(),
            Icons.check_circle, Colors.green),
      ],
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusL),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: AppTheme.spacingM),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: AppTheme.heading3),
                Text(label, style: AppTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTheme.heading3),
        TextButton(onPressed: () {}, child: const Text('See All')),
      ],
    );
  }

  Widget _buildOngoingCard(BuildContext context, Course course) {
    return Card(
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
                builder: (_) => CourseDetailScreen(course: course)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusM),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.radiusM),
                      child: CourseImage(
                        thumbnail: course.thumbnail,
                        iconSize: 32,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.title,
                          style: AppTheme.bodyLarge
                              .copyWith(fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          course.instructor,
                          style: AppTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingL),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Overall Progress', style: AppTheme.bodySmall),
                  Text('${(course.progress * 100).toInt()}%',
                      style: AppTheme.bodySmall.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: course.progress,
                  minHeight: 8,
                  backgroundColor: AppTheme.backgroundColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecommendations(BuildContext context, List<Course> courses) {
    return SizedBox(
      height: 240,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: courses.length,
        itemBuilder: (context, index) {
          final course = courses[index];
          return Container(
            width: 200,
            margin: const EdgeInsets.only(right: AppTheme.spacingM),
            child: Card(
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => CourseDetailScreen(course: course)),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacingM),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppTheme.radiusM),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppTheme.radiusM),
                          child: CourseImage(
                            thumbnail: course.thumbnail,
                            iconSize: 40,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingM),
                      Text(course.title,
                          style: AppTheme.bodyMedium
                              .copyWith(fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 14, color: Colors.amber),
                          Text(' ${course.rating}', style: AppTheme.bodySmall),
                          const Spacer(),
                          Text('\$${course.price}',
                              style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
