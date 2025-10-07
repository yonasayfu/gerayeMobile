import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'core/constants/app_constants.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/notifications/notification_service.dart';
import 'core/sync/background_sync_service.dart';
import 'core/theme/app_theme.dart'; // Add this import
import 'presentation/providers/settings_provider.dart'; // Add this import

// Background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Handling a background message: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Firebase (non-fatal during development if not yet configured)
  try {
    await Firebase.initializeApp();
  } catch (e, st) {
    debugPrint('Firebase init failed (continuing without Firebase): $e\n$st');
  }

  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize Hive
  await Hive.initFlutter();

  // Initialize dependency injection
  await configureDependencies();

  // Initialize background sync (Workmanager)
  await getIt<BackgroundSyncService>().initialize();

  // Initialize notification service
  await getIt<NotificationService>().initialize();

  runApp(
    const ProviderScope(
      child: GerayeHealthcareApp(),
    ),
  );
}

class GerayeHealthcareApp extends ConsumerWidget {
  const GerayeHealthcareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    // Watch settings provider for theme changes
    final settings = ref.watch(settingsProvider);
    
    return MaterialApp.router(
      title: 'Geraye Healthcare',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: AppTheme.lightTheme, // Use our enhanced light theme
      darkTheme: AppTheme.darkTheme, // Use our enhanced dark theme
      themeMode: settings.settings.materialThemeMode, // Use theme mode from settings
    );
  }
}