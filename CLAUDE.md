- Must follow clean architecture principle for flutter app
- For everything color related we MUST use flexible color scheme (theme_provider.dart)
- App uses persistent bottom navigation with Home/History/Train/Schedule/Social tabs (Home contains todo functionality)
- User onboarding system collects profile data (name, DOB, gender, weight, height) on first sign-in
- All measurements stored in metric units in database, UI shows user's preferred unit system
- OnboardingWrapper checks onboard_complete flag and routes appropriately
- Systematically program in Flutter with clean architecture violations, ensuring proper        
  3-layer architecture with separation of concerns using Riverpod for state management.
# Developer Guidelines - Forma Training App

## The Big Rules That Will Save You Hours of Debugging

### 1. NEVER Put API Calls in build() Methods
❌ **Wrong:** Making API calls directly in build() method makes them run 30+ times per second causing crashes and extreme slowness.

✅ **Right:** Put all API calls in Riverpod controllers. Build method should only read data from providers, never fetch data.

### 2. NEVER Hardcode Colors (Your App Will Look Broken in Dark Mode)
❌ **Wrong:** Using Colors.white or Colors.black stays the same in dark mode - users see white text on white backgrounds.

✅ **Right:** Always use Theme.of(context).colorScheme.surface, Theme.of(context).colorScheme.primary etc. These automatically change between light and dark modes.

### 3. NEVER Use ref.read() in build() Methods (Widgets Won't Update)
❌ **Wrong:** Using ref.read() in build() gets data once and never updates when the data changes - widgets show stale data forever.

✅ **Right:** Use ref.watch() in build() methods so widgets rebuild when data changes. Only use ref.read() in event handlers like button presses.

### 4. NEVER Forget to Handle Loading States (Users See Blank Screens)
❌ **Wrong:** Not handling loading states shows empty screens while data loads - users think the app is broken.

✅ **Right:** Always use .when() for async providers to show loading indicators, handle errors, and display data properly.

### 5. NEVER Skip Error Handling (Users Get Confused by Crashes)
❌ **Wrong:** Not handling network errors crashes the app or shows confusing technical error messages.

✅ **Right:** Wrap all async operations in try-catch blocks and show user-friendly error messages like "Could not save workout. Please try again."

## Architecture Rules (So Your Code Doesn't Become a Mess)

### We Use 3-Layer Clean Architecture
This app follows **3-layer clean architecture** (NOT 4-layer):
1. **Presentation Layer** - UI, widgets, controllers, providers
2. **Domain Layer** - Business logic, entities, use cases, repository interfaces
3. **Data Layer** - Repository implementations, data sources, API/database access (includes infrastructure like Supabase)

The flow is always: **Presentation → Domain → Data**

### Don't Import the Wrong Layers
❌ **Wrong:** Domain layer importing presentation layer files breaks the entire architecture and makes code impossible to test.

✅ **Right:** Domain can only import other domain files. Data can import domain files. Presentation can import domain and data files. Never go backwards.

### Never Access Infrastructure Directly from Presentation
❌ **Wrong:** Widgets directly accessing Supabase, Firebase, or other external services.

✅ **Right:** Presentation layer should only use domain layer abstractions (controllers, use cases). Let the data layer handle all external service interactions.

### Don't Put Business Logic in Widgets
❌ **Wrong:** Putting calculations, API calls, and business rules in widgets makes them impossible to test and reuse.

✅ **Right:** Move all business logic to controllers. Widgets should only display data and handle user interactions by calling controller methods.

## State Management Rules (So Your App Actually Works)

### Always Use copyWith() to Update State
❌ **Wrong:** Mutating state objects directly doesn't notify listeners - UI never updates even though data changed.

✅ **Right:** Always use state.copyWith() to create new state objects. This triggers rebuilds and keeps UI in sync with data.

### Don't Forget to Run build_runner
❌ **Wrong:** Adding @riverpod annotations but forgetting to generate code means your app won't compile.

✅ **Right:** Always run build_runner after adding @riverpod, @freezed, or JSON annotations. Use the WSL command provided below.

