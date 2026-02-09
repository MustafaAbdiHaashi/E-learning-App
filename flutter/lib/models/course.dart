enum UserRole { admin, teacher, student }

enum UserStatus { active, pending, disabled }

class Course {
  final String id;
  final String title;
  final String category;
  final String instructor;
  final String instructorImage;
  final String teacherId; // Added to track course owner
  final String thumbnail;
  final double rating;
  final int reviewCount;
  final int studentCount;
  final double price;
  final String description;
  final String duration;
  final bool hasCertificate;
  final List<Lesson> lessons;
  final List<Review> reviews;
  final double progress;
  final String status; // 'ongoing', 'completed', 'not_started'
  final DateTime? createdAt;

  Course({
    required this.id,
    required this.title,
    required this.category,
    required this.instructor,
    required this.instructorImage,
    required this.teacherId,
    required this.thumbnail,
    required this.rating,
    required this.reviewCount,
    required this.studentCount,
    required this.price,
    required this.description,
    required this.duration,
    required this.hasCertificate,
    required this.lessons,
    required this.reviews,
    this.progress = 0.0,
    this.status = 'not_started',
    this.createdAt,
  });

  Course copyWith({
    String? status,
    double? progress,
  }) {
    return Course(
      id: id,
      title: title,
      category: category,
      instructor: instructor,
      instructorImage: instructorImage,
      teacherId: teacherId,
      thumbnail: thumbnail,
      rating: rating,
      reviewCount: reviewCount,
      studentCount: studentCount,
      price: price,
      description: description,
      duration: duration,
      hasCertificate: hasCertificate,
      lessons: lessons,
      reviews: reviews,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      createdAt: createdAt,
    );
  }
}

class Lesson {
  final String id;
  final String title;
  final String duration;
  final int number;
  final String? videoUrl;
  final bool isCompleted;

  Lesson({
    required this.id,
    required this.title,
    required this.duration,
    required this.number,
    this.videoUrl,
    this.isCompleted = false,
  });

  Lesson copyWith({
    String? id,
    String? title,
    String? duration,
    int? number,
    String? videoUrl,
    bool? isCompleted,
  }) {
    return Lesson(
      id: id ?? this.id,
      title: title ?? this.title,
      duration: duration ?? this.duration,
      number: number ?? this.number,
      videoUrl: videoUrl ?? this.videoUrl,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class Review {
  final String id;
  final String userName;
  final String userAvatar;
  final double rating;
  final String comment;
  final String date;

  Review({
    required this.id,
    required this.userName,
    required this.userAvatar,
    required this.rating,
    required this.comment,
    required this.date,
  });
}

class CourseCategory {
  final String id;
  final String name;
  final String icon;
  final int courseCount;

  CourseCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.courseCount,
  });
}

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String password; // Added password
  final String avatar;
  final UserRole role; // Added role
  final UserStatus status; // Added status
  final List<String> favoriteCourses;
  final List<String> enrolledCourses;
  final DateTime? createdAt;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.avatar,
    this.role = UserRole.student,
    this.status = UserStatus.active,
    required this.favoriteCourses,
    this.enrolledCourses = const [],
    this.createdAt,
  });
}

class Enrollment {
  final String id;
  final Course course;
  final String studentName; // Added for platform activity
  final String studentAvatar; // Added for platform activity
  final String status; // 'ongoing', 'completed'
  final int progress;
  final List<String> completedLessons;
  final DateTime enrolledAt;
  final DateTime? completedAt;

  Enrollment({
    required this.id,
    required this.course,
    this.studentName = 'Student',
    this.studentAvatar = '👤',
    required this.status,
    required this.progress,
    required this.completedLessons,
    required this.enrolledAt,
    this.completedAt,
  });
}
