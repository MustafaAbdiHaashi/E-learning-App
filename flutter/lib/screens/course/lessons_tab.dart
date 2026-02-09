import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/course.dart';
import '../../utils/app_state.dart';
import 'video_player_screen.dart';

class LessonsTab extends StatelessWidget {
  final List<Lesson> lessons;
  final bool isLocked;
  final String courseId;

  const LessonsTab({
    super.key,
    required this.lessons,
    required this.courseId,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      itemCount: lessons.length,
      itemBuilder: (context, index) {
        final lesson = lessons[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: lesson.isCompleted
                    ? AppTheme.successColor
                    : AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: lesson.isCompleted
                    ? const Icon(
                        Icons.check,
                        color: Colors.white,
                      )
                    : Text(
                        '${lesson.number}',
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
              ),
            ),
            title: Text(
              lesson.title,
              style: AppTheme.bodyLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.play_circle_outline,
                    size: 16,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    lesson.duration,
                    style: AppTheme.bodySmall,
                  ),
                  if (lesson.isCompleted) ...[
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Completed',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.successColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing: Icon(
              isLocked
                  ? Icons.lock
                  : (lesson.isCompleted
                      ? Icons.check_circle
                      : Icons.play_circle_fill),
              color: isLocked
                  ? AppTheme.textLight
                  : (lesson.isCompleted
                      ? AppTheme.successColor
                      : AppTheme.primaryColor),
            ),
            onTap: () {
              if (isLocked) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Please enroll to access course content')),
                );
                return;
              }
              // Update progress on server
              Provider.of<AppState>(context, listen: false)
                  .updateLessonProgress(courseId, lesson.title);

              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => VideoPlayerScreen(lesson: lesson),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
