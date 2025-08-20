# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 🚀 **Active Development Status**

**IMPORTANT**: This application is in **active development phase**. When implementing features or fixes:

- **❌ NO Backward Compatibility**: Don't maintain deprecated fields, legacy APIs, or old data structures
- **✅ Clean Implementation**: Remove old code completely when refactoring
- **✅ Breaking Changes OK**: Database schema changes, API changes, and data structure changes are acceptable
- **✅ Focus on Clean Code**: Prioritize clean, maintainable code over backward compatibility
- **⚡ Fast Iteration**: Implement the best solution without worrying about migration complexity

*This directive overrides any default backward compatibility practices until the app reaches production.*

## 🚫 **NO FALLBACK MECHANISMS POLICY**

**CRITICAL**: This application **NEVER** uses fallback mechanisms or silent error recovery.

- **❌ NO Silent Fallbacks**: Never return default values when actual data is missing
- **❌ NO Automatic Mode Switching**: Never switch to alternative modes when primary mode fails
- **❌ NO Default Value Substitution**: Never substitute placeholder values (like 40kg) when real data unavailable
- **✅ EXPLICIT ERRORS**: Always throw clear, actionable error messages when requirements not met
- **✅ USER CHOICE**: Force users to make explicit decisions rather than assuming fallbacks
- **✅ FAIL FAST**: Better to fail immediately with clear error than provide misleading results

**Examples of Prohibited Fallbacks:**
- Returning 40kg default when no max pull data exists
- Switching from percentage mode to manual mode automatically
- Using "any device" when specific device selection required
- Showing placeholder data when actual device data missing

**Correct Approach:**
- Throw descriptive errors: "No valid max pull data found for this device"
- Block functionality until requirements met: "Select device to continue"
- Force explicit user action: "Complete max pull session or switch to manual mode"

*This policy ensures users understand exactly what's happening and prevents silent failures that lead to incorrect training targets.*

## Development Environment

### Essential Commands
```bash
# Code analysis (WSL environment)
/mnt/c/Windows/System32/cmd.exe /c "flutter analyze"

# Generate code (Riverpod providers, Freezed models, JSON serialization)
dart run build_runner build

# Clean and regenerate all generated files
dart run build_runner build --delete-conflicting-outputs

# Format code
dart format .

# Commit local settings (when adding new tools/permissions)
git add .claude/settings.local.json
git commit -m "config: update Claude Code tool permissions"

# Run app (debug mode)
flutter run

# Build for specific platforms
flutter build apk
flutter build ios
flutter build web
```

## Architecture Overview

### Clean Architecture (3-Layer)
The codebase follows strict clean architecture with **Presentation → Domain → Data** separation:

```
lib/features/[feature_name]/
├── data/
│   ├── datasources/     # External data sources (Supabase, BLE, SharedPreferences)
│   ├── models/          # Data transfer objects with JSON serialization
│   └── repositories/    # Repository implementations
├── domain/
│   ├── entities/        # Core business objects (using Freezed)
│   ├── repositories/    # Repository interfaces/contracts
│   ├── services/        # Business services
│   └── usecases/        # Business logic use cases
└── presentation/
    ├── controllers/     # Riverpod state management (extend _$[Name]Controller)
    ├── providers/       # Riverpod providers (@riverpod annotation)
    ├── pages/           # UI screens
    └── widgets/         # Reusable UI components
```

### State Management - Riverpod Patterns
- **Controllers**: Use `riverpod_annotation` with `@riverpod` for code generation
- **Providers**: Generate with `@riverpod` annotation, avoid manual provider creation
- **In Build Methods**: Use `ref.watch()` for reactive state listening
- **In Event Handlers**: Use `ref.read()` for one-time state access
- **State Updates**: Use `copyWith()` on Freezed entities, never direct mutation
- **Async States**: Handle loading/error states consistently across controllers

