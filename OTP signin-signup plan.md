# OTP Sign-in/Sign-up Implementation Plan

## Overview
Transform current email/password authentication to email OTP authentication using Supabase, following clean architecture principles with Riverpod state management.

## Logging Strategy
- **Package**: `logger` (most popular Flutter logging package)
- **UI Messages**: Friendly, user-friendly error messages
- **Logs**: Detailed technical information for debugging
- **Log Level**: Every logical point (button presses, state changes, API calls)

## Prerequisites
### Supabase Configuration (Manual Setup Required)
1. Dashboard → Authentication → Settings
   - Enable "Email OTP"
   - Set OTP expiration: 10 minutes
   - JWT expiry: 3600 seconds (1 hour)
   - Refresh token expiry: 2592000 seconds (30 days)
2. Authentication → Rate Limits
   - Configure rate limiting for OTP requests

---

## Implementation Steps

### Phase 1: Foundation Setup

#### Step 1.1: Add Dependencies
**File**: `pubspec.yaml`
**Task**: Add required packages
- Add `logger: ^2.0.2+1`
- Add `freezed_annotation: ^2.4.1` (for immutable state classes)
- Add `json_annotation: ^4.8.1` (for JSON serialization)
- Add dev dependencies:
  - `build_runner: ^2.4.7`
  - `freezed: ^2.4.6`
  - `json_serializable: ^6.7.1`

#### Step 1.2: Create Logging Service
**File**: `lib/core/services/logger_service.dart`
**Task**: Create centralized logging service
```dart
class LoggerService {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      printTime: true,
    ),
  );
  
  static void debug(String message) => _logger.d(message);
  static void info(String message) => _logger.i(message);
  static void warning(String message) => _logger.w(message);
  static void error(String message, [dynamic error, StackTrace? stackTrace]) => 
    _logger.e(message, error: error, stackTrace: stackTrace);
}
```

#### Step 1.3: Create Core Error Classes
**File**: `lib/core/errors/failures.dart`
**Task**: Define failure classes for error handling
```dart
abstract class Failure {
  const Failure(this.message, this.code);
  final String message;
  final String code;
}

class AuthFailure extends Failure {
  const AuthFailure(super.message, super.code);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message, super.code);
}
```

#### Step 1.4: Create Core Either Type
**File**: `lib/core/utils/either.dart`
**Task**: Create Either type for error handling
```dart
abstract class Either<L, R> {
  const Either();
  
  bool get isLeft;
  bool get isRight;
  
  L get left;
  R get right;
  
  T fold<T>(T Function(L) ifLeft, T Function(R) ifRight);
}
```

### Phase 2: Domain Layer

#### Step 2.1: Create User Entity
**File**: `lib/features/auth/domain/entities/user_entity.dart`
**Task**: Define user entity with freezed
```dart
@freezed
class UserEntity with _$UserEntity {
  const factory UserEntity({
    required String id,
    required String email,
    String? phone,
    DateTime? emailConfirmedAt,
    DateTime? lastSignInAt,
  }) = _UserEntity;
}
```

#### Step 2.2: Create Auth State
**File**: `lib/features/auth/domain/entities/auth_state.dart`
**Task**: Define authentication state
```dart
@freezed
class AuthState with _$AuthState {
  const factory AuthState({
    @Default(false) bool isLoading,
    @Default(false) bool isAuthenticated,
    @Default(AuthStep.emailInput) AuthStep currentStep,
    UserEntity? user,
    String? email,
    String? error,
    @Default(60) int otpCountdown,
    @Default(false) bool canResendOtp,
  }) = _AuthState;
}

enum AuthStep {
  emailInput,
  otpVerification,
  authenticated,
}
```

#### Step 2.3: Create Auth Repository Interface
**File**: `lib/features/auth/domain/repositories/auth_repository.dart`
**Task**: Define repository contract
```dart
abstract class AuthRepository {
  Future<Either<Failure, void>> sendOtp(String email);
  Future<Either<Failure, UserEntity>> verifyOtp(String email, String otp);
  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, UserEntity?>> getCurrentUser();
  Stream<AuthState> get authStateStream;
}
```

#### Step 2.4: Create Use Cases
**File**: `lib/features/auth/domain/usecases/send_otp_usecase.dart`
**Task**: Send OTP use case
```dart
class SendOtpUsecase {
  const SendOtpUsecase(this._repository);
  final AuthRepository _repository;
  
  Future<Either<Failure, void>> call(String email) async {
    LoggerService.info('SendOtpUsecase: Attempting to send OTP to $email');
    return await _repository.sendOtp(email);
  }
}
```

