import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_state.dart';
import '../../widgets/course_card.dart';
import '../../widgets/course_image.dart';
import '../course/course_detail_screen.dart';
import '../../widgets/home_sections.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(appState),

              // Search, Banner, and Categories
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppTheme.spacingL),
                child: Column(
                  children: [
                    SearchBarSection(),
                    PromotionalBanner(),
                    SizedBox(height: AppTheme.spacingXL),
                    CategorySection(),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacingXL),

              // Popular Courses
              _buildPopularCourses(context, appState),
              const SizedBox(height: AppTheme.spacingXL),

              // Top Related Courses
              _buildRelatedCourses(context, appState),
              const SizedBox(height: AppTheme.spacingXL),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppState appState) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, ${appState.userProfile.name.split(' ')[0]}! 👋',
                style: AppTheme.heading2,
              ),
              const SizedBox(height: 4),
              Text(
                'What do you want to learn today?',
                style: AppTheme.bodyMedium,
              ),
            ],
          ),
          CircleAvatar(
            radius: 24,
            backgroundColor: AppTheme.primaryColor,
            backgroundImage: appState.userProfile.avatar.startsWith('http')
                ? NetworkImage(appState.userProfile.avatar)
                : null,
            child: appState.userProfile.avatar.startsWith('http')
                ? null
                : Text(
                    appState.userProfile.avatar,
                    style: const TextStyle(fontSize: 24),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularCourses(BuildContext context, AppState appState) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingL,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Popular Courses',
                style: AppTheme.heading3,
              ),
              TextButton(
                onPressed: () {},
                child: const Text('See All'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spacingM),
        SizedBox(
          height: 320,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingL,
            ),
            itemCount: appState.allCourses.length,
            itemBuilder: (context, index) {
              final course = appState.allCourses[index];
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: CourseCard(
                  id: course.id,
                  title: course.title,
                  category: course.category,
                  instructor: course.instructor,
                  thumbnail: course.thumbnail,
                  rating: course.rating,
                  reviewCount: course.reviewCount,
                  studentCount: course.studentCount,
                  price: course.price,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CourseDetailScreen(
                          course: course,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRelatedCourses(BuildContext context, AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingL,
          ),
          child: const Text(
            'Top Related Courses',
            style: AppTheme.heading3,
          ),
        ),
        const SizedBox(height: AppTheme.spacingM),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingL,
          ),
          itemCount:
              appState.allCourses.length > 3 ? 3 : appState.allCourses.length,
          itemBuilder: (context, index) {
            if (appState.allCourses.isEmpty) return const SizedBox();
            final course = appState.allCourses[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CourseDetailScreen(
                        course: course,
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(AppTheme.radiusL),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryColor.withOpacity(0.7),
                              AppTheme.primaryColor,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusM,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusM,
                          ),
                          child: CourseImage(
                            thumbnail: course.thumbnail,
                            iconSize: 32,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              course.title,
                              style: AppTheme.bodyLarge.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              course.instructor,
                              style: AppTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  size: 14,
                                  color: Colors.amber,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${course.rating} (${course.reviewCount})',
                                  style: AppTheme.bodySmall,
                                ),
                                const Spacer(),
                                Text(
                                  '\$${course.price}',
                                  style: AppTheme.bodyLarge.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
