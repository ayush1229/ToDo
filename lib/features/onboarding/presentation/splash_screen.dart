
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../settings/presentation/controllers/settings_controller.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/repository_providers.dart'; // Import repository providers

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> { // Changed to ConsumerState
  @override
  void initState() {
    super.initState();
    _checkOnboarding(); // Call the async method
  }

  Future<void> _checkOnboarding() async {
    // Wait for providers to initialize if necessary, or just delay for splash effect
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // We need to read settings. 
    // Since this is a ConsumerStatefulWidget, we can read the provider.
    // However, we need to ensure it's loaded.
    final settingsController = ref.read(settingsProvider.notifier);
    
    // Force load if not loaded? The controller loads in constructor.
    // Let's await the future if we can, but we can't await async value easily without a future provider.
    // Actually, we can just check the repository directly or wait for the stream.
    
    // Better: use ref.read(settingsRepositoryProvider).getSettings() directly here for a quick check?
    // Or just look at the current state of settingsProvider.
    
    // Let's keep it simple:
    try {
      final settings = await ref.read(settingsRepositoryProvider).getSettings();
      if (settings.hasSeenOnboarding) {
        Navigator.pushReplacementNamed(context, AppRouter.home);
      } else {
        Navigator.pushReplacementNamed(context, AppRouter.onboarding);
      }
    } catch (e) {
      // Default to onboarding if error
       Navigator.pushReplacementNamed(context, AppRouter.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(), // Or your logo
      ),
    );
  }
}