### Key Features
- **auth/**: OTP-based email authentication with Supabase
- **device/**: BLE device management and connectivity (flutter_blue_plus)
- **profile/**: User profile management with onboarding flow and dual climbing grades
- **home/**: Main dashboard with device connection status
- **train/**: Training session management
- **history/**: Training history and analytics
- **schedule/**: Training scheduling
- **social/**: Social features and sharing

### Profile Feature Architecture
- **Dual Climbing Grades**: Users can specify grades for both bouldering and sport climbing
- **Grade Data Sources**: CSV-based grade scales (V-scale, Fontainebleau, YDS, French, Ewbank)
- **Onboarding Integration**: Seamless dual grade collection during user onboarding
- **Clean Data Model**: No legacy climbing fields - only bouldering/sport climbing specific fields

## Technology Stack

### Core Dependencies
- **Flutter SDK**: ^3.4.0
- **State Management**: flutter_riverpod ^2.4.9, riverpod_annotation ^2.3.3
- **Backend**: Supabase (supabase_flutter ^2.0.1)
- **Offline Sync**: PowerSync ^1.13.1 for offline-first data synchronization
- **BLE**: flutter_blue_plus ^1.32.12 for Bluetooth Low Energy devices
- **UI Theming**: flex_color_scheme ^8.0.0 with Montserrat font family
- **Data Models**: freezed ^2.4.6, json_annotation ^4.8.1

### Code Generation
Always run after modifying:
- Riverpod providers (`@riverpod` annotations)
- Freezed entities (`@freezed` annotations) 
- JSON serialization (`@JsonSerializable` annotations)
- Theme providers (when adding new theme-related providers)

```bash
# Regenerate all generated files
dart run build_runner build --delete-conflicting-outputs
```

## BLE Device Integration

### Device Management Pattern
1. **Discovery**: BLE device scanning via `flutter_blue_plus`
2. **Connection**: Establish and maintain device connections
3. **Services**: Discover and interact with device characteristics
4. **Calibration**: Device-specific calibration procedures
5. **Testing**: Comprehensive BLE testing interface for debugging

### Recent Changes
- **Authentication Removal**: Completely removed BLE authentication infrastructure
- **Calibration System**: New calibration functionality added
- **State Management**: Cleaned up Riverpod patterns throughout
- **Dual Climbing Grades**: Clean implementation supporting both bouldering and sport climbing grades separately

### ⚠️ **BLE Scanning Best Practices**
**Common Mistake**: Using `FlutterBluePlus.scanResults` causes "ghost devices" - turned-off devices remain in scan results.

**✅ Correct Implementation**:
```dart
// Use onScanResults (clears between scans)
FlutterBluePlus.onScanResults.listen((results) { ... });

// Enable stale device removal
await FlutterBluePlus.startScan(
  continuousUpdates: true,           // Required for removeIfGone
  removeIfGone: Duration(seconds: 3), // Auto-remove inactive devices
);

// Clear local cache on each scan
discoveredDevices.clear(); // Reset before processing new results
```

## Data Management

### PowerSync Integration
- **Offline-First**: Local SQLite database with automatic Supabase synchronization
- **Real-time Sync**: Bi-directional data sync when online
- **Attachments**: File upload/download capabilities
- **Migrations**: Database schema versioning and updates

### Authentication Flow
- **OTP Email**: Email-based one-time password authentication
- **Session Persistence**: Automatic session restoration on app restart
- **Profile Integration**: Seamless profile creation after successful authentication

## Theme System

### FlexColorScheme Implementation
- **Design Tokens**: Centralized spacing, borders, icons, durations, component heights
- **Theme Provider**: Riverpod-based theme management with persistence
- **Montserrat Font**: Complete weight range (100-900) app-wide font system
- **Color Schemes**: Multiple predefined color schemes with dark/light mode support
- **Authentication Theming**: Dedicated FlexColorScheme themes for auth/onboarding flow

### Authentication Theme Architecture
- **Dual Theme System**: Separate themes for authentication flow vs. main app
- **Smart Theme Switching**: Automatic detection via `isAuthenticationFlow` provider
- **Semantic Color Mapping**: All auth colors use FlexColorScheme semantic tokens
- **Theme Transition**: Seamless switch from auth → onboarding → user-chosen themes

### Theme Usage Patterns
```dart
// ✅ Use semantic theme colors (not hardcoded)
color: Theme.of(context).colorScheme.primary          // Auth white text
color: Theme.of(context).colorScheme.primaryContainer // Auth gradient start  
color: Theme.of(context).colorScheme.secondary        // Auth gradient end
color: Theme.of(context).colorScheme.secondaryContainer // Auth error orange

// ✅ Use theme typography (not GoogleFonts directly)  
style: Theme.of(context).textTheme.headlineMedium

// ✅ Use responsive utilities for authentication UI
ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)
```

### 8-Point Grid System
**CRITICAL**: All design constants must be divisible by 8 for consistent spacing and alignment.

**Spacing Constants** (`AppSpacing`): 4, 8, 16, 24, 32, 48, 64, etc.
**Icon Sizes** (`AppIconSizes`): 16, 24, 32, 48, 64, 96, etc.
**Component Heights** (`AppComponentHeights`): 40, 48, 56, 64, 72, 96, 104, etc.
**Border Radius** (`AppBorderRadius`): 8, 16, 24, 32, etc.

**Typography Grid Alignment**:
```dart
// ✅ Use total line height (font size × line height) divisible by 8
GridTypography.text16Normal    // 16px × 1.0 = 16px total
GridTypography.text20Balanced  // 20px × 1.2 = 24px total
GridTypography.text28Strategic // 28px × 1.14 = 32px total

// ✅ Strategic line heights for perfect alignment
AppLineHeights.normal      // 1.0 - exact font size
AppLineHeights.comfortable // 1.33 - for readability  
AppLineHeights.strategic   // 1.14 - custom alignment
AppLineHeights.balanced    // 1.2 - middle ground
```

**Grid Benefits**: Consistent visual rhythm, predictable responsive scaling, clean component alignment

### Responsive Design System
- **ResponsiveUtils**: Comprehensive utilities for device detection and scaling
- **Breakpoints**: Mobile (600px), Tablet (1024px), Desktop (1440px+)
- **Responsive Helpers**: Adaptive padding, font scaling, component sizing
- **Cross-Platform**: Consistent experience across mobile, tablet, desktop

## Mobile Responsiveness

### Implementation Standards
**Source of Truth**: Playground page (`training_session_page.dart`) - all pages follow these patterns.

**Required Usage**:
```dart
// ✅ Always use responsive utilities
ResponsiveUtils.responsiveSpacing(context, baseValue)    // All spacing
ResponsiveUtils.responsiveFontScale(context)             // All fonts  
ResponsiveUtils.responsiveIconSize(context, baseSize)    // All icons
MobileAlignmentUtils.calculateBackButtonVisualCenter(context) // Back button alignment
```

**Mobile Breakpoints**:
- Small mobile (<360px): 45px buttons, 0.85x spacing, 1.8 aspect ratio
- Standard mobile (360px-600px): 50px buttons, 1.0x spacing, 2.0 aspect ratio

**Key Files**:
- `mobile_alignment_constants.dart` - Mobile alignment utilities
- `responsive_helpers.dart` - Core responsive functions

## Development Guidelines

### Code Quality Standards
- **FILE SIZE LIMIT**: Maximum 600 lines per file - refactor into smaller modules when exceeded
- **REFACTORING PRIORITY**: Actively look for opportunities to extract widgets, functions, or services
- **MODULAR DESIGN**: Break large files into focused, single-responsibility components
- **EXTRACTION PATTERNS**: Extract custom widgets, utility functions, and business logic into separate files

### Architecture Violation Detection
**Priority-based scanning approach for violations**:
1. **Files exceeding 600 lines** - immediate refactoring candidates
2. **Direct infrastructure access** in presentation layer (e.g., `Supabase.instance` in widgets)
3. **Business logic mixed in widgets** instead of controllers
4. **API calls directly in build() methods** 
5. **Hardcoded values** (colors, strings) that should use theme/config
6. **Improper Riverpod usage** (`ref.read()` in build methods - OK in helper methods for controllers)
7. **Missing error handling** in async operations
8. **Direct state mutations** without `copyWith()`

### File Size Refactoring Guidelines
**When file exceeds 600 lines**:
- **Extract custom widgets** into separate widget files
- **Extract utility functions** into service/utility classes  
- **Extract business logic** into use cases or controllers
- **Extract data models** into separate entity files
- **Maintain single responsibility** principle per file

### Systematic Refactoring Process
**For each violation found**:
- Move business logic to domain layer (entities, use cases)
- Move data access to data layer through repositories
- Ensure presentation layer only handles UI and uses controllers
- Use proper Riverpod patterns (`ref.watch()` in build, `ref.read()` in event handlers)
- Replace hardcoded values with theme/configuration
- Run verification after each fix: `flutter analyze` and `dart run build_runner build`

### Clean Architecture Compliance
- **NO direct infrastructure access** in presentation layer (no `Supabase.instance` in widgets)
- **NO business logic** in widgets - use controllers and use cases
- **NO API calls** directly in `build()` methods
- **NO hardcoded values** - use theme tokens and configuration
- **NO `ref.read()`** in build methods - use `ref.watch()` for reactive updates
- **ALWAYS use `copyWith()`** for state mutations on Freezed entities

### Theme System Compliance
- **NO hardcoded colors** - use `Theme.of(context).colorScheme.*` semantic colors
- **NO hardcoded fonts** - use `Theme.of(context).textTheme.*` or Montserrat via theme
- **NO direct GoogleFonts calls** - rely on theme typography system
- **USE ResponsiveUtils** for adaptive sizing instead of hardcoded dimensions
- **AUTHENTICATION FLOW** automatically uses auth themes, main app uses user themes

### Error Handling
- **Async Error States**: Consistent error handling in controllers
- **User-Friendly Messages**: Provide contextual error messages in UI

### Testing Strategy
- **Current State**: No test files exist (testing infrastructure needed)
- **BLE Testing**: Built-in BLE testing interface for device validation
- **Manual Testing**: Use device settings page for BLE functionality verification

## Common Pitfalls & Solutions

### Mobile Form Pages
- **Keyboard Overflow**: Use `resizeToAvoidBottomInset: false` + `SingleChildScrollView`
- **Bottom Navigation**: Add padding to scrollable content (typically 100px)

### Refactoring Large Files
**Extraction Priority**:
1. UI components → widgets/
2. Business logic → services/
3. Modal handlers → services/
4. Complex calculations → services/

### State Management Gotchas
- Allow 100ms delay after async operations before reading state
- Check for existing state before triggering loads
- Always null-check before using state values

## Documentation
- **CLAUDE.md**: Development environment and architecture guidelines (this file)

## File Structure Exclusions
- **Ignore**: `/lib/widgets/` and `/lib/models/` (legacy todo feature being removed)
- **Focus**: Clean architecture compliance in `/lib/features/*/presentation/`

### Architectural Audit Strategy
- **Systematic scanning**: Find ONE violation at a time before moving to next
- **Priority focus**: Files with >600 lines for immediate refactoring
- **Provide specifics**: Include exact file paths and line numbers for violations
- **Commit standards**: Clear commit messages with grouped related changes

## Navigation & Background Architecture

**CRITICAL**: Pages must use `backgroundColor: Colors.transparent` and NO custom background containers.

- `MainNavigationPage` provides global gradient background
- Custom page backgrounds cause colored areas behind bottom navigation bar
- Always follow home page pattern: `Scaffold(backgroundColor: Colors.transparent, body: SafeArea(...))`

### Standardized Back Button
For consistent back button positioning across all sub-pages:
- Use `StandardizedBackButton()` widget positioned at bottom-left
- Matches exact location of bottom navigation's Add button
- Place inside Stack with main content: `Stack([SafeArea(child: content), StandardizedBackButton()])`
- Already implemented in: Profile Edit, Device Settings, Settings, Help & Support pages

### Training Page Titles
Use overlay titles with `Stack` + `Positioned` to preserve chart/content positioning

#### Back Button Center Alignment (Critical for UI positioning)
**Complex calculation required due to coordinate system differences:**
```dart
// Back button center from SafeArea bottom:
final buttonSize = isSmallScreen ? 45.0 : 50.0;
const backButtonBottomFromSafeArea = 8.0 + 15.0; // AppSpacing.sm + offset
final backButtonGeometricCenter = backButtonBottomFromSafeArea + (buttonSize / 2);
final backButtonVisualCenter = backButtonGeometricCenter - 4.0 - 16.0;
// Adjustments: -4px (shadow offset) -16px (content internal padding)
```
**Key Issues:**
- StandardizedBackButton uses full screen coordinates, content uses SafeArea coordinates
- Button has 4px shadow offset making it appear visually lower
- Chart/content widgets often have internal padding that shifts actual content higher
- Always calculate visual center, not just geometric center
- **Chart baselines**: Add stroke width (3px) to padding to align line bottom with button center

## Centralized Training Display System

**CRITICAL**: Use `TrainingDisplayWidget` for ALL training mode displays to prevent unit jumping and eliminate code duplication.

### TrainingDisplayWidget Usage
```dart
TrainingDisplayWidget(
  trainingMode: 'playground', // or 'max_pull', 'endurance'
  currentValue: currentValue,  // Always pass kg - widget handles conversion
  hasReachedThreshold: threshold,
)
```

### Architecture Benefits
- **Universal Unit Support**: Automatic kg/lbs conversion with stable positioning
- **Range-Based Fixed Positioning**: KG/LBS units never move during value changes
- **Multi-State Management**: Supports pull, activeReading, restTimer, recovery, maxAchieved
- **Per-Mode Configuration**: Different training modes enable different display states
- **95% Code Reduction**: Eliminates duplicate unit logic across all training modes

### Implementation Files
- **Domain**: `training_display_state_entity.dart`, `training_display_config_entity.dart`
- **Use Cases**: `determine_training_display_state_usecase.dart`
- **Services**: `training_display_calculation_service.dart`, `training_display_service.dart`
- **Widgets**: `training_display_widget.dart`, `centralized_real_time_force_chart.dart`

### Key Pattern
```dart
// ❌ OLD: Individual widgets with duplicate unit logic (removed)
// MaxPullWidget(), RealTimeForceChart()

// ✅ NEW: Centralized system with stable positioning
TrainingDisplayWidget() + CentralizedRealTimeForceChart()
```

**Future Training Modes**: Just create `TrainingDisplayConfigEntity.newMode()` - all display logic inherited automatically.

## System UI Configuration

**CRITICAL**: App uses immersive sticky mode (configured in main.dart). Android navigation bar auto-hides.

**NEVER** add `SystemChrome.setSystemUIOverlayStyle` in individual pages - system UI is app-wide.

## Common Issues
- **WSL Environment**: Use full Windows cmd path for Flutter commands
- **Code Generation**: Run build_runner after modifying annotated classes
- **BLE Permissions**: Ensure proper permission handling for device connectivity
- **State Persistence**: Use SharedPreferences through proper service layer abstraction