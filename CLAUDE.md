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