## Navigation Rules (So Users Don't Get Lost)

### Don't Navigate Outside the Tab System
❌ **Wrong:** Using pushReplacement() completely replaces the screen and hides the bottom navigation - users can't switch tabs anymore.

✅ **Right:** Use regular push() to navigate within tabs. This keeps the bottom navigation visible and maintains the tab structure.

### Don't Skip the OnboardingWrapper
❌ **Wrong:** Navigating directly to MainNavigationPage bypasses the onboarding check and breaks first-time user experience.

✅ **Right:** Always route authenticated users through OnboardingWrapper. It checks onboard_complete and shows onboarding or main app accordingly.

## WSL Development (So Commands Actually Work)

### Don't Use Regular Flutter Commands
❌ **Wrong:** Regular flutter commands fail in WSL because Flutter isn't installed in the Linux environment.

✅ **Right:** Always use the full Windows path: /mnt/c/Windows/System32/cmd.exe /c "flutter analyze"

### Common WSL Commands You'll Need:
- Check code quality: /mnt/c/Windows/System32/cmd.exe /c "flutter analyze"
- Generate code: /mnt/c/Windows/System32/cmd.exe /c "dart run build_runner build"
- Run tests: /mnt/c/Windows/System32/cmd.exe /c "flutter test"
- Build app: /mnt/c/Windows/System32/cmd.exe /c "flutter build apk"

## Quick Fixes for Common Problems

### "Provider not found" Error
**Problem:** You're trying to use a provider that doesn't exist.
**Fix:** Run build_runner after adding @riverpod annotations.

### "Colors don't change in dark mode"
**Problem:** You hardcoded colors instead of using theme.
**Fix:** Replace Colors.white with Theme.of(context).colorScheme.surface

### "Widget doesn't update when data changes"
**Problem:** You used ref.read() instead of ref.watch() in build method.
**Fix:** Use ref.watch() in build methods, ref.read() in event handlers.

### "App crashes when network is slow"
**Problem:** You didn't handle loading states or errors.
**Fix:** Always use .when() for async providers and handle loading/error cases.

### "Can't import files from different features"
**Problem:** You're trying to import across feature boundaries.
**Fix:** Move shared code to core/ or create proper dependency through repositories.

### "User sees onboarding every time they sign in"
**Problem:** The onboard_complete flag isn't being set to true after profile creation.
**Fix:** Check ProfileController.createProfile() - it should set onboardComplete: true when creating the profile.

### "Unit conversion showing wrong values"
**Problem:** You're not using the UnitConverter utility or converting at the wrong time.
**Fix:** Always store in metric (kg/cm) in database. Use UnitConverter for display only. Check existing PhysicalStatsWidget for examples.

### "Double conversion in profile updates"
**Problem:** Values are being converted twice when updating profile in imperial mode.
**Fix:** ProfileEditForm always returns metric values, so always pass isWeightMetric: true and isHeightMetric: true to ProfileController.updateProfile().

### "Form data lost when navigating back in multi-step forms"
**Problem:** Users lose entered data when navigating between form steps.
**Fix:** Add initialValue parameters to form widgets and pass current data from parent. See NameInputWidget, DateOfBirthWidget, and PhysicalStatsWidget for examples.

## File Structure You Must Follow

Each feature goes in its own folder under lib/features/ with these subfolders:
- domain/ - Pure business logic, entities, repository interfaces, use cases
- data/ - API calls, JSON models, repository implementations
- presentation/ - Pages, widgets, controllers, providers

Core/ folder is for shared code like themes, services, and utilities.

Never import presentation code into domain layer. Keep features independent.

## When You're Stuck

1. **Look at existing code first** - Find a similar feature and copy the pattern
2. **Check the auth feature** - It has examples of most patterns you'll need
3. **Check the profile feature** - It shows complete clean architecture with forms, validation, and unit conversion
4. **Run the commands** - Make sure you've generated all the code
5. **Check imports** - Make sure you're not importing across architecture boundaries
6. **Test in both light and dark mode** - Your colors should work in both

