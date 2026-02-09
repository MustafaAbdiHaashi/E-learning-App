import 'package:flutter/material.dart';
import '../../widgets/course_image.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/course.dart';
import '../../utils/app_state.dart';
import 'lessons_tab.dart';
import 'reviews_tab.dart';
import '../payment/payment_screen.dart';
import '../teacher/edit_course_screen.dart';
import '../chat/chat_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final Course course;

  const CourseDetailScreen({
    super.key,
    required this.course,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _enrollCourse() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PaymentScreen(course: widget.course),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isFavorite =
        appState.userProfile.favoriteCourses.contains(widget.course.id);
    final isEnrolled =
        appState.userProfile.enrolledCourses.contains(widget.course.id);
    final isStudent = appState.userProfile.role == UserRole.student;
    final isLocked = isStudent && !isEnrolled;
    final canMessage = isEnrolled &&
        isStudent &&
        widget.course.teacherId != appState.userProfile.id;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // App Bar with Course Image
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'course-${widget.course.id}',
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primaryColor.withOpacity(0.7),
                        AppTheme.primaryColor,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: CourseImage(
                    thumbnail: widget.course.thumbnail,
                    iconSize: 100,
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.white,
                ),
                onPressed: () {
                  appState.toggleFavorite(widget.course.id);
                },
              ),
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: () {},
              ),
              if (appState.userProfile.role == UserRole.admin ||
                  (appState.userProfile.role == UserRole.teacher &&
                      widget.course.teacherId == appState.userProfile.id))
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.white),
                  onPressed: () {
                    _showDeleteCourseDialog(context, appState);
                  },
                ),
            ],
          ),

          // Course Content
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppTheme.spacingL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.course.category,
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      // Course Title
                      Text(
                        widget.course.title,
                        style: AppTheme.heading2,
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      // Instructor Info
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: AppTheme.primaryColor,
                            child: Text(
                              widget.course.instructorImage,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.course.instructor,
                                style: AppTheme.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Course Instructor',
                                style: AppTheme.bodySmall,
                              ),
                            ],
                          ),
                          if (canMessage) ...[
                            const Spacer(),
                            IconButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ChatScreen(
                                      courseId: widget.course.id,
                                      courseTitle: widget.course.title,
                                      otherUserId: widget.course.teacherId,
                                      otherUserName: widget.course.instructor,
                                      otherUserAvatar:
                                          widget.course.instructorImage,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.chat_bubble_outline),
                              color: AppTheme.primaryColor,
                              tooltip: 'Chat with Instructor',
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppTheme.spacingL),

                      // Course Stats
                      Row(
                        children: [
                          _buildStatItem(
                            icon: Icons.star,
                            value: widget.course.rating.toString(),
                            label: '${widget.course.reviewCount} reviews',
                            color: Colors.amber,
                          ),
                          const SizedBox(width: AppTheme.spacingL),
                          _buildStatItem(
                            icon: Icons.people,
                            value:
                                '${(widget.course.studentCount / 1000).toStringAsFixed(1)}k',
                            label: 'Students',
                            color: AppTheme.infoColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      Row(
                        children: [
                          _buildStatItem(
                            icon: Icons.access_time,
                            value: widget.course.duration,
                            label: 'Duration',
                            color: AppTheme.secondaryColor,
                          ),
                          const SizedBox(width: AppTheme.spacingL),
                          if (widget.course.hasCertificate)
                            _buildStatItem(
                              icon: Icons.workspace_premium,
                              value: 'Certificate',
                              label: 'Included',
                              color: AppTheme.accentColor,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Tab Bar
                Container(
                  color: AppTheme.cardColor,
                  child: TabBar(
                    controller: _tabController,
                    labelColor: AppTheme.primaryColor,
                    unselectedLabelColor: AppTheme.textSecondary,
                    indicatorColor: AppTheme.primaryColor,
                    tabs: const [
                      Tab(text: 'About'),
                      Tab(text: 'Lessons'),
                      Tab(text: 'Reviews'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Tab Bar View
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAboutTab(),
                LessonsTab(
                  lessons: widget.course.lessons,
                  courseId: widget.course.id,
                  isLocked: isLocked,
                ),
                ReviewsTab(
                  rating: widget.course.rating,
                  reviews: widget.course.reviews,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Price',
                  style: AppTheme.bodySmall,
                ),
                Text(
                  '\$${widget.course.price.toStringAsFixed(2)}',
                  style: AppTheme.heading2.copyWith(
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(width: AppTheme.spacingL),
            Expanded(
              child: isStudent
                  ? (isEnrolled
                      ? ElevatedButton(
                          onPressed: () {
                            _tabController.animateTo(1); // Go to Lessons tab
                          },
                          child: const Text('Start Learning'),
                        )
                      : ElevatedButton(
                          onPressed: _enrollCourse,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Enroll Now'),
                        ))
                  : (appState.userProfile.role == UserRole.admin ||
                          widget.course.teacherId == appState.userProfile.id)
                      ? ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    EditCourseScreen(course: widget.course),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.infoColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Edit Course'),
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: const Text(
                            'View Only Mode',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: AppTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: AppTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAboutTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Course Description',
            style: AppTheme.heading3,
          ),
          const SizedBox(height: AppTheme.spacingM),
          Text(
            widget.course.description,
            style: AppTheme.bodyMedium.copyWith(
              height: 1.6,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXL),
          Text(
            'What You\'ll Learn',
            style: AppTheme.heading3,
          ),
          const SizedBox(height: AppTheme.spacingM),
          _buildLearningPoint('Master the fundamentals and advanced concepts'),
          _buildLearningPoint('Build real-world projects from scratch'),
          _buildLearningPoint('Get hands-on experience with industry tools'),
          _buildLearningPoint('Earn a certificate upon completion'),
        ],
      ),
    );
  }

  Widget _buildLearningPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle,
            color: AppTheme.successColor,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: AppTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteCourseDialog(BuildContext context, AppState appState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Course'),
        content: const Text(
            'Are you sure you want to delete this course? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              appState.deleteCourse(widget.course.id);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back from detail screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Course deleted')),
              );
            },
            style:
                ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
