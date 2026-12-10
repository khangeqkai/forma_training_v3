import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forma_training/core/services/network_service.dart';
import 'package:forma_training/core/providers/app_lifecycle_provider.dart';
import 'package:forma_training/features/auth/presentation/pages/auth_page.dart';
import 'package:forma_training/features/auth/presentation/providers/auth_providers.dart';
import 'package:forma_training/features/auth/presentation/controllers/auth_controller.dart';
import 'package:forma_training/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:forma_training/features/auth/domain/entities/auth_state.dart';
import 'package:forma_training/features/profile/presentation/widgets/onboarding_wrapper.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/features/train/domain/services/training_sound_service.dart';
import 'package:forma_training/core/widgets/keyboard_visibility_scope.dart';
import 'package:forma_training/core/widgets/web_phone_frame.dart';
import 'package:forma_training/core/platform/browser_page.dart';
import 'package:forma_training/core/constants/app_strings.dart';
import 'package:forma_training/core/providers/upload_discards_provider.dart';
import 'package:forma_training/core/services/snackbar_service.dart';

import './powersync.dart';

Future<void> main() async {
  await _runApp();
}

Future<void> _runApp() async {
  // A browser's console is open to anyone at the keyboard, and debugPrint
  // still prints in release builds; keep session and profile ids out of it.
  if (kIsWeb && kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  Logger.root.level = Level.INFO;
  Logger.root.onRecord.listen((record) {
    if (kDebugMode) {
      debugPrint(
          '[${record.loggerName}] ${record.level.name}: ${record.time}: ${record.message}');

      if (record.error != null) {
        debugPrint(record.error.toString());
      }
      if (record.stackTrace != null) {
        debugPrint(record.stackTrace.toString());
      }
    }
  });

  WidgetsFlutterBinding
      .ensureInitialized(); //required to get sqlite filepath from path_provider before UI has initialized

  // Set immersive sticky mode for the entire app (full-screen with swipe to reveal)
  // Hides system bars, swipe from edges reveals them temporarily
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  
  // Configure status bar appearance for edge-to-edge
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  await openDatabase();

  if (kIsWeb) {
    _requestPersistentBrowserStorage();
  }

  // Initialize network monitoring
  await NetworkService().initialize();

  // Browsers only allow audio that starts from a user's tap (no-op on native)
  TrainingSoundService().unlockOnFirstUserGesture();
  runApp(
    const ProviderScope(child: MyApp()),
  );
}

/// Web only: ask the browser not to evict the local database, which can hold
/// sessions recorded offline and not yet synced. Not awaited: some browsers
/// answer through a permission prompt, and startup must not wait on it.
void _requestPersistentBrowserStorage() {
  final log = Logger('browser-storage');
  BrowserPage.requestPersistentStorage().then(
    (granted) {
      if (!granted) {
        log.warning('Browser declined persistent storage; '
            'unsynced local data can be evicted under storage pressure');
      }
    },
    onError: (Object error) {
      log.warning('Could not request persistent storage', error);
    },
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  static final ThemeData _theme = AppTheme.build();

  /// Lets the app pop pushed pages when the session ends and show messages
  /// that don't belong to any page.
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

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
    try {
      final getCurrentUserUsecase =
          GetCurrentUserUsecase(ref.read(authRepositoryProvider));
      final result = await getCurrentUserUsecase();

      result.fold(
        (failure) {
          // No existing session found - only clear state if user is not in active auth flow
          final currentState = ref.read(authControllerProvider);
          if (currentState.currentStep != AuthStep.otpVerification) {
            ref.read(authControllerProvider.notifier).clearAuthenticationState();
          }
        },
        (user) {
          if (user != null) {
            // Valid session found - restore user
            ref
                .read(authControllerProvider.notifier)
                .restoreAuthenticatedUserEntity(user);
          } else {
            // No user but no error - only clear state if user is not in active auth flow
            final currentState = ref.read(authControllerProvider);
            if (currentState.currentStep != AuthStep.otpVerification) {
              ref.read(authControllerProvider.notifier).clearAuthenticationState();
            }
          }
        },
      );
    } catch (e) {
      // Handle any unexpected errors - only clear state if user is not in active auth flow
      final currentState = ref.read(authControllerProvider);
      if (currentState.currentStep != AuthStep.otpVerification) {
        ref.read(authControllerProvider.notifier).clearAuthenticationState();
      }
    }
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

    // Get the app lifecycle manager instance
    final lifecycleManager = ref.read(appLifecycleManagerProvider);

    // Handle training mode lifecycle changes
    switch (state) {
      case AppLifecycleState.resumed:
        // Handle training mode resume
        lifecycleManager.onAppResumed();
        
        // Re-check authentication session when app resumes
        _checkExistingSession();
        break;

      case AppLifecycleState.paused:
        // Only stop training when app actually goes to background (not notifications)
        lifecycleManager.onAppPaused();
        break;

      case AppLifecycleState.inactive:
        // App is temporarily inactive (notifications, Control Center, calls, etc.)
        // Do NOT stop training - this is expected during normal usage
        // Training should continue through temporary interruptions
        break;

      case AppLifecycleState.detached:
        // App is being terminated - stop training
        lifecycleManager.onAppPaused();
        break;

      case AppLifecycleState.hidden:
        // App is hidden (iOS/Android specific) - stop training
        lifecycleManager.onAppPaused();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = ref.watch(isAuthenticatedProvider);

    // Only the root route follows isAuthenticated; pages pushed on top of it
    // (training, save, device list, analytics detail) would stay on screen
    // after the session ended.
    ref.listen<bool>(isAuthenticatedProvider, (wasAuthenticated, nowAuthenticated) {
      if (wasAuthenticated == true && !nowAuthenticated) {
        _navigatorKey.currentState?.popUntil((route) => route.isFirst);
      }
    });

    // Changes the server refused for good were dropped from the upload
    // queue; say so instead of leaving it in a debug log.
    ref.listen<AsyncValue<UploadDiscard>>(uploadDiscardsProvider, (_, next) {
      final context = _navigatorKey.currentContext;
      if (next.hasValue && context != null) {
        SnackBarService.showError(context, AppStrings.uploadDiscarded);
      }
    });

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Forma Training',
      debugShowCheckedModeBanner: false,
      theme: _theme,
      themeMode: ThemeMode.dark,
      builder: (context, child) => WebPhoneFrame(
        child: ResponsiveTextTheme(
          child: KeyboardVisibilityScope(child: child!),
        ),
      ),
      home: isAuthenticated ? const OnboardingWrapper() : const AuthPage(),
    );
  }
}
