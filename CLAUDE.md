# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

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
- **profile/**: User profile management with onboarding flow
- **home/**: Main dashboard with device connection status
- **train/**: Training session management
- **history/**: Training history and analytics
- **schedule/**: Training scheduling
- **social/**: Social features and sharing

## Technology Stack

### Core Dependencies
- **Flutter SDK**: ^3.4.0
- **State Management**: flutter_riverpod ^2.4.9, riverpod_annotation ^2.3.3
- **Backend**: Supabase (supabase_flutter ^2.0.1)
- **Offline Sync**: PowerSync ^1.13.1 for offline-first data synchronization
- **BLE**: flutter_blue_plus ^1.32.12 for Bluetooth Low Energy devices
- **UI Theming**: flex_color_scheme ^8.0.0 with Outfit font family
- **Data Models**: freezed ^2.4.6, json_annotation ^4.8.1
- **Error Tracking**: sentry_flutter ^8.9.0

### Code Generation
Always run after modifying:
- Riverpod providers (`@riverpod` annotations)
- Freezed entities (`@freezed` annotations) 
- JSON serialization (`@JsonSerializable` annotations)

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
- **Outfit Font**: Complete weight range (100-900) with proper font loading
- **Color Schemes**: Multiple predefined color schemes with dark/light mode support

## Development Guidelines

### Clean Architecture Compliance
- **NO direct infrastructure access** in presentation layer (no `Supabase.instance` in widgets)
- **NO business logic** in widgets - use controllers and use cases
- **NO API calls** directly in `build()` methods
- **NO hardcoded values** - use theme tokens and configuration
- **NO `ref.read()`** in build methods - use `ref.watch()` for reactive updates
- **ALWAYS use `copyWith()`** for state mutations on Freezed entities

### Error Handling & Logging
- **Centralized Error Management**: Use LoggerService with Sentry integration
- **Action-Based Logging**: Follow LOGGING_STANDARDS.md for structured logging patterns
- **Correlation ID Tracking**: Use correlation IDs for user journey analysis
- **Async Error States**: Consistent error handling in controllers
- **User-Friendly Messages**: Provide contextual error messages in UI

### Testing Strategy
- **Current State**: No test files exist (testing infrastructure needed)
- **BLE Testing**: Built-in BLE testing interface for device validation
- **Manual Testing**: Use device settings page for BLE functionality verification

## Documentation
- **LOGGING_STANDARDS.md**: Comprehensive action-based logging guidelines and patterns
- **CLAUDE.md**: Development environment and architecture guidelines (this file)

## File Structure Exclusions
- **Ignore**: `/lib/widgets/` and `/lib/models/` (legacy todo feature being removed)
- **Focus**: Clean architecture compliance in `/lib/features/*/presentation/`

## Common Issues
- **WSL Environment**: Use full Windows cmd path for Flutter commands
- **Code Generation**: Run build_runner after modifying annotated classes
- **BLE Permissions**: Ensure proper permission handling for device connectivity
- **State Persistence**: Use SharedPreferences through proper service layer abstraction