Remember: If something seems too complicated, you're probably doing it wrong. Look at how similar things are done in the existing code.

## Key Features and Patterns

### User Profile & Onboarding
- **OnboardingWrapper** - Routes users through onboarding or main app
- **ProfileController** - Manages profile state with Riverpod
- **UnitConverter** - Handles metric/imperial conversions
- **Multi-step forms** - See OnboardingPage for 5-step wizard pattern with data persistence
- **Form validation** - Check form widgets for validation patterns
- **Form data persistence** - All form widgets accept initialValue parameters to maintain data during navigation

### Data Storage Strategy
- **Always store metric** - Weight in kg, height in cm in database
- **Display user preference** - Use UnitConverter for UI display only
- **Profile completion** - onboard_complete flag determines navigation flow

### Unit System & Settings
- **SettingsService** - Persists user preferences like unit system using SharedPreferences
- **Unit toggle location** - Always in home page drawer menu, never in individual pages
- **ProfileController.toggleUnits()** - Handles unit switching and persistence
- **ProfileEditForm conversion** - Always converts input to metric before saving
- **Profile page** - Clean display/edit interface, no unit controls (those are in drawer)

### Profile Management Patterns
- **ProfilePage structure** - View mode shows ProfileInfoCard, edit mode shows ProfileEditForm
- **Edit flow** - Toggle between view/edit modes, save updates through ProfileController
- **Loading states** - Handle loading, error, and empty states properly
- **Form validation** - All profile edit forms include proper validation
- **Success feedback** - Show SnackBar confirmation after successful updates

### Home Drawer Menu Structure
The home page drawer contains these items in order:
1. **Profile** - Navigate to profile management
2. **Device Settings** - Navigate to device configuration  
3. **Unit System** - Toggle metric/imperial with live switch and labels
4. **Sign Out** - Authentication logout

### Settings & Preferences Architecture
- **SharedPreferences** - Use for simple key-value storage (unit preferences, etc.)
- **SettingsService** - Centralized service for all app preferences
- **Controller integration** - Controllers should load preferences on init and save on change
- **Real-time updates** - Settings changes should immediately update UI across entire app

## CRITICAL: PowerSync Offline-First Architecture

### Our App is Offline-First Using PowerSync + Supabase
This app uses **PowerSync for offline-first data access** with Supabase as the cloud backend. This is NOT a traditional network-dependent app.

### The PowerSync Pattern (MUST FOLLOW)
✅ **Correct Pattern:** Presentation → Domain → Data → PowerSync Local DB → Auto Sync to Supabase
❌ **NEVER DO:** Presentation → Domain → Data → Direct Supabase API calls

### PowerSync Requirements for All New Features

#### 1. Add Tables to PowerSync Schema
```dart
// In lib/models/schema.dart - ALWAYS add new tables here first
// NOTE: DO NOT include 'id' column - PowerSync adds it automatically
const Table('your_table', [
  Column.text('user_id'),
  Column.text('name'),
  Column.text('created_at'),
  // ... other columns (NO ID COLUMN HERE)
], indexes: [
  Index('user_id', [IndexedColumn('user_id')])
])
```

#### 2. Always Include ID in INSERT Statements
```dart
// In your local data source - ALWAYS include id with uuid()
final results = await db.execute('''
  INSERT INTO your_table(
    id, user_id, name, created_at
  ) VALUES(uuid(), ?, ?, datetime())
  RETURNING *
''', [userId, name]);
```

#### 3. Ensure Supabase Table Matches PowerSync Schema
```sql
-- Your Supabase table MUST match PowerSync data types exactly
CREATE TABLE your_table (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,  -- Required for sync
  user_id TEXT NOT NULL,                          -- text in PowerSync = TEXT in Supabase
  name TEXT NOT NULL,
  created_at TEXT NOT NULL,                       -- text timestamps, not TIMESTAMP
  weight_kg REAL,                                 -- real in PowerSync = REAL in Supabase  
  is_active INTEGER DEFAULT 0                     -- integer in PowerSync = INTEGER in Supabase
);
```