**File**: `lib/features/auth/domain/usecases/verify_otp_usecase.dart`
**Task**: Verify OTP use case
```dart
class VerifyOtpUsecase {
  const VerifyOtpUsecase(this._repository);
  final AuthRepository _repository;
  
  Future<Either<Failure, UserEntity>> call(String email, String otp) async {
    LoggerService.info('VerifyOtpUsecase: Attempting to verify OTP for $email');
    return await _repository.verifyOtp(email, otp);
  }
}
```

**File**: `lib/features/auth/domain/usecases/sign_out_usecase.dart`
**Task**: Sign out use case
```dart
class SignOutUsecase {
  const SignOutUsecase(this._repository);
  final AuthRepository _repository;
  
  Future<Either<Failure, void>> call() async {
    LoggerService.info('SignOutUsecase: Attempting to sign out user');
    return await _repository.signOut();
  }
}
```

### Phase 3: Data Layer

#### Step 3.1: Create User Model
**File**: `lib/features/auth/data/models/user_model.dart`
**Task**: Create user model with JSON serialization
```dart
@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String email,
    String? phone,
    @JsonKey(name: 'email_confirmed_at') DateTime? emailConfirmedAt,
    @JsonKey(name: 'last_sign_in_at') DateTime? lastSignInAt,
  }) = _UserModel;
  
  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
}

extension UserModelX on UserModel {
  UserEntity toEntity() => UserEntity(
    id: id,
    email: email,
    phone: phone,
    emailConfirmedAt: emailConfirmedAt,
    lastSignInAt: lastSignInAt,
  );
}
```

#### Step 3.2: Create Supabase Data Source
**File**: `lib/features/auth/data/datasources/auth_remote_datasource.dart`
**Task**: Implement Supabase authentication calls
```dart
abstract class AuthRemoteDataSource {
  Future<void> sendOtp(String email);
  Future<UserModel> verifyOtp(String email, String otp);
  Future<void> signOut();
  Future<UserModel?> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._supabaseClient);
  final SupabaseClient _supabaseClient;
  
  @override
  Future<void> sendOtp(String email) async {
    LoggerService.debug('AuthRemoteDataSource: Sending OTP to $email');
    try {
      await _supabaseClient.auth.signInWithOtp(email: email);
      LoggerService.info('AuthRemoteDataSource: OTP sent successfully to $email');
    } catch (e, stackTrace) {
      LoggerService.error('AuthRemoteDataSource: Failed to send OTP', e, stackTrace);
      rethrow;
    }
  }
  
  // ... implement other methods
}
```

#### Step 3.3: Create Repository Implementation
**File**: `lib/features/auth/data/repositories/auth_repository_impl.dart`
**Task**: Implement auth repository
```dart
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource);
  final AuthRemoteDataSource _remoteDataSource;
  
  @override
  Future<Either<Failure, void>> sendOtp(String email) async {
    LoggerService.info('AuthRepository: Sending OTP to $email');
    try {
      await _remoteDataSource.sendOtp(email);
      LoggerService.info('AuthRepository: OTP sent successfully');
      return const Right(null);
    } on AuthException catch (e, stackTrace) {
      LoggerService.error('AuthRepository: Auth error occurred', e, stackTrace);
      return Left(AuthFailure(e.message, e.statusCode ?? 'unknown'));
    } catch (e, stackTrace) {
      LoggerService.error('AuthRepository: Unexpected error occurred', e, stackTrace);
      return Left(AuthFailure('An unexpected error occurred', 'unknown'));
    }
  }
  
  // ... implement other methods
}
```

### Phase 4: Presentation Layer - Providers

