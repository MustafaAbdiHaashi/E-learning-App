import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/course.dart';
import '../course/course_detail_screen.dart';
import '../../widgets/course_card.dart';

class CourseListScreen extends StatelessWidget {
  final String title;
  final List<Course> courses;

  const CourseListScreen({
    super.key,
    required this.title,
    required this.courses,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(title),
      ),
      body: courses.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              itemCount: courses.length,
              itemBuilder: (context, index) {
                final course = courses[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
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
                          builder: (_) => CourseDetailScreen(course: course),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.book_outlined, size: 80, color: AppTheme.textLight),
          const SizedBox(height: 16),
          Text(
            'No courses found',
            style: AppTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