#### 5. Create BOTH Local and Remote Data Sources
- **ProfileLocalDataSource** - Uses PowerSync local database (db.execute, db.get, db.watch)
- **ProfileRemoteDataSource** - Uses Supabase client (for PowerSync sync, not direct app usage)

#### 6. Repository Uses Local Data Source ONLY
```dart
// ✅ CORRECT: Offline-first approach
final result = await localDataSource.getProfile(userId);

// ❌ WRONG: Network-dependent approach
final result = await remoteDataSource.getProfile(userId);
```

#### 7. Handle DateTime Objects Correctly
```dart
// ✅ CORRECT: Convert to string for SQLite storage
profile.dateOfBirth.toIso8601String()

// ❌ WRONG: DateTime objects can't be stored in SQLite
profile.dateOfBirth
```

#### 8. Update PowerSync Sync Rules
```yaml
# Always add sync rules for new tables in PowerSync dashboard
your_feature:
  parameters: select request.user_id() as user_id
  data:
    - select * from your_table where user_id = bucket.user_id
```

### PowerSync Benefits
- **Instant Data Access** - No loading screens for cached data
- **Offline Functionality** - App works completely without internet
- **Automatic Sync** - Data syncs automatically when online
- **Real-time Updates** - Live data streaming with db.watch()
- **Conflict Resolution** - PowerSync handles sync conflicts automatically

### Common PowerSync Mistakes to Avoid

#### "id is required, constraint failed" Error
**Problem:** PowerSync requires explicit `id` column in INSERT statements - it does NOT auto-generate IDs
**Fix:** Always include `id` column in INSERT with `uuid()` function:
```sql
INSERT INTO table_name(id, other_columns) VALUES(uuid(), ?, ?)
```

#### Schema Mismatch Between PowerSync and Supabase
**Problem:** PowerSync local schema doesn't match Supabase backend table structure
**Fix:** 
- PowerSync schema defines BOTH local and remote structure
- Supabase tables must match PowerSync schema exactly
- Use text for dates, real for decimals, integer for booleans

#### PowerSync Schema vs Manual ID Columns
**Problem:** Adding `Column.text('id')` to PowerSync schema causes "id column is automatically added" error
**Fix:** 
- ❌ NEVER add `id` column to PowerSync schema - it's auto-added
- ✅ DO include `id` in INSERT statements with `uuid()`

#### "Failed to update profile - DateTime" Error
**Problem:** DateTime objects can't be stored directly in SQLite
**Fix:** Always use `.toIso8601String()` when storing DateTime in PowerSync

#### "Error loading profile" When Offline
**Problem:** Repository is using remote data source instead of local
**Fix:** Repository should use localDataSource for all read operations

#### "Provider not found for LocalDataSource"
**Problem:** Forgot to add local data source provider
**Fix:** Add @riverpod provider for LocalDataSource in providers file

#### PowerSync Sync Errors in Logs
**Normal:** Sync errors when offline are expected - PowerSync retries automatically
**Action:** Ignore "Failed host lookup" errors when testing offline functionality

### PowerSync Data Flow
1. **Write Operations:** App → Local PowerSync DB → Background sync to Supabase
2. **Read Operations:** App → Local PowerSync DB (instant, even offline)
3. **Real-time:** PowerSync streams changes from Supabase → Local DB → App UI updates
4. **Offline:** All operations work with local database, sync when connection restored

### Key Files for PowerSync Integration
- **Schema:** `/lib/models/schema.dart` - Define all tables here
- **Local DataSource:** `/lib/features/*/data/datasources/*_local_datasource.dart`
- **Global DB:** `/lib/powersync.dart` - Contains global `db` instance
- **Sync Rules:** PowerSync dashboard - Define what data syncs per user

Remember: **PowerSync is not just an add-on, it's the core data architecture.** Every new feature MUST use this pattern to maintain offline-first functionality.

## CRITICAL: BLE Security & Authentication System

