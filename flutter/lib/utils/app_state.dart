import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/course.dart';
import '../models/message.dart';
import '../services/social_auth_service.dart';

class AppState extends ChangeNotifier {
  UserProfile? _userProfile;
  bool _isLoading = true;
  bool _isDarkMode = false;
  final String _baseUrl = 'http://127.0.0.1:5000/api';
  String? _token;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _userProfile != null;
  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  final List<UserProfile> _allUsers = [
    UserProfile(
      id: '1',
      name: 'Admin User',
      email: 'admin@elearning.com',
      password: 'admin123',
      avatar: '🛡️',
      role: UserRole.admin,
      status: UserStatus.active,
      favoriteCourses: [],
      enrolledCourses: [],
    ),
    UserProfile(
      id: '2',
      name: 'Sarah Johnson',
      email: 'sarah@teacher.com',
      password: 'teacher123',
      avatar: '👩‍🏫',
      role: UserRole.teacher,
      status: UserStatus.active,
      favoriteCourses: [],
      enrolledCourses: [],
    ),
    UserProfile(
      id: '3',
      name: 'John Student',
      email: 'student@elearning.com',
      password: 'student123',
      avatar: '👤',
      role: UserRole.student,
      status: UserStatus.active,
      favoriteCourses: [],
      enrolledCourses: [],
    ),
    UserProfile(
      id: '4',
      name: 'Laki User',
      email: 'laki@gmail.com',
      password: '123456',
      avatar: '👤',
      role: UserRole.student,
      status: UserStatus.active,
      favoriteCourses: [],
      enrolledCourses: [],
    ),
  ];

  AppState() {
    _init();
  }

