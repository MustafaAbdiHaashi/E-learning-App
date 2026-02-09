import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../theme/app_theme.dart';
import '../auth/signin_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: 'Learn Anytime, Anywhere',
      description:
          'Access thousands of courses from top instructors around the world. Learn at your own pace, on your schedule.',
      emoji: '📚',
      color: AppTheme.primaryColor,
    ),
    OnboardingPage(
      title: 'Expert Instructors',
      description:
          'Learn from industry experts and professionals who are passionate about teaching and sharing their knowledge.',
      emoji: '👨‍🏫',
      color: AppTheme.secondaryColor,
    ),
    OnboardingPage(
      title: 'Get Certified',
      description:
          'Earn certificates upon course completion to showcase your skills and advance your career.',
      emoji: '🎓',
      color: AppTheme.accentColor,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  void _skipToEnd() {
    _pageController.animateToPage(
      _pages.length - 1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToSignIn();
    }
  }

  void _navigateToSignIn() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const SignInScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Skip Button
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              child: Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: _currentPage < _pages.length - 1
                      ? _skipToEnd
                      : _navigateToSignIn,
                  child: Text(
                    _currentPage < _pages.length - 1 ? 'Skip' : 'Done',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            // PageView
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _buildPage(_pages[index]);
                },
              ),
            ),

            // Page Indicator
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingL),
              child: SmoothPageIndicator(
                controller: _pageController,
                count: _pages.length,
                effect: ExpandingDotsEffect(
                  activeDotColor: AppTheme.primaryColor,
                  dotColor: AppTheme.textLight.withOpacity(0.3),
                  dotHeight: 8,
                  dotWidth: 8,
                  expansionFactor: 4,
                  spacing: 8,
                ),
              ),
            ),

            // Next Button
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _pages[_currentPage].color,
                  ),
                  child: Text(
                    _currentPage < _pages.length - 1
                        ? 'Next'
                        : 'Get Started',
                    style: AppTheme.buttonText,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingPage page) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final emojiSize = height > 600 ? 200.0 : 150.0;
        final fontSize = height > 600 ? 100.0 : 80.0;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXL),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: AppTheme.spacingL),
                // Emoji Illustration
                Container(
                  width: emojiSize,
                  height: emojiSize,
                  decoration: BoxDecoration(
                    color: page.color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      page.emoji,
                      style: TextStyle(fontSize: fontSize),
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingXL),

                // Title
                Text(
                  page.title,
                  style: AppTheme.heading1.copyWith(
                    color: page.color,
                    fontSize: height > 600 ? 32 : 24,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTheme.spacingM),

                // Description
                Text(
                  page.description,
                  style: AppTheme.bodyLarge.copyWith(
                    color: AppTheme.textSecondary,
                    height: 1.6,
                    fontSize: height > 600 ? 16 : 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTheme.spacingXL),
              ],
            ),
          ),
        );
      },
    );
  }
}

class OnboardingPage {
  final String title;
  final String description;
  final String emoji;
  final Color color;

  OnboardingPage({
    required this.title,
    required this.description,
    required this.emoji,
    required this.color,
  });
}