### Our App Uses HMAC-SHA256 Bidirectional Authentication for Forma Devices
This app implements **enterprise-grade security** for BLE device connections using HMAC-SHA256 bidirectional authentication. This is NOT a simple BLE connection - it's a **secure, authenticated communication channel**.

### BLE Security Pattern (MUST FOLLOW)
✅ **Correct Flow:** Scan → Connect → Authenticate (2-Phase HMAC) → Secure Session → Protected Operations
❌ **NEVER DO:** Connect → Direct characteristic access without authentication

### Authentication Architecture Overview

#### Security States & Entities
- **AuthState.none** - No authentication attempted
- **AuthState.appAuthenticated** - Phase 1 complete (app verified by device) 
- **AuthState.fullyAuthenticated** - Phase 2 complete (device verified by app)
- **AuthenticationSessionEntity** - Tracks secure session with device
- **AuthenticationStateEntity** - Tracks authentication progress and status

#### Two-Phase Authentication Process
1. **Phase 1: App → Device Authentication**
   - Device sends random challenge to app
   - App calculates HMAC-SHA256(secret, deviceId + challenge)
   - App sends response to device
   - Device verifies response and sets auth status to 1

2. **Phase 2: Device → App Authentication**
   - App sends random challenge to device
   - Device calculates HMAC-SHA256(secret, deviceId + challenge)
   - Device sends response to app
   - App verifies response and confirms full authentication

### BLE Security Implementation Rules

#### 1. NEVER Skip Authentication
❌ **Wrong:** Connecting to device and immediately accessing characteristics
```dart
await device.connect();
await characteristic.read(); // SECURITY VIOLATION!
```

✅ **Right:** Always authenticate after connection
```dart
await device.connect();
final session = await authenticateDevice(device); // Required!
if (session.isFullyAuthenticated) {
  await characteristic.read(); // Now secure
}
```

#### 2. NEVER Hardcode Security Keys
❌ **Wrong:** Using test keys in production
```dart
// NEVER use testSharedSecret in production!
final secret = BleConstants.testSharedSecret;
```

✅ **Right:** Use secure key storage for production
```dart
// Use Flutter Secure Storage or similar for production keys
final secret = await secureStorage.getSecurityKey();
```

#### 3. NEVER Ignore Authentication Failures
❌ **Wrong:** Continuing to use device after auth failure
```dart
try {
  await authenticate(device);
} catch (e) {
  // Still using device - SECURITY RISK!
  await device.readCharacteristic();
}
```

✅ **Right:** Disconnect immediately on auth failure
```dart
try {
  await authenticate(device);
} catch (e) {
  await device.disconnect(); // Required for security
  throw AuthenticationFailure();
}
```

#### 4. NEVER Mix Authentication and Connection Logic
❌ **Wrong:** Authentication logic in BLE connection methods
✅ **Right:** Keep authentication separate in its own service layer

### Authentication Service Structure

#### Core Authentication Components
- **FormaAuthenticator** - Main authentication service with HMAC calculations
- **BleSecurityDataSource** - Handles authentication BLE characteristics
- **AuthenticationRepository** - Domain layer abstraction for auth operations
- **Authentication Use Cases** - Business logic for auth operations

#### Authentication Characteristics (UUIDs)
```dart
// Custom authentication service
static const String customServiceUuid = "12345678-1234-1234-1234-123456789ABC";

// Authentication characteristics 
static const String deviceChallengeUuid = "12345678-1234-1234-1234-123456789AC0";
static const String appResponseUuid     = "12345678-1234-1234-1234-123456789AC1"; 
static const String appChallengeUuid    = "12345678-1234-1234-1234-123456789AC2";
static const String deviceResponseUuid  = "12345678-1234-1234-1234-123456789AC3";
static const String authStatusUuid      = "12345678-1234-1234-1234-123456789AC4";
```

#### DeviceController Integration
The DeviceController automatically handles authentication:
1. User initiates connection
2. BLE connection established
3. **Authentication automatically triggered**
4. On success: Device marked as authenticated with secure session
5. On failure: Device immediately disconnected

