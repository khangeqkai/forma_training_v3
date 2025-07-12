import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:forma_training/app_config.dart';
import 'package:forma_training/attachments/queue.dart';
import 'package:forma_training/core/services/logger_service.dart';
import 'package:forma_training/core/services/network_service.dart';
import 'package:forma_training/features/auth/presentation/pages/auth_page.dart';
import 'package:forma_training/features/auth/presentation/providers/auth_providers.dart';
import 'package:forma_training/features/auth/presentation/controllers/auth_controller.dart';
import 'package:forma_training/features/auth/domain/entities/auth_state.dart';
import 'package:forma_training/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:forma_training/features/profile/presentation/widgets/onboarding_wrapper.dart';
import 'package:forma_training/core/theme/theme_provider.dart';

import './powersync.dart';

Future<void> main() async {
  await SentryFlutter.init(
    (options) {
      options.dsn = 'https://a47ac8a485fed6a69fe357ead49409c8@o4509523730104320.ingest.us.sentry.io/4509523731808256'; // Replace with your actual Sentry DSN from project settings
      
      // Performance monitoring
      options.tracesSampleRate = 1.0;
      
      // Profiling 
      options.profilesSampleRate = 1.0;
      
      // Diagnostic logging
      options.diagnosticLevel = SentryLevel.info;
      
      // User context
      options.sendDefaultPii = true;
      
      // Debug mode
      options.debug = kDebugMode;
    },
    appRunner: () => _runApp(),
  );
}

Future<void> _runApp() async {
  Logger.root.level = Level.INFO;
  Logger.root.onRecord.listen((record) {
    if (kDebugMode) {
      print(
          '[${record.loggerName}] ${record.level.name}: ${record.time}: ${record.message}');

      if (record.error != null) {
        print(record.error);
      }
      if (record.stackTrace != null) {
        print(record.stackTrace);
      }
    }
  });

  LoggerService.info('main: Application starting up');
  
  WidgetsFlutterBinding
      .ensureInitialized(); //required to get sqlite filepath from path_provider before UI has initialized
  
  LoggerService.info('main: Opening database');
  await openDatabase();

  if (AppConfig.supabaseStorageBucket.isNotEmpty) {
    LoggerService.info('main: Initializing attachment queue');
    initializeAttachmentQueue(db);
  }

  // Initialize network monitoring
  LoggerService.info('main: Initializing network monitoring');
  await NetworkService().initialize();

  LoggerService.info('main: Starting app with ProviderScope');
  runApp(
    SentryWidget(
      child: const ProviderScope(child: MyApp()),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    // Check for existing session on app start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkExistingSession();
    });
  }
  
  Future<void> _checkExistingSession() async {
    LoggerService.info('MyApp: Checking for existing session on startup');
    
    final getCurrentUserUsecase = GetCurrentUserUsecase(ref.read(authRepositoryProvider));
    final result = await getCurrentUserUsecase();
    
    result.fold(
      (failure) {
        LoggerService.info('MyApp: No existing session found');
      },
      (user) {
        if (user != null) {
          LoggerService.info('MyApp: Found existing session, restoring user');
          ref.read(authControllerProvider.notifier).restoreAuthenticatedUserEntity(user);
        }
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    NetworkService().dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    if (state == AppLifecycleState.resumed) {
      LoggerService.info('MyApp: App resumed - checking auth state consistency');
      
      // Reset to email input if we're in OTP verification step on resume
      // This prevents the "different signin page" issue
      final authState = ref.read(authControllerProvider);
      if (!authState.isAuthenticated && authState.currentStep == AuthStep.otpVerification) {
        LoggerService.info('MyApp: Resetting OTP step to email input on app resume');
        ref.read(authControllerProvider.notifier).resetToEmailInput();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = ref.watch(isAuthenticatedProvider);
    final themeMode = ref.watch(themeControllerProvider);
    final currentLightTheme = ref.watch(currentLightThemeProvider);
    final currentDarkTheme = ref.watch(currentDarkThemeProvider);
    
    LoggerService.info('MyApp: Building app, authenticated: $isAuthenticated');
    
    return MaterialApp(
      title: 'Forma Training',
      debugShowCheckedModeBanner: false,
      theme: currentLightTheme,
      darkTheme: currentDarkTheme,
      themeMode: themeMode,
      home: isAuthenticated ? const OnboardingWrapper() : const AuthPage(),
    );
  }
}