  Future<void> _init() async {
    await checkLoginStatus();
    await fetchAllCourses();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token != null) {
      _isDarkMode = prefs.getBool('is_dark_mode') ?? false;
      _token = token;
      try {
        final response = await http.get(
          Uri.parse('$_baseUrl/auth/profile'),
          headers: {
            'Authorization': 'Bearer $_token',
          },
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          _userProfile = UserProfile(
            id: data['_id'],
            name: data['name'],
            email: data['email'],
            password: '',
            avatar: data['avatar'] ??
                (data['role'] == 'admin'
                    ? '🛡️'
                    : (data['role'] == 'teacher' ? '👩‍🏫' : '👤')),
            role: data['role'] == 'admin'
                ? UserRole.admin
                : (data['role'] == 'teacher'
                    ? UserRole.teacher
                    : UserRole.student),
            status: UserStatus.active,
            favoriteCourses: [],
            enrolledCourses: List<String>.from(data['enrolledCourses'] ?? []),
          );
          await fetchMyCourses();
          if (_userProfile!.role == UserRole.admin) {
            await fetchAllUsers();
          }
        } else {
          // Token expired or invalid
          await logout();
        }
      } catch (e) {
        debugPrint('Error checking login status: $e');
        // Keep offline if needed, or logout
      }
    }
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    try {
      await _socialAuthService.signOut();
    } catch (e) {
      debugPrint('Error during social sign out: $e');
    }
    _token = null;
    _userProfile = null;
    _myEnrollments = [];
    notifyListeners();
  }

  // Password Reset
  Future<void> forgotPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email.trim().toLowerCase()}),
      );

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw data['message'] ?? 'Failed to send reset code';
      }
    } catch (e) {
      debugPrint('Forgot password error: $e');
      rethrow;
    }
  }

  Future<void> verifyResetCode(String email, String code) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/verify-reset-code'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim().toLowerCase(),
          'code': code.trim(),
        }),
      );

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw data['message'] ?? 'Invalid or expired code';
      }
    } catch (e) {
      debugPrint('Verify code error: $e');
      rethrow;
    }
  }

  Future<void> resetPassword(
      String email, String code, String newPassword) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/auth/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim().toLowerCase(),
          'code': code.trim(),
          'newPassword': newPassword,
        }),
      );

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw data['message'] ?? 'Failed to reset password';
      }
    } catch (e) {
      debugPrint('Reset password error: $e');
      rethrow;
    }
  }

  Future<void> verifySignupEmail(String email, String code) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/verify-email'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim().toLowerCase(),
          'code': code.trim(),
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _token = data['token'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);

        _userProfile = UserProfile(
          id: data['_id'],
          name: data['name'],
          email: data['email'],
          password: '',
          avatar: data['avatar'] ?? '👤',
          role: data['role'] == 'admin'
              ? UserRole.admin
              : (data['role'] == 'teacher'
                  ? UserRole.teacher
                  : UserRole.student),
          status: UserStatus.active,
          favoriteCourses: [],
          enrolledCourses: List<String>.from(data['enrolledCourses'] ?? []),
        );

        notifyListeners();
      } else {
        final data = jsonDecode(response.body);
        throw data['message'] ?? 'Invalid verification code';
      }
    } catch (e) {
      debugPrint('Verify signup email error: $e');
      rethrow;
    }
  }

  Future<void> resendVerificationCode(String email) async {
    try {
      final response = await http.post(
        Uri.parse(
            '$_baseUrl/auth/forgot-password'), // reusing for now as it sends a code
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email.trim().toLowerCase()}),
      );

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw data['message'] ?? 'Failed to resend code';
      }
    } catch (e) {
      debugPrint('Resend verification error: $e');
      rethrow;
    }
  }

  // Social Auth
  final SocialAuthService _socialAuthService = SocialAuthService();

  Future<void> loginWithGoogle() async {
    _isLoading = true;
    notifyListeners();

    try {
      final googleUser = await _socialAuthService.signInWithGoogle();
      if (googleUser != null) {
        await _backendSocialLogin(
          email: googleUser.email,
          name: googleUser.displayName ?? googleUser.email.split('@')[0],
          avatar: googleUser.photoUrl,
          provider: 'google',
        );
      } else {
        _isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      _isLoading = false;
      debugPrint('Google Sign In Failed: $e');
      notifyListeners();
    }
  }

  Future<void> loginWithFacebook() async {
    _isLoading = true;
    notifyListeners();

    try {
      final userData = await _socialAuthService.signInWithFacebook();
      if (userData != null) {
        await _backendSocialLogin(
          email: userData['email'],
          name: userData['name'],
          avatar: userData['picture']?['data']?['url'],
          provider: 'facebook',
        );
      } else {
        _isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      _isLoading = false;
      debugPrint('Facebook Sign In Failed: $e');
      notifyListeners();
    }
  }

  Future<void> _backendSocialLogin({
    required String email,
    required String name,
    String? avatar,
    required String provider,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/social-login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'name': name,
          'avatar': avatar,
          'provider': provider,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        _token = data['token'];

        // Save token
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);

        // Refresh profile
        await checkLoginStatus();
      } else {
        debugPrint('Social Login Backend Failed: ${response.body}');
      }
    } catch (e) {
      debugPrint('Connection error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Enrollment> _myEnrollments = []; // Real enrollment data
  List<Enrollment> _allEnrollments = []; // Admin view of all platform activity
  List<Course> _allCourses =
      _getMockCourses(); // Initially mock, will be updated from server

  UserProfile get userProfile =>
      _userProfile ??
      _allUsers[
          2]; // Fallback to a mock student if null for safety in some UI parts, but isLoggedIn should be checked first
  List<UserProfile> get allUsers => _allUsers;
  List<Enrollment> get myEnrollments => _myEnrollments;
  List<Enrollment> get allEnrollments => _allEnrollments;
  List<Course> get enrolledCourses => _myEnrollments.map((e) {
        return e.course.copyWith(
          progress: e.progress / 100.0,
          status: e.status,
        );
      }).toList();

  List<Course> get allCourses => _allCourses;

  List<Enrollment> get ongoingEnrollments =>
      _myEnrollments.where((e) => e.status == 'ongoing').toList();

  List<Enrollment> get completedEnrollments =>
      _myEnrollments.where((e) => e.status == 'completed').toList();

  List<CourseCategory> get categories {
    final List<CourseCategory> baseCategories = [
      CourseCategory(id: '1', name: 'Design', icon: '🎨', courseCount: 0),
      CourseCategory(id: '2', name: 'Development', icon: '💻', courseCount: 0),
      CourseCategory(id: '3', name: 'Business', icon: '💼', courseCount: 0),
      CourseCategory(id: '4', name: 'Marketing', icon: '📊', courseCount: 0),
      CourseCategory(id: '5', name: 'Photography', icon: '📷', courseCount: 0),
      CourseCategory(id: '6', name: 'Music', icon: '🎵', courseCount: 0),
    ];

    return baseCategories.map((cat) {
      final count = _allCourses
          .where((c) => c.category.toLowerCase() == cat.name.toLowerCase())
          .length;
      return CourseCategory(
        id: cat.id,
        name: cat.name,
        icon: cat.icon,
        courseCount: count,
      );
    }).toList();
  }

  List<Course> get ongoingCourses => _myEnrollments
      .where((e) => e.status == 'ongoing')
      .map((e) => e.course.copyWith(
            progress: e.progress / 100.0,
            status: e.status,
          ))
      .toList();

  List<Course> get completedCourses => _myEnrollments
      .where((e) => e.status == 'completed')
      .map((e) => e.course.copyWith(
            progress: e.progress / 100.0,
            status: e.status,
          ))
      .toList();

  // Fetch all users from database (Admin only)
  Future<void> fetchAllUsers() async {
    if (_userProfile?.role != UserRole.admin) return;

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/auth/users'),
        headers: {
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _allUsers.clear();

        for (var userData in data) {
          _allUsers.add(UserProfile(
            id: userData['_id'],
            name: userData['name'],
            email: userData['email'],
            password: '', // Don't store password from backend
            avatar: userData['role'] == 'admin'
                ? '🛡️'
                : (userData['role'] == 'teacher' ? '👩‍🏫' : '👤'),
            role: userData['role'] == 'admin'
                ? UserRole.admin
                : (userData['role'] == 'teacher'
                    ? UserRole.teacher
                    : UserRole.student),
            status: UserStatus.active,
            favoriteCourses: [],
            enrolledCourses:
                List<String>.from(userData['enrolledCourses'] ?? []),
            createdAt: userData['createdAt'] != null
                ? DateTime.parse(userData['createdAt'])
                : null,
          ));
        }

        notifyListeners();
        debugPrint('Fetched ${_allUsers.length} users from database');
      } else {
        throw Exception('Failed to fetch users: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error fetching users: $e');
      rethrow;
    }
  }

  Future<void> fetchAllEnrollments() async {
    if (_userProfile?.role != UserRole.admin) return;

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/courses/admin/enrollments'),
        headers: {
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _allEnrollments = data.map((json) {
          final courseJson = json['course'];
          final studentJson = json['student'];
          return Enrollment(
            id: json['_id'],
            status: json['status'],
            progress: json['progress'],
            completedLessons: List<String>.from(json['completedLessons'] ?? []),
            enrolledAt: DateTime.parse(json['enrolledAt']),
            completedAt: json['completedAt'] != null
                ? DateTime.parse(json['completedAt'])
                : null,
            course: _courseFromBackend(courseJson),
            studentName: studentJson?['name'] ?? 'Student',
            studentAvatar: studentJson?['avatar'] ?? '👤',
          );
        }).toList();
        notifyListeners();
        debugPrint('Fetched ${_allEnrollments.length} enrollments for admin');
      }
    } catch (e) {
      debugPrint('Error fetching all enrollments: $e');
    }
  }

  Future<void> updateAnyUser(String userId,
      {String? name, String? email, UserRole? role, UserStatus? status}) async {
    if (_userProfile?.role != UserRole.admin) return;

    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/auth/users/$userId'),
        headers: {
          'Content-Type': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({
          if (name != null) 'name': name,
          if (email != null) 'email': email,
          if (role != null) 'role': role.name,
          // Note: status might need mapping if backend handles it differently
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final index = _allUsers.indexWhere((u) => u.id == userId);
        if (index != -1) {
          final oldUser = _allUsers[index];
          _allUsers[index] = UserProfile(
            id: oldUser.id,
            name: data['name'] ?? oldUser.name,
            email: data['email'] ?? oldUser.email,
            password: oldUser.password,
            avatar: oldUser.avatar,
            role: data['role'] == 'admin'
                ? UserRole.admin
                : (data['role'] == 'teacher'
                    ? UserRole.teacher
                    : UserRole.student),
            status: status ?? oldUser.status,
            favoriteCourses: oldUser.favoriteCourses,
            enrolledCourses: oldUser.enrolledCourses,
          );
          notifyListeners();
        }
      } else {
        throw Exception('Failed to update user: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error updating any user: $e');
      rethrow;
    }
  }

  Future<void> deleteAnyUser(String userId) async {
    if (_userProfile?.role != UserRole.admin) return;

    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/auth/users/$userId'),
        headers: {
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        _allUsers.removeWhere((u) => u.id == userId);
        notifyListeners();
      } else {
        throw Exception('Failed to delete user: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error deleting user: $e');
      rethrow;
    }
  }

  // Admin: Update User Status
  void updateUserStatus(String userId, UserStatus status) {
    if (_userProfile?.role != UserRole.admin) return;

    final userIndex = _allUsers.indexWhere((u) => u.id == userId);
    if (userIndex != -1) {
      final user = _allUsers[userIndex];
      _allUsers[userIndex] = UserProfile(
        id: user.id,
        name: user.name,
        email: user.email,
        password: user.password,
        avatar: user.avatar,
        role: user.role,
        status: status,
        favoriteCourses: user.favoriteCourses,
        enrolledCourses: user.enrolledCourses,
      );
      notifyListeners();
    }
  }

  // Admin/Teacher: Update Course (API Call)
  Future<void> updateCourse(Course updatedCourse) async {
    final index = _allCourses.indexWhere((c) => c.id == updatedCourse.id);
    if (index == -1) return;

    final course = _allCourses[index];
    // Permission check
    if (_userProfile?.role != UserRole.admin &&
        (_userProfile?.role != UserRole.teacher ||
            course.teacherId != _userProfile?.id)) {
      return;
    }

    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/courses/${updatedCourse.id}'),
        headers: {
          'Content-Type': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({
          'title': updatedCourse.title,
          'description': updatedCourse.description,
          'price': updatedCourse.price,
          'category': updatedCourse.category,
          'thumbnail': updatedCourse.thumbnail,
          'content': updatedCourse.lessons
              .map((l) => {
                    'title': l.title,
                    'videoUrl': l.videoUrl,
                    'duration': l.duration,
                  })
              .toList(),
        }),
      );

      if (response.statusCode == 200) {
        await fetchAllCourses();
      }
    } catch (e) {
      debugPrint('Error updating course: $e');
    }
  }

  // Admin: Register Teacher (Save to Database)
  Future<void> registerTeacher(
      String name, String email, String password) async {
    if (_userProfile?.role != UserRole.admin) return;

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/register-teacher'),
        headers: {
          'Content-Type': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);

        // Add the new teacher to the local list
        _allUsers.add(UserProfile(
          id: data['_id'],
          name: data['name'],
          email: data['email'],
          password: '',
          avatar: '👩‍🏫',
          role: UserRole.teacher,
          status: UserStatus.active,
          favoriteCourses: [],
          enrolledCourses: [],
        ));

        notifyListeners();
        debugPrint('Teacher registered successfully: ${data['name']}');
      } else {
        throw Exception('Failed to register teacher: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error registering teacher: $e');
      rethrow;
    }
  }

  // Fetch all courses from backend
  Future<void> fetchAllCourses() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/courses'));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _allCourses = data.map((json) => _courseFromBackend(json)).toList();
        notifyListeners();
        debugPrint('Fetched ${_allCourses.length} courses from server');
      }
    } catch (e) {
      debugPrint('Error fetching all courses: $e');
    }
  }

  // Teacher: Create Course
  Future<void> addCourse(Course course) async {
    if (_userProfile?.role != UserRole.teacher &&
        _userProfile?.role != UserRole.admin) return;

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/courses'),
        headers: {
          'Content-Type': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({
          'title': course.title,
          'description': course.description,
          'price': course.price,
          'category': course.category,
          'thumbnail': course.thumbnail,
          'content': course.lessons
              .map((l) => {
                    'title': l.title,
                    'videoUrl': l.videoUrl,
                    'duration': l.duration,
                  })
              .toList(),
        }),
      );

      if (response.statusCode == 201) {
        // Refresh courses to get real DB data
        await fetchAllCourses();
      }
    } catch (e) {
      debugPrint('Error creating course: $e');
    }
  }

  // Teacher/Admin: Delete Course (Persistent)
  Future<void> deleteCourse(String courseId) async {
    final courseIndex = _allCourses.indexWhere((c) => c.id == courseId);
    if (courseIndex == -1) return;

    final course = _allCourses[courseIndex];
    if (_userProfile?.role == UserRole.admin ||
        (_userProfile?.role == UserRole.teacher &&
            course.teacherId == _userProfile?.id)) {
      try {
        final response = await http.delete(
          Uri.parse('$_baseUrl/courses/$courseId'),
          headers: {
            if (_token != null) 'Authorization': 'Bearer $_token',
          },
        );

        if (response.statusCode == 200) {
          // 1. Remove from all courses list
          _allCourses.removeAt(courseIndex);

          // 2. Remove from current user's enrollment list if they are enrolled
          _myEnrollments.removeWhere((e) => e.course.id == courseId);

          // 3. Update UserProfile's enrolledCourses array
          if (_userProfile != null) {
            final updatedEnrolled =
                List<String>.from(_userProfile!.enrolledCourses);
            if (updatedEnrolled.contains(courseId)) {
              updatedEnrolled.remove(courseId);
              _userProfile = UserProfile(
                id: _userProfile!.id,
                name: _userProfile!.name,
                email: _userProfile!.email,
                password: _userProfile!.password,
                avatar: _userProfile!.avatar,
                role: _userProfile!.role,
                status: _userProfile!.status,
                favoriteCourses: _userProfile!.favoriteCourses,
                enrolledCourses: updatedEnrolled,
              );
            }
          }

          notifyListeners();
          debugPrint('Course $courseId deleted successfully');
        } else {
          throw Exception('Failed to delete course: ${response.body}');
        }
      } catch (e) {
        debugPrint('Error deleting course: $e');
        rethrow;
      }
    }
  }

  String get serverRoot => _baseUrl.replaceAll('/api', '');

  Future<String?> uploadVideo(List<int> bytes, String filename) async {
    try {
      final request =
          http.MultipartRequest('POST', Uri.parse('$_baseUrl/upload/video'));
      request.files.add(http.MultipartFile.fromBytes(
        'video',
        bytes,
        filename: filename,
      ));

      request.headers.addAll({
        if (_token != null) 'Authorization': 'Bearer $_token',
      });

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return '$serverRoot${data['url']}';
      } else {
        debugPrint('Upload failed with status: ${response.statusCode}');
        debugPrint('Response: ${response.body}');
      }
    } catch (e) {
      debugPrint('Upload error: $e');
    }
    return null;
  }

  Future<void> updateProfile(String name, String email,
      {String? password}) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/auth/profile'),
        headers: {
          'Content-Type': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({
          'name': name,
          'email': email,
          if (password != null && password.isNotEmpty) 'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final oldProfile = _userProfile;
        if (oldProfile != null) {
          _userProfile = UserProfile(
            id: data['_id'],
            name: data['name'],
            email: data['email'],
            password: password ?? oldProfile.password,
            avatar: data['avatar'] ?? oldProfile.avatar,
            role: oldProfile.role,
            status: oldProfile.status,
            favoriteCourses: oldProfile.favoriteCourses,
            enrolledCourses: oldProfile.enrolledCourses,
          );

          // Update in allUsers list too
          final index = _allUsers.indexWhere((u) => u.id == _userProfile!.id);
          if (index != -1) _allUsers[index] = _userProfile!;

          notifyListeners();
          debugPrint('Profile updated in database successfully');
        }
      } else {
        throw Exception('Failed to update profile: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error updating profile: $e');
      rethrow;
    }
  }

  void toggleFavorite(String courseId) {
    if (_userProfile == null) return;
    final favorites = List<String>.from(_userProfile!.favoriteCourses);
    if (favorites.contains(courseId)) {
      favorites.remove(courseId);
    } else {
      favorites.add(courseId);
    }
    _userProfile = UserProfile(
      id: _userProfile!.id,
      name: _userProfile!.name,
      email: _userProfile!.email,
      password: _userProfile!.password,
      avatar: _userProfile!.avatar,
      role: _userProfile!.role,
      status: _userProfile!.status,
      favoriteCourses: favorites,
      enrolledCourses: _userProfile!.enrolledCourses,
    );
    notifyListeners();
  }

  Future<void> enrollCourse(Course course) async {
    if (_userProfile?.role != UserRole.student) return;

    // Optimistic update
    final currentEnrolled =
        List<String>.from(_userProfile?.enrolledCourses ?? []);
    if (!currentEnrolled.contains(course.id)) {
      currentEnrolled.add(course.id);

      final previousProfile = _userProfile;

      if (_userProfile != null) {
        _userProfile = UserProfile(
          id: _userProfile!.id,
          name: _userProfile!.name,
          email: _userProfile!.email,
          password: _userProfile!.password,
          avatar: _userProfile!.avatar,
          role: _userProfile!.role,
          status: _userProfile!.status,
          favoriteCourses: _userProfile!.favoriteCourses,
          enrolledCourses: currentEnrolled,
        );
      }
      notifyListeners();

      try {
        final response = await http.post(
          Uri.parse('$_baseUrl/courses/${course.id}/enroll'),
          headers: {
            'Content-Type': 'application/json',
            if (_token != null) 'Authorization': 'Bearer $_token',
          },
        );

        if (response.statusCode == 200) {
          // Success! Sync real data from server
          await fetchMyCourses();
          await fetchAllCourses();
        } else {
          // Revert on failure
          _userProfile = previousProfile;
          notifyListeners();
          throw Exception('Failed to enroll: ${response.body}');
        }
      } catch (e) {
        _userProfile = previousProfile;
        notifyListeners();
        debugPrint('Error enrolling course: $e');
        rethrow;
      }
    }
  }

  // Fetch user's "My Courses" / Enrollments
  Future<void> fetchMyCourses() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/courses/my-courses'),
        headers: {
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _myEnrollments = data.map((json) {
          final courseJson = json['course'];
          return Enrollment(
            id: json['_id'],
            status: json['status'],
            progress: json['progress'],
            completedLessons: List<String>.from(json['completedLessons'] ?? []),
            enrolledAt: DateTime.parse(json['enrolledAt']),
            completedAt: json['completedAt'] != null
                ? DateTime.parse(json['completedAt'])
                : null,
            course: _courseFromBackend(courseJson),
          );
        }).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching my courses: $e');
    }
  }

  // Fetch user's payments
  Future<void> fetchMyPayments() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/auth/my-payments'),
        headers: {
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        // We can store these if we have a UI for it
        debugPrint('Fetched payments: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error fetching payments: $e');
    }
  }

  // Update Progress locally and on server
  Future<void> updateLessonProgress(String courseId, String lessonTitle) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/courses/$courseId/progress'),
        headers: {
          'Content-Type': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({'lessonTitle': lessonTitle}),
      );

      if (response.statusCode == 200) {
        // Refresh my courses to get updated progress
        await fetchMyCourses();
      }
    } catch (e) {
      debugPrint('Error updating progress: $e');
    }
  }

  // Messaging Functions
  Future<List<Message>> fetchMessages(
      String courseId, String otherUserId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/messages/$courseId/$otherUserId'),
        headers: {
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) {
          // Adjust for sender/receiver being populated objects
          // Assuming backend returns populated objects
          return Message.fromJson(json);
        }).toList();
      }
    } catch (e) {
      debugPrint('Error fetching messages: $e');
    }
    return [];
  }

  Future<Message?> sendMessage(
      String courseId, String receiverId, String content) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/messages'),
        headers: {
          'Content-Type': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({
          'receiverId': receiverId,
          'courseId': courseId,
          'content': content,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return Message.fromJson(data);
      } else {
        debugPrint('Failed to send message: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error sending message: $e');
    }
    return null;
  }

  Future<List<Conversation>> fetchConversations() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/messages/conversations'),
        headers: {
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Conversation.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching conversations: $e');
    }
    return [];
  }

  Course _courseFromBackend(Map<String, dynamic> json) {
    if (json['instructor'] == null) {
      debugPrint('Warning: Instructor is null for course: ${json['title']}');
    } else {
      // debugPrint('Instructor data: ${json['instructor']}');
    }

    return Course(
      id: json['_id'],
      title: json['title'],
      category: json['category'],
      instructor: json['instructor']?['name'] ?? 'Instructor',
      instructorImage: '👤',
      teacherId: json['instructor']?['_id'] ?? '',
      thumbnail: json['thumbnail'] ?? '💻',
      rating: 4.5, // Default for now
      reviewCount: 0,
      studentCount: json['enrolledStudents']?.length ?? 0,
      price: json['price'].toDouble(),
      description: json['description'],
      duration: '10h 0m', // Default for now
      hasCertificate: true,
      lessons:
          (json['content'] as List<dynamic>?)?.asMap().entries.map((entry) {
                final idx = entry.key;
                final l = entry.value;
                return Lesson(
                  id: l['_id'] ?? '',
                  title: l['title'] ?? '',
                  duration: l['duration'] ?? '0:00',
                  number: idx + 1,
                  videoUrl: l['videoUrl'] ??
                      'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
                );
              }).toList() ??
              [],
      reviews: [],
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Future<void> login(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPassword = password.trim();

    debugPrint('Login attempt: $cleanEmail');

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': cleanEmail,
          'password': cleanPassword,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _token = data['token'];

        // Save token for persistence
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);

        _userProfile = UserProfile(
          id: data['_id'],
          name: data['name'],
          email: data['email'],
          password: cleanPassword,
          avatar: data['avatar'] ??
              (data['role'] == 'admin'
                  ? '🛡️'
                  : (data['role'] == 'teacher' ? '👩‍🏫' : '👤')),
          role: data['role'] == 'admin'
              ? UserRole.admin
              : (data['role'] == 'teacher'
                  ? UserRole.teacher
                  : UserRole.student),
          status: UserStatus.active,
          favoriteCourses: [],
          enrolledCourses: List<String>.from(data['enrolledCourses'] ?? []),
        );

        notifyListeners();
        debugPrint('Login successful for: ${data['name']}');

        // Fetch user courses/enrollments
        await fetchMyCourses();

        // Fetch all courses to sync with real DB
        await fetchAllCourses();

        // Fetch all users if admin
        if (_userProfile!.role == UserRole.admin) {
          await fetchAllUsers();
        }
      } else {
        String errorMessage = 'Login failed';
        try {
          final errorData = jsonDecode(response.body);
          if (errorData['message'] != null) {
            errorMessage = errorData['message'];
          }
        } catch (_) {}
        throw errorMessage;
      }
    } catch (e) {
      debugPrint('Error during login: $e');
      rethrow;
    }
  }

  Future<void> signUp(String name, String email, String password) async {
    try {
      final cleanEmail = email.trim().toLowerCase();
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': cleanEmail,
          'password': password,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        _token = data['token'];

        // Save token for persistence
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);

        _userProfile = UserProfile(
          id: data['_id'],
          name: data['name'],
          email: data['email'],
          password: password,
          avatar: data['avatar'] ?? '👤',
          role: UserRole.student,
          status: UserStatus.active,
          favoriteCourses: [],
          enrolledCourses: [],
        );

        notifyListeners();
        debugPrint('Sign up successful for: ${data['name']}');
      } else {
        String errorMessage = 'Failed to sign up';
        try {
          final errorData = jsonDecode(response.body);
          if (errorData['message'] != null) {
            errorMessage = errorData['message'];
          }
        } catch (_) {}
        throw errorMessage;
      }
    } catch (e) {
      debugPrint('Error during sign up: $e');
      rethrow;
    }
  }

  static List<Course> _getMockCourses() {
    return [
      Course(
        id: '1',
        title: 'Mastering Flutter Development (Premium)',
        category: 'Development',
        instructor: 'Sarah Johnson',
        instructorImage: '👩‍🏫',
        teacherId: '2',
        thumbnail: '💻',
        rating: 4.8,
        reviewCount: 1250,
        studentCount: 5000,
        price: 99.99,
        description:
            'Learn Flutter from scratch and build industry-ready applications.',
        duration: '24h 30m',
        hasCertificate: true,
        lessons: [
          Lesson(
              id: 'l1',
              title: 'Introduction to Flutter',
              duration: '10:00',
              number: 1,
              videoUrl:
                  'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4'),
          Lesson(
              id: 'l2',
              title: 'Setting up Environment',
              duration: '15:20',
              number: 2,
              videoUrl:
                  'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4'),
          Lesson(
              id: 'l3',
              title: 'Your First Widget',
              duration: '20:45',
              number: 3,
              videoUrl:
                  'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4'),
        ],
        reviews: [],
      ),
      Course(
        id: '2',
        title: 'Modern UI/UX Design with Figma (Premium)',
        category: 'Design',
        instructor: 'Sarah Johnson',
        instructorImage: '👩‍🏫',
        teacherId: '2',
        thumbnail: '🎨',
        rating: 4.9,
        reviewCount: 850,
        studentCount: 3200,
        price: 79.99,
        description:
            'Design beautiful and user-friendly interfaces using modern design tools.',
        duration: '18h 45m',
        hasCertificate: true,
        lessons: [
          Lesson(
              id: 'l4',
              title: 'Design Principles',
              duration: '12:00',
              number: 1,
              videoUrl:
                  'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4'),
          Lesson(
              id: 'l5',
              title: 'Figma Basics',
              duration: '25:30',
              number: 2,
              videoUrl:
                  'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4'),
        ],
        reviews: [],
      ),
      Course(
        id: '3',
        title: 'Fullstack Web Development',
        category: 'Development',
        instructor: 'Sarah Johnson',
        instructorImage: '👩‍🏫',
        teacherId: '2',
        thumbnail: '🌐',
        rating: 4.7,
        reviewCount: 920,
        studentCount: 4100,
        price: 89.99,
        description:
            'Master both frontend and backend development with Node.js and React.',
        duration: '45h 0m',
        hasCertificate: true,
        lessons: [
          Lesson(
              id: 'l6',
              title: 'HTML & CSS Intro',
              duration: '15:00',
              number: 1,
              videoUrl:
                  'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4'),
          Lesson(
              id: 'l7',
              title: 'JavaScript Essentials',
              duration: '30:00',
              number: 2,
              videoUrl:
                  'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4'),
        ],
        reviews: [],
      ),
    ];
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', _isDarkMode);
    notifyListeners();
  }
}
