# Task Description: Clean Architecture Compliance Audit and Refactoring

## Objective
Systematically scan the Flutter codebase to identify and fix clean architecture violations, ensuring proper 3-layer architecture with separation of concerns using Riverpod for state management.

## Background
- App follows **3-layer clean architecture**: Presentation → Domain → Data
- Must use Riverpod for state management throughout
- Uses flexible color scheme for theming
- Features include auth, profile, device management with onboarding

## Task Requirements

### 1. Systematic Architecture Scanning
**Find violations in this order of priority**:
- **Files exceeding 550 lines** - immediate refactoring candidates
- Direct infrastructure access in presentation layer (e.g., Supabase.instance in widgets)
- Business logic mixed in widgets instead of controllers
- API calls directly in build() methods
- Hardcoded values (colors, strings) that should use theme/config
- Improper Riverpod usage (ref.read() in build methods)
- Missing error handling in async operations
- Direct state mutations without copyWith()

### 2. Fix Each Violation Following Clean Architecture
**For each violation found**:
- **For files >550 lines**: Extract widgets, functions, services into separate focused files
- Move business logic to domain layer (entities, use cases)
- Move data access to data layer through repositories
- Ensure presentation layer only handles UI and uses controllers
- Use proper Riverpod patterns (ref.watch() in build, ref.read() in event handlers)
- Replace hardcoded values with theme/configuration

### 2.1. File Size Refactoring Guidelines
**When file exceeds 550 lines**:
- **Extract custom widgets** into separate widget files
- **Extract utility functions** into service/utility classes
- **Extract business logic** into use cases or controllers
- **Extract data models** into separate entity files
- **Maintain single responsibility** principle per file

### 3. Documentation & Testing
**For each fix**:
- Add proper documentation comments explaining domain logic
- Create test steps to verify functionality still works
- Ensure no regressions in user experience
- Run `flutter analyze` and `dart run build_runner build`

### 4. Commit Standards
**Each fix should have**:
- Clear commit message explaining what/why/how
- Grouped related changes in single commits
- Proper Co-authored-by attribution

### 5. Scanning Strategy
- **Ignore** `/lib/widgets/` and `/lib/models/` (todo feature being removed)
- **Focus on** `/lib/features/*/presentation/` layers
- **PRIORITIZE** files with >550 lines for immediate refactoring
- **Find ONE violation at a time** before moving to next
- **Provide specific file paths and line numbers**

## Expected Deliverables
1. List of all violations found with specific locations
2. Clean architecture refactoring for each violation
3. Test verification that functionality remains intact
4. Proper git commits with clear messages
5. Updated CLAUDE.md with architecture guidelines if needed

## Success Criteria
- **All files under 550 lines** with proper modular structure
- All presentation layer code follows clean architecture
- No direct infrastructure access in widgets
- All business logic in domain layer
- Proper Riverpod state management patterns
- Theme-aware UI components
- No analysis errors or warnings

**Goal**: Transform codebase to strictly follow clean architecture principles while maintaining all existing functionality.