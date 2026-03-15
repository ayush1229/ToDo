
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

import 'core/services/local_storage_service.dart';

import 'features/settings/presentation/controllers/settings_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final container = ProviderContainer();
  // Initialize Database
  await container.read(localStorageServiceProvider.future);
  
  runApp(UncontrolledProviderScope(
    container: container,
    child: const MyApp(),
  ));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);

    // Default to system if loading or error
    final themeMode = settingsAsync.when(
      data: (settings) => settings.isDarkMode ? ThemeMode.dark : ThemeMode.light, 
      loading: () => ThemeMode.system,
      error: (_, __) => ThemeMode.system,
    );
    
    return MaterialApp(
      title: 'Todo Suite',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: AppRouter.routes,
    );
  }
}