#### Step 4.1: Create Auth Controller
**File**: `lib/features/auth/presentation/controllers/auth_controller.dart`
**Task**: Create Riverpod controller for auth logic
```dart
@riverpod
class AuthController extends _$AuthController {
  late final SendOtpUsecase _sendOtpUsecase;
  late final VerifyOtpUsecase _verifyOtpUsecase;
  late final SignOutUsecase _signOutUsecase;
  Timer? _countdownTimer;
  
  @override
  AuthState build() {
    _initUseCases();
    return const AuthState();
  }
  
  void _initUseCases() {
    final repository = ref.read(authRepositoryProvider);
    _sendOtpUsecase = SendOtpUsecase(repository);
    _verifyOtpUsecase = VerifyOtpUsecase(repository);
    _signOutUsecase = SignOutUsecase(repository);
  }
  
  Future<void> sendOtp(String email) async {
    LoggerService.info('AuthController: User requested OTP for $email');
    state = state.copyWith(isLoading: true, error: null, email: email);
    
    final result = await _sendOtpUsecase(email);
    
    result.fold(
      (failure) {
        LoggerService.warning('AuthController: Failed to send OTP - ${failure.message}');
        state = state.copyWith(
          isLoading: false,
          error: _getErrorMessage(failure),
        );
      },
      (_) {
        LoggerService.info('AuthController: OTP sent successfully, starting countdown');
        state = state.copyWith(
          isLoading: false,
          currentStep: AuthStep.otpVerification,
        );
        _startOtpCountdown();
      },
    );
  }
  
  String _getErrorMessage(Failure failure) {
    // Return user-friendly messages for UI
    switch (failure.code) {
      case 'email_not_confirmed':
        return 'Please check your email and try again';
      case 'too_many_requests':
        return 'Too many requests. Please wait before trying again';
      default:
        return 'Something went wrong. Please try again';
    }
  }
  
  // ... implement other methods
}
```

#### Step 4.2: Create Auth Providers
**File**: `lib/features/auth/presentation/providers/auth_providers.dart`
**Task**: Create all auth-related providers
```dart
@riverpod
AuthRemoteDataSource authRemoteDataSource(AuthRemoteDataSourceRef ref) {
  return AuthRemoteDataSourceImpl(Supabase.instance.client);
}

@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) {
  return AuthRepositoryImpl(ref.read(authRemoteDataSourceProvider));
}

@riverpod
bool isAuthenticated(IsAuthenticatedRef ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.isAuthenticated;
}
```

### Phase 5: Presentation Layer - Widgets

#### Step 5.1: Create Email Input Widget
**File**: `lib/features/auth/presentation/widgets/email_input_widget.dart`
**Task**: Create email input form with validation
```dart
class EmailInputWidget extends ConsumerStatefulWidget {
  const EmailInputWidget({super.key});
  
  @override
  ConsumerState<EmailInputWidget> createState() => _EmailInputWidgetState();
}

class _EmailInputWidgetState extends ConsumerState<EmailInputWidget> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'Enter your email address',
            ),
            validator: _validateEmail,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: authState.isLoading ? null : _handleSendOtp,
            child: authState.isLoading
                ? const CircularProgressIndicator()
                : const Text('Send Code'),
          ),
        ],
      ),
    );
  }
  
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!value.contains('@')) {
      return 'Please enter a valid email';
    }
    return null;
  }
  
  void _handleSendOtp() {
    LoggerService.info('EmailInputWidget: Send OTP button pressed');
    if (_formKey.currentState!.validate()) {
      ref.read(authControllerProvider.notifier).sendOtp(_emailController.text);
    }
  }
}
```

#### Step 5.2: Create OTP Input Widget
**File**: `lib/features/auth/presentation/widgets/otp_input_widget.dart`
**Task**: Create 6-digit OTP input widget
```dart
class OtpInputWidget extends ConsumerStatefulWidget {
  const OtpInputWidget({super.key});
  
  @override
  ConsumerState<OtpInputWidget> createState() => _OtpInputWidgetState();
}

class _OtpInputWidgetState extends ConsumerState<OtpInputWidget> {
  final List<TextEditingController> _controllers = 
      List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = 
      List.generate(6, (index) => FocusNode());
  
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    
    return Column(
      children: [
        Text('Enter the code sent to ${authState.email}'),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(6, (index) => _buildOtpField(index)),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: authState.isLoading ? null : _handleVerifyOtp,
          child: authState.isLoading
              ? const CircularProgressIndicator()
              : const Text('Verify'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: authState.canResendOtp ? _handleResendOtp : null,
          child: Text(
            authState.canResendOtp
                ? 'Resend Code'
                : 'Resend in ${authState.otpCountdown}s',
          ),
        ),
      ],
    );
  }
  
  Widget _buildOtpField(int index) {
    return SizedBox(
      width: 50,
      child: TextFormField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        decoration: const InputDecoration(
          counterText: '',
          border: OutlineInputBorder(),
        ),
        onChanged: (value) => _handleOtpInput(index, value),
      ),
    );
  }
  
  void _handleOtpInput(int index, String value) {
    LoggerService.debug('OtpInputWidget: Digit entered at position $index');
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }
  
  void _handleVerifyOtp() {
    LoggerService.info('OtpInputWidget: Verify OTP button pressed');
    final otp = _controllers.map((c) => c.text).join();
    if (otp.length == 6) {
      ref.read(authControllerProvider.notifier).verifyOtp(otp);
    }
  }
  
  void _handleResendOtp() {
    LoggerService.info('OtpInputWidget: Resend OTP button pressed');
    final email = ref.read(authControllerProvider).email!;
    ref.read(authControllerProvider.notifier).sendOtp(email);
  }
}
```