### Security UI Components

#### Authentication Status Widgets
- **AuthenticationStatusWidget** - Full authentication progress display
- **SecurityIndicatorWidget** - Compact security badges for device lists  
- **AuthenticationPhaseWidget** - Detailed 2-phase progress indicator
- **DeviceSecurityBadge** - Simple secure/not-secure badge

#### Authentication State Tracking
```dart
// DeviceConnectionState includes authentication fields
@Default(false) bool isAuthenticating,
@Default(false) bool isAuthenticated,
AuthenticationStateEntity? authenticationState,
AuthenticationSessionEntity? authenticationSession,
@Default(0) int authenticationProgress,
```

### Common BLE Security Issues & Fixes

#### "Authentication service not found" Error
**Problem:** Device doesn't support secure authentication or wrong service UUID
**Fix:** Ensure device firmware supports authentication and check service UUID matches

#### "HMAC verification failed" Error  
**Problem:** Wrong shared secret or device ID mismatch
**Fix:** Verify shared secret matches device and device ID extraction is correct

#### "Authentication timeout" Error
**Problem:** Authentication taking longer than 30 seconds
**Fix:** Check BLE connection stability and device responsiveness

#### "Device disconnected during auth" Error
**Problem:** BLE connection lost during authentication process
**Fix:** Ensure device is close enough and has stable power/battery

#### "Session expired" Warning
**Problem:** Authentication session has timed out (30+ minutes inactive)
**Fix:** Re-authenticate device or show user session expiry message

### Authentication Security Best Practices

#### Production Security Checklist
1. ✅ **Replace test keys** - Never use BleConstants.testSharedSecret in production
2. ✅ **Secure key storage** - Use Flutter Secure Storage for production keys
3. ✅ **Key rotation** - Implement mechanism to update device keys periodically
4. ✅ **Certificate pinning** - Pin certificates for key distribution if using remote keys
5. ✅ **Logging controls** - Disable detailed auth logging in production builds
6. ✅ **Timeout configuration** - Use 2-second timeout in production (vs 30s in development)

#### Testing & Validation
- **Test vectors included** - Use known HMAC test vectors to validate implementation
- **Authentication history** - Track auth attempts for debugging and monitoring
- **Session management** - Validate session lifecycle and cleanup
- **Error simulation** - Test authentication failure scenarios

### Authentication File Structure
```
lib/features/device/
├── domain/
│   ├── entities/
│   │   ├── authentication_state_entity.dart
│   │   ├── authentication_session_entity.dart  
│   │   └── authentication_challenge_entity.dart
│   ├── repositories/
│   │   └── authentication_repository.dart
│   └── usecases/
│       ├── authenticate_device_usecase.dart
│       ├── get_authentication_status_usecase.dart
│       ├── manage_authentication_session_usecase.dart
│       └── validate_authentication_usecase.dart
├── data/
│   ├── services/
│   │   └── forma_authenticator.dart
│   ├── datasources/
│   │   └── ble_security_datasource.dart
│   ├── repositories/
│   │   └── authentication_repository_impl.dart
│   └── models/
│       ├── authentication_state_model.dart
│       ├── authentication_session_model.dart
│       └── authentication_challenge_model.dart
└── presentation/
    ├── providers/
    │   └── authentication_providers.dart
    └── widgets/
        ├── authentication_status_widget.dart
        └── security_indicator_widget.dart
```

### Key Authentication Constants
```dart
// Security configuration in ble_constants.dart
static const Duration authTimeout = Duration(seconds: 30); // Development
static const Duration authTimeoutProduction = Duration(seconds: 2); // Production
static const int challengeLength = 16; // Challenge size in bytes
static const int hmacLength = 16; // HMAC result size (truncated SHA256)
static const int authResponseLength = 20; // HMAC + Device ID
```

Remember: **BLE Security is not optional for Forma devices.** Every device connection MUST go through the authentication process to ensure secure communication and prevent device spoofing attacks.
