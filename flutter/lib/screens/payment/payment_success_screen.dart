import 'package:flutter/material.dart';
import '../../widgets/course_image.dart';
import '../../theme/app_theme.dart';
import '../../models/course.dart';
import '../home/main_navigation.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final Course course;

  const PaymentSuccessScreen({
    super.key,
    required this.course,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;
            final isSmall = height < 600;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingL,
                vertical: AppTheme.spacingL,
              ),
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(minHeight: height - AppTheme.spacingL * 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Success Icon
                    Container(
                      width: isSmall ? 80 : 120,
                      height: isSmall ? 80 : 120,
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_circle,
                        size: isSmall ? 50 : 80,
                        color: AppTheme.successColor,
                      ),
                    ),
                    SizedBox(
                        height:
                            isSmall ? AppTheme.spacingL : AppTheme.spacingXL),

                    // Success Message
                    Text(
                      'Payment Successful! 🎉',
                      style: AppTheme.heading1.copyWith(
                        color: AppTheme.successColor,
                        fontSize: isSmall ? 24 : 32,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppTheme.spacingM),

                    const Text(
                      'Congratulations! You have successfully enrolled in',
                      style: AppTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppTheme.spacingS),

                    Text(
                      course.title,
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                        height:
                            isSmall ? AppTheme.spacingL : AppTheme.spacingXL),

                    // Course Info Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.spacingL),
                        child: Column(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusM,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusM),
                                child: CourseImage(
                                  thumbnail: course.thumbnail,
                                  iconSize: 32,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spacingM),
                            Text(
                              'Start Learning Now!',
                              style: AppTheme.heading3,
                            ),
                            const SizedBox(height: AppTheme.spacingS),
                            const Text(
                              'Your course is now available in "My Courses"',
                              style: AppTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingXL),

                    // Action Buttons
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const MainNavigation(initialIndex: 2),
                            ),
                            (route) => false,
                          );
                        },
                        child: const Text('Go to My Courses'),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingM),

                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => const MainNavigation(),
                            ),
                            (route) => false,
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.primaryColor),
                        ),
                        child: Text(
                          'Back to Home',
                          style: AppTheme.buttonText.copyWith(
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