#### Step 5.3: Create Auth Page
**File**: `lib/features/auth/presentation/pages/auth_page.dart`
**Task**: Create main authentication page with step management
```dart
class AuthPage extends ConsumerWidget {
  const AuthPage({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    
    ref.listen(authControllerProvider, (previous, next) {
      if (next.error != null) {
        LoggerService.warning('AuthPage: Showing error to user - ${next.error}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!)),
        );
      }
    });
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign In'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _buildCurrentStep(authState.currentStep),
      ),
    );
  }
  
  Widget _buildCurrentStep(AuthStep step) {
    LoggerService.debug('AuthPage: Showing step - $step');
    switch (step) {
      case AuthStep.emailInput:
        return const EmailInputWidget();
      case AuthStep.otpVerification:
        return const OtpInputWidget();
      case AuthStep.authenticated:
        return const Center(child: Text('Authentication successful!'));
    }
  }
}
```

### Phase 6: Integration

#### Step 6.1: Update Main App
**File**: `lib/main.dart`
**Task**: Integrate new auth system with existing app
```dart
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated = ref.watch(isAuthenticatedProvider);
    
    LoggerService.info('MyApp: Building app, authenticated: $isAuthenticated');
    
    return MaterialApp(
      title: 'Forma Training',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: isAuthenticated ? const ListsPage() : const AuthPage(),
    );
  }
}
```

#### Step 6.2: Update PowerSync Integration
**File**: `lib/powersync.dart`
**Task**: Ensure PowerSync works with new auth system
```dart
class SupabaseConnector extends PowerSyncBackendConnector {
  // Update methods to work with new auth state management
  // Keep existing functionality but integrate with Riverpod providers
  
  @override
  Future<PowerSyncCredentials?> fetchCredentials() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      LoggerService.warning('SupabaseConnector: No authenticated user found');
      return null;
    }
    
    LoggerService.info('SupabaseConnector: Fetching credentials for user ${user.id}');
    // ... existing implementation
  }
}
```

### Phase 7: Testing & Cleanup

#### Step 7.1: Remove Old Auth Files
**Task**: Delete unused authentication files
- Delete `lib/widgets/login_page.dart`
- Delete `lib/widgets/signup_page.dart`
- Update any remaining imports

#### Step 7.2: Run Code Generation
**Task**: Generate freezed and JSON serialization code
```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

#### Step 7.3: Test Complete Flow
**Task**: Manual testing checklist
- [ ] Email input validation
- [ ] OTP sending functionality
- [ ] OTP input and validation
- [ ] Session persistence (30 days)
- [ ] Error handling for all scenarios
- [ ] Logging verification
- [ ] UI/UX flow smoothness

## Error Scenarios to Handle
1. **Invalid email format**
2. **Network connectivity issues**
3. **Rate limiting from Supabase**
4. **Expired OTP codes**
5. **Invalid OTP codes**
6. **Session expiration**
7. **PowerSync integration issues**

## Success Criteria
- [ ] Clean architecture implemented
- [ ] Riverpod state management used throughout
- [ ] Comprehensive logging at every logical point
- [ ] User-friendly error messages in UI
- [ ] Technical error details in logs
- [ ] 30-day session persistence
- [ ] Smooth UX with proper loading states
- [ ] All old auth code removed
- [ ] PowerSync integration maintained

## Estimated Timeline
- **Phase 1-2**: 2 days (Foundation & Domain)
- **Phase 3**: 1 day (Data Layer)
- **Phase 4**: 1 day (Providers & Controllers)
- **Phase 5**: 2 days (UI Widgets)
- **Phase 6-7**: 1 day (Integration & Testing)

**Total: 7 days**

## Notes
- Each step should be implemented and tested individually
- Commit after each major step completion
- Log every user interaction and state change
- Follow Material Design 3 guidelines for UI
- Ensure accessibility support in all widgets