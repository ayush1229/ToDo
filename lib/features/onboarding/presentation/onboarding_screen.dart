
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/router/app_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../tasks/presentation/controllers/task_controller.dart';
import '../../settings/presentation/controllers/settings_controller.dart'; // Import settings controller

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {
      'title': 'Welcome to TodoApp',
      'description': 'The ultimate productivity tool that gamifies your life.',
      'icon': '0xe88a', // Icons.grade
    },
    {
      'title': 'Level Up Your Life',
      'description': 'Complete tasks to earn XP, unlock achievements, and level up!',
      'icon': '0xea36', // Icons.military_tech
    },
    {
      'title': 'Stay Focused',
      'description': 'Use the Focus Timer (Pomodoro) to boost your efficiency.',
      'icon': '0xe52f', // Icons.self_improvement
    },
  ];

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    // Add a welcome task
    ref.read(taskListProvider.notifier).addTask(
      'Complete your first task!', 
      tags: [], 
    );
    
    // Mark as seen
    await ref.read(settingsProvider.notifier).completeOnboarding();

    // Navigate to home
    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRouter.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getIconFromHex(page['icon']!),
                          size: 100,
                          color: Theme.of(context).colorScheme.primary,
                        ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                        const SizedBox(height: 32),
                        Text(
                          page['title']!,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
                        const SizedBox(height: 16),
                        Text(
                          page['description']!,
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ).animate().fadeIn(delay: 400.ms),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Page Indicators
                  Row(
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: _currentPage == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  // Next/Done Button
                  FloatingActionButton(
                    onPressed: _onNext,
                    elevation: 0,
                     backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    child: Icon(
                      _currentPage == _pages.length - 1
                          ? Icons.check
                          : Icons.arrow_forward,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper function to get const IconData from hex string
IconData _getIconFromHex(String hexString) {
  final codePoint = int.parse(hexString);
  switch (codePoint) {
    case 0xe88a: return Icons.grade;
    case 0xea36: return Icons.military_tech;
    case 0xe52f: return Icons.self_improvement;
    default: return Icons.info; // Fallback
  }
}
