# E-Learning Mobile App

A complete Flutter mobile application for online learning with a beautiful, modern UI.

## Features

### 🎯 Core Features
- **Onboarding Flow** - Smooth introduction with page indicators
- **Authentication** - Sign up, sign in, and forgot password flows
- **Home Dashboard** - Personalized greeting, course categories, and recommendations
- **Course Discovery** - Browse popular and related courses
- **Course Details** - Comprehensive course information with tabs (About, Lessons, Reviews)
- **My Courses** - Track enrolled, ongoing, and completed courses with progress
- **Payment Flow** - Multiple payment provider options (UI only)
- **User Profile** - View and edit profile, manage favorites

### 🎨 UI/UX Highlights
- Material 3 Design System
- Custom color palette with gradients
- Smooth animations and transitions
- Responsive layouts
- Card-based modern design
- Bottom navigation
- Tab-based navigation for course details and my courses

### 📱 Screens Implemented

#### Onboarding
- 3 onboarding pages with smooth indicators
- Skip and Next navigation

#### Authentication
- Sign Up (with social login UI)
- Sign In (with social login UI)
- Forgot Password
- OTP Verification

#### Main App
- Home Dashboard with:
  - Personalized greeting
  - Search bar
  - Special discount banner
  - Category horizontal scroll
  - Popular courses carousel
  - Related courses list

- Course Detail with tabs:
  - About (description, learning points)
  - Lessons (numbered list with duration)
  - Reviews (rating breakdown, user reviews)

- My Courses with tabs:
  - All courses
  - Ongoing courses
  - Completed courses
  - Progress indicators

- Profile:
  - User stats (enrolled, completed, favorites)
  - Edit profile
  - Settings menu
  - Logout and delete account

#### Payment Flow (UI Only)
- Payment provider selection
- Payment confirmation
- Success screen

## Tech Stack

- **Framework**: Flutter (latest stable)
- **Language**: Dart
- **State Management**: Provider
- **Design**: Material 3
- **Dependencies**:
  - provider: ^6.1.1
  - smooth_page_indicator: ^1.1.0
  - flutter_rating_bar: ^4.0.1

## Project Structure

```
lib/
├── models/
│   └── course.dart              # Data models
├── screens/
│   ├── auth/
│   │   ├── signin_screen.dart
│   │   ├── signup_screen.dart
│   │   ├── forgot_password_screen.dart
│   │   └── otp_verification_screen.dart
│   ├── onboarding/
│   │   └── onboarding_screen.dart
│   ├── home/
│   │   ├── home_screen.dart
│   │   └── main_navigation.dart
│   ├── course/
│   │   ├── course_detail_screen.dart
│   │   ├── lessons_tab.dart
│   │   └── reviews_tab.dart
│   ├── courses/
│   │   └── my_courses_screen.dart
│   ├── profile/
│   │   ├── profile_screen.dart
│   │   └── edit_profile_screen.dart
│   └── payment/
│       ├── payment_screen.dart
│       ├── payment_confirm_screen.dart
│       └── payment_success_screen.dart
├── widgets/
│   └── course_card.dart         # Reusable course card
├── theme/
│   └── app_theme.dart           # Theme configuration
├── utils/
│   └── app_state.dart           # State management
└── main.dart                    # App entry point
```

## Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio / VS Code
- Android Emulator / iOS Simulator / Physical Device

### Installation

1. **Clone or navigate to the project directory**
   ```bash
   cd c:\Users\HP\Pictures\flutter
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   # For Windows
   flutter run -d windows

   # For Android
   flutter run -d android

   # For Web
   flutter run -d chrome
   ```

## Mock Data

The app uses mock data for demonstration purposes:
- 5 sample courses with different categories
- Mock user profile
- Sample reviews and ratings
- Course lessons and curriculum

All data is defined in `lib/utils/app_state.dart` and can be easily modified.

## Customization

### Colors
Edit `lib/theme/app_theme.dart` to customize:
- Primary and secondary colors
- Background colors
- Text colors
- Gradients

### Fonts
The app is configured to use Poppins font family. To use it:
1. Download Poppins from Google Fonts
2. Place font files in `assets/fonts/`
3. Font is already configured in `pubspec.yaml`

Alternatively, remove the font configuration to use system default.

### Mock Data
Edit `lib/utils/app_state.dart` to:
- Add more courses
- Modify categories
- Update user information
- Add more reviews

## Features Not Implemented (Backend Required)

This is a **FRONTEND ONLY** application. The following features require backend integration:
- Actual user authentication
- Real payment processing
- Course video playback
- User data persistence
- Course enrollment tracking
- Certificate generation

## Design Principles

✅ Material 3 Design System
✅ Component-based architecture
✅ Reusable widgets
✅ Clean folder structure
✅ Responsive layouts
✅ Smooth animations
✅ Modern UI aesthetics
✅ Consistent spacing and typography

## Screenshots

Run the app to see:
- Beautiful onboarding screens
- Modern authentication UI
- Rich home dashboard
- Detailed course pages
- Progress tracking
- Professional profile management

## Notes

- All images use emoji placeholders (can be replaced with actual images)
- Payment flow is UI only (no actual payment processing)
- User data is stored in memory (resets on app restart)
- No backend integration required

## License

This is a demo project for educational purposes.

## Support

For issues or questions, please refer to Flutter documentation:
- [Flutter Documentation](https://docs.flutter.dev/)
- [Material 3 Design](https://m3.material.io/)
