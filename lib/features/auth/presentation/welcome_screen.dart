








import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';

/// WelcomeScreen — Onboarding carousel with 3 value props and Lottie animations
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingPage> _pages = [
    _OnboardingPage(
      animationPath: 'assets/animations/ai_tutor.json',
      title: 'AI Tutor in Your Language',
      description: 'Get explanations in English or Pidgin. Your AI study coach understands you.',
      primaryColor: AppColors.primary,
    ),
    _OnboardingPage(
      animationPath: 'assets/animations/offline.json',
      title: 'Works Without Data',
      description: 'Download subjects and practice offline. No data, no problem.',
      primaryColor: AppColors.primary,
    ),
    _OnboardingPage(
      animationPath: 'assets/animations/leaderboard.json',
      title: 'Beat the Leaderboard',
      description: 'Compete with students nationwide. Earn XP, badges, and bragging rights.',
      primaryColor: AppColors.secondary,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () => context.go('/auth/signup'),
                child: const Text('Skip'),
              ),
            ),
            
            // Page view
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: _pages.length,
                itemBuilder: (context, index) => _buildPage(_pages[index]),
              ),
            ),
            
            // Page indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? AppColors.primary
                        : AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Get Started button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: AppButton(
                text: 'Get Started',
                onPressed: () => context.go('/auth/signup'),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Login link
            TextButton(
              onPressed: () => context.go('/auth/login'),
              child: const Text('I already have an account'),
            ),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(_OnboardingPage page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          
          // Lottie Animation
          SizedBox(
            height: 280,
            child: Lottie.asset(
              page.animationPath,
              fit: BoxFit.contain,
              repeat: true,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to colored container
                return Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: page.primaryColor.withOpacity(0.15),
                    border: Border.all(
                      color: page.primaryColor.withOpacity(0.3),
                      width: 3,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.school_outlined,
                      size: 120,
                      color: page.primaryColor,
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 48),
          
          // Title
          Text(
            page.title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 16),
          
          // Description
          Text(
            page.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
            textAlign: TextAlign.center,
          ),
          
          const Spacer(flex: 2),
        ],
      ),
    );
  }
}

class _OnboardingPage {
  final String animationPath;
  final String title;
  final String description;
  final Color primaryColor;

  _OnboardingPage({
    required this.animationPath,
    required this.title,
    required this.description,
    required this.primaryColor,
  });
}
