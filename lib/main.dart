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
import 'package:forma_training/features/profile/presentation/widgets/onboarding_wrapper.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/features/train/domain/services/training_sound_service.dart';
import 'package:forma_training/core/widgets/keyboard_visibility_scope.dart';
import 'package:forma_training/core/widgets/web_phone_frame.dart';
import 'package:forma_training/core/platform/browser_page.dart';
import 'package:forma_training/core/constants/app_strings.dart';
import 'package:forma_training/core/providers/upload_discards_provider.dart';
import 'package:forma_training/core/services/snackbar_service.dart';

import 'package:forma_training/models/schema.dart';
import './powersync.dart';
import './startup_error_app.dart';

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

  await _launch();
}

bool _launching = false;

/// Starts storage and services, then the app. A failure shows the startup
/// error screen, whose Retry runs this again.
Future<void> _launch() async {
  // A second Retry tap while one start is running would open the database twice
  if (_launching) return;
  _launching = true;
  try {
    await _startServices();
  } catch (error, stackTrace) {
    Logger('startup').severe('Startup failed', error, stackTrace);
    runApp(StartupErrorApp(error: error, onRetry: _launch));
    return;
  } finally {
    _launching = false;
  }
  runApp(
    const ProviderScope(child: MyApp()),
  );
}

Future<void> _startServices() async {
  await openDatabase();

  if (kIsWeb) {
    _requestPersistentBrowserStorage();
  }

  // Initialize network monitoring
  await NetworkService().initialize();

  // Browsers only allow audio that starts from a user's tap (no-op on native)
  TrainingSoundService().unlockOnFirstUserGesture();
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

  /// Restores the user from the stored session. A missing session only ends
  /// a sign-in the controller believed it had: an unfinished sign-in (email
  /// typed, code requested or in flight) is the user's work and is left alone.
  Future<void> _checkExistingSession() async {
    final auth = ref.read(authControllerProvider.notifier);
    try {
      final getCurrentUserUsecase =
          GetCurrentUserUsecase(ref.read(authRepositoryProvider));
      final result = await getCurrentUserUsecase();

      result.fold(
        (failure) => _endSessionIfSignedIn(auth),
        (user) {
          if (user != null) {
            auth.restoreAuthenticatedUserEntity(user);
          } else {
            _endSessionIfSignedIn(auth);
          }
        },
      );
    } catch (e, stackTrace) {
      // Not knowing whether the session exists is not proof it ended.
      Logger('session').warning('Session check failed', e, stackTrace);
    }
  }

  void _endSessionIfSignedIn(AuthController auth) {
    if (ref.read(authControllerProvider).isAuthenticated) {
      auth.clearAuthenticationState();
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
        // In the background: let the screen lock. Training pages pause their
        // own session (see isAppBackgrounded).
        lifecycleManager.onAppPaused();
        break;

      case AppLifecycleState.inactive:
        // The screen lock is left alone here. Natively inactive comes before
        // every backgrounding (and with the notification shade or a call),
        // and the training pages pause on it themselves (isAppBackgrounded).
        // In a browser it only means the window lost focus: nothing pauses.
        break;

      case AppLifecycleState.detached:
        // The app is closing: let the screen lock.
        lifecycleManager.onAppPaused();
        break;

      case AppLifecycleState.hidden:
        // Hidden (a browser tab in the background, or natively on the way
        // to paused): let the screen lock. Training pages pause their own
        // session.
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
        SnackBarService.showError(
            context, AppStrings.uploadDiscarded(_discardedDataName(next.value!.table)));
      }
    });

    // Syncing could not start after sign-in: say so, and offer another try.
    ref.listen<AsyncValue<Object>>(syncStartFailuresProvider, (_, next) {
      final context = _navigatorKey.currentContext;
      if (next.hasValue && context != null) {
        SnackBarService.showError(
          context,
          AppStrings.syncStartFailed,
          action: const SnackBarAction(
            label: AppStrings.retry,
            onPressed: retrySyncStart,
          ),
        );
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

/// What the user calls the data in [table], for the upload-refused message.
/// Every synced table is named; an unknown one is shown as it is.
String _discardedDataName(String table) => switch (table) {
      userProfilesTable => AppStrings.uploadDataProfile,
      climbingMetricsTable => AppStrings.uploadDataClimbingDetails,
      trainingDevicesTable => AppStrings.uploadDataDevices,
      trainingProfilesTable => AppStrings.uploadDataWorkouts,
      maxPullSessionsTable => AppStrings.uploadDataMaxPullTests,
      trainingSessionTable ||
      trainingBreakdownTable =>
        AppStrings.uploadDataWorkoutSessions,
      _ => table,
    };
