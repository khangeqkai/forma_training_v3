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
# Generate code (Riverpod providers, Freezed models, JSON serialization)
/mnt/c/Windows/System32/cmd.exe /c "dart run build_runner build"

# Clean and regenerate all generated files
/mnt/c/Windows/System32/cmd.exe /c "dart run build_runner build --delete-conflicting-outputs"

# Format code
/mnt/c/Windows/System32/cmd.exe /c "dart format ."

# Analyze code
/mnt/c/Windows/System32/cmd.exe /c "flutter analyze"

# Commit local settings (when adding new tools/permissions)
git add .claude/settings.local.json
git commit -m "config: update Claude Code tool permissions"
```

## Web Build (browser version)

The app also runs in the browser (Cloudflare Workers static assets, see `wrangler.jsonc`). iPhone users open it in the Bluefy browser for Web Bluetooth.

```bash
# Build (no caching service worker), then deploy
tool/build_web.sh
npx wrangler deploy
```

- **Never** deploy a plain `flutter build web --release`: it brings back the caching service worker that pins phones to old builds.
- **Loading screen**: `web/index.html` and `web/loading.js` draw the app gradient and the wordmark exactly where the sign-in page draws its logo, so the first frame takes over without a jump; move one and move the other. After 15 s with no first frame they say "Still loading" and offer Reload.
- **Wide windows**: `WebPhoneFrame` shows the phone layout in a 480px column and paints the app gradient across the rest of the window.
- **Keyboard**: phone browsers shrink the page and report no keyboard inset. Ask `KeyboardVisibilityScope.isVisible(context)`; never read `MediaQuery.viewInsets` directly, and never switch layouts on orientation.
- **Backgrounding**: decide whether the app left the foreground with `isAppBackgrounded(state)` (`lib/core/utils/app_background.dart`); in a browser `inactive` only means the window lost focus.
- **Leave warning**: pages holding an unsaved training session mix in `BrowserLeaveGuard` so reload/tab close asks first.
- **Security headers**: `web/_headers` sets the CSP and other headers for every response. A new backend or CDN origin must be added to its CSP, or the browser blocks it. Keep scripts in files (no inline `<script>`).
- **Database rules**: row-level security, storage policies and RPCs live in `supabase/migrations/`; apply with `npx supabase db push --remote` (CLI linked to the project). Older schema changes made before migrations were tracked (the `abandoned` rep outcome, REAL `time_above_target`, training session storage) are in `sql/`, never recorded as migrations: a database built from scratch needs them too, or uploads of those values fail.
- **Browser-only behaviour** stays behind `kIsWeb` or in `web/` so the Android/iOS apps are unaffected.

## Releases

- **Android/iOS**: ship as normal store builds (Play Store / App Store, or an APK). There is **no code push**: Shorebird was tried and removed (Dec 2026). Users get a change only when they install a new build, so a native plugin needs nothing special.
- **Web**: see Web Build above; a deploy is live on the next page load.
- Old installs keep running against the same Supabase data, so stored formats and server changes must stay readable by them (see Stored Times).

## Knowledge Graph (graphify)

A graphify knowledge graph of the codebase lives in `graphify-out/`. **Consult it before answering architecture/"how does X connect" questions, and refresh it after structural code changes.**

**Scope (intentional)**: the graph is built ONLY from hand-written Dart under `lib/`. The following are deliberately excluded as noise — **keep them out on every rebuild**:
- Generated code: `*.g.dart`, `*.freezed.dart`, `*.gr.dart`
- Compiled output: `web/*.worker.js` and other `.js`
- Platform scaffolding, launcher icons/images, standalone scripts (e.g. `max_pull_visualizer.py`)

A whole-project run pulls in ~33% junk (compiled JS, generated files, icons) — do not do it. Build clean instead:
```bash
# Clean rebuild: lib/ hand-written Dart only (code-only → fast AST, no LLM cost)
find lib -name '*.dart' ! -name '*.g.dart' ! -name '*.freezed.dart' ! -name '*.gr.dart'
# then run AST extraction over that list (see ~/.claude/skills/graphify/SKILL.md)
```

**Query / explore** the existing graph (no rebuild needed):
```
/graphify query "how does the device BLE layer connect to training sessions"
/graphify explain "failures.dart"
/graphify path "Auth UI" "Device BLE Data"
```

**Git**: only `graphify-out/GRAPH_REPORT.md` is tracked. `graph.json`, `graph.html`, `cache/`, and `manifest.json` are gitignored (large/regenerable/machine-local). Because `graph.json` is ignored, the `commit` skill's `git add graphify-out/graph.json` step is a harmless no-op.

## Architecture Rules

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

### Code Generation
Always run after modifying:
- Riverpod providers (`@riverpod` annotations)
- Freezed entities (`@freezed` annotations) 
- JSON serialization (`@JsonSerializable` annotations)

```bash
# Regenerate all generated files
/mnt/c/Windows/System32/cmd.exe /c "dart run build_runner build --delete-conflicting-outputs"
```


## Theme System Rules

The app has one dark theme, `AppTheme.build()` (`lib/core/theme/app_theme.dart`). Import `app_theme.dart` to get every token.

### Colours
- **Material roles mean what Material says**: `primary` white (text, icons, primary buttons), `onPrimary` black, `secondary` accent orange, `secondaryContainer` dark brown, `tertiary` gold (the active state everywhere: selected tab, chip, hand box), `surface` the dark page colour Material falls back to (menus, pickers), `onSurface` white, `error` the app's one red (= `AppColors.danger`) with `onError` black for text on a red fill.
- **Brand and data colours** with no Material role are in `AppColors` (`colors.dart`): background gradient (`backgroundTop`, `backgroundBottom`, `backgroundGradient`), `cardSurface`, `glassOverlay`, `control` (the grey of floating controls: bottom bar buttons, navigation bar), `accent`, gold ramp `gold300…gold700`, status `success`/`danger`/`warning`/`rest`, chart hands, analytics metrics (`metricRising`, `metricSustained`, `metricNearPeak`, `metricContact`, `metricNeutral`), session ratings, gesture profiles. Device colours a user can pick: `DevicePalette`.
- **Text colours**: text is white (`onSurface`/`primary`), `AppColors.textSecondary` (subtitles, messages, labels; 6.2:1 on a card) or `AppColors.textTertiary` (captions, hints, units; 5.0:1). Never fade text with an alpha; coloured text (red, gold, a metric) is used at full strength.
- **One red**: `AppColors.danger` / `colorScheme.error` (#FF8A80, 4.7:1 as text on a card) for errors, failed reps, under target and destructive actions. Text on a red fill is `onError` (black). `pullCue` and the `zone*` tints are fills, not status text.
- **Opacity**: `color.withValues(alpha: AppOpacity.x30)`, steps `x05`…`x90`, for fills, borders and tracks. Never type an alpha.
- Data and domain layers may hold `Color` values (stored device colours); UI code may not.

### Typography
Every text style is a `textTheme` role from `AppTextTheme` (`typography.dart`); each pairs a size, a line height on the 4px grid and a weight. At a call site change only colour; to stress words inside body or label text use `AppFontWeight.emphasis` (the only weight a call site may set):
```dart
style: textTheme.bodySmall?.copyWith(fontWeight: AppFontWeight.emphasis)
```
- Never set `fontSize`, `height` or a `FontWeight` on text; a title that should be lighter is the body role of its size (`titleMedium` → `bodyLarge`). Screen-size scaling is applied once to the whole theme by `ResponsiveTextTheme` (in `MaterialApp.builder`), so never multiply by `responsiveFontScale`.
- Scale (size/line/weight): displayLarge 64/64/700 (big numbers), displayMedium 48/56/700 (a card's hero), displaySmall 40/48/700, headlineLarge 32/40/700, headlineMedium 28/32/700 (page titles), headlineSmall 24/32/700 (dialog titles), titleLarge 20/24/700 (card titles), titleMedium 16/24/600 (rows), titleSmall 14/20/600, bodyLarge 16/24/400, bodyMedium 14/20/400 (sentences), bodySmall 12/16/400, labelLarge 14/16/500 (buttons, chips), labelMedium 12/16/500. `labelSmall` is retired for app code (the guard rejects it); the theme sets it to 12/16 only because Material's own widgets (date picker) read it.
- The live training readout is `AppTextTheme.readout` (56/72) or `readoutImperial` (48/72, lbs), with tabular figures; the box is the same height in both units. Big hand box numbers use `AppLetterSpacing.tightNumbers`.

### 8-Point Grid
Every layout number is 0, 1, 2, 4 or a multiple of 8, and comes from a token. Tokens never scale with the screen: a token draws at its own size on every phone (breakpoints only choose layouts and the text scale).
- **Spacing** (`AppSpacing`, `AppEdgeInsets`) is for gaps only: xs 4, sm 8, md 16, lg 24, xl 32, xxl 48, xxxl 64; `pageContent` (16). A gap is written one way: `const SizedBox(height: AppSpacing.md)`. Data cards pad `md`, dialogs and notices `lg`; page content ends with `BottomBarGeometry.contentClearance`.
- **Sizes are not spacing**: a component's height or width is `AppComponentHeights` (buttonSmall 40, buttonMedium 48, buttonLarge/inputField 56, sheetBar 64…) or `AppComponentSizes` (dot 8, barThin 4, bar 8, miniChart 64, chartCompact 128, profileImage, handContainer) or a named `static const` on its widget; a spinner is an icon size. Never `AppSpacing.x * 2`, a spacing token as a radius, or padding pieced together with `.add`.
- **Radius** (`AppBorderRadius`, `AppBorderRadii`): none 0, xs 4, sm 8, md 16, lg 24, xl 32, full (pills/circles). A box inside a padded surface takes outer radius minus padding: inside a card (24, padding 16) that is `insideCard` (8). Border widths: `AppBorderWidth`.
- **Icons** (`AppIconSizes`): sm 16, md 24, lg 32, xl 48, xxl 64, xxxl 96, used as they are.
- **Effects and motion**: blur strengths `AppBlur`; shadows `AppShadow` (small, floating, raised, glow: a blur and an offset; colour at the call site); animation durations `AppDurations` (fast 150, medium 300, slow 500, cueFade 1 s; `stagger` 120 between arriving cards, `shimmer` 1.2 s). Timers that are not animations are named constants where they are used.
- A one-off measurement with no token is a named `static const` on its widget (still on the grid), never a bare number in an argument.
- Each scale has one name per size. Add a step only when no existing one fits.

### Shared Surfaces
- **Glass cards**: `GlassCard` (`lib/core/widgets/glass_card.dart`), style `frosted` (list, profile and session cards) or `tinted` (control panels). Never build a `BackdropFilter` card by hand.
- **Dialogs and picker sheets**: `GlassDialog` / `GlassPanel` (`lib/core/widgets/glass_panel.dart`), or `GlassmorphicDialogWidget` for icon (`DialogIconBadge`) + title + message + actions. No `AlertDialog` or bare `Dialog`. Open every dialog with `showGlassDialog` (`lib/core/widgets/glass_dialog_route.dart`), never `showDialog`: it fades in while growing from 92% over 300 ms like the tab switch, fades out in 150 ms, and is instant with reduce motion. Picker sheets keep their slide up. A dialog that must be answered (`barrierDismissible: false`) also blocks system and browser back: `GlassmorphicDialogWidget` does it for you, other dialogs wrap themselves in `PopScope(canPop: false)` and make back do what Cancel does.
- **Form fields**: `FormFieldSurface` (`lib/core/widgets/form_field_surface.dart`) draws every field's box at 56px; the theme's input decoration removes borders and pads text with `AppEdgeInsets.formField`, so fields only add hint/label/suffix. A field with `onTap` is a picker and shows a down arrow by itself (never add your own). `LabelledField` puts the field's name above it: every form field has one, so a filled field still says what it holds. No `OutlineInputBorder` or bare `DropdownButton`.
- **Data cards**: every card that shows data (Home, Analytics) is an `InsightCard`: `titleLarge` title on the left, one `trailing` slot on the right for its controls (device chip, unit toggle, gear), height from its content (never fixed or square).
- **Numbers**: one number leads, its label steps back. Use `InsightText` number styles (`hero`, `value`, `lead`, `number`, `quietNumber`): all use tabular figures, so numbers don't shift as they change and line up down a list. A list row's figure is a right-aligned `LeadValue` (`lib/core/widgets/data_rows.dart`), e.g. "45.2 kg / best hand". Shares are `ShareBar` (bar = count of total, so equal bars mean equal shares). A pause between rows (rests) is a `LabelledDivider` ("1:00 rest"), not a full row. Charts label lines at their ends instead of a legend.
- **Lists and menus**: `ListGroup` + `ListRow` (`lib/core/widgets/list_group.dart`): related rows on one frosted card split by hairlines, with an optional caption ("Training", "Account"). Rows are `titleMedium` with an optional quiet subtitle; a user-picked colour shows as a dot, never as the row's fill. Delete is quiet in a row (or in Select mode / the detail page's `backAndDelete`), never a red button repeated down a list.
- **Normal empty states**: `NoticeCard` (`lib/core/widgets/notice_card.dart`): badge, title, one sentence, at most one action. A normal state (no device connected) is never shown in error colours.
- **Page titles**: `headlineMedium` on tab and page headers; card titles `titleLarge`, so the page title leads.
- **Chips**: `FilterChip` / `InputChip` / `ActionChip` / `ChoiceChip` styled only by the theme's `chipTheme` (selected = gold).
- **Buttons**: `FilledButton` (primary), `OutlinedButton` / `TextButton` (secondary), themed in `AppTheme` at 48 tall like the bottom bar buttons; no `ElevatedButton`. Destructive: `FilledButton.styleFrom(backgroundColor: colorScheme.error, foregroundColor: colorScheme.onError)`. One primary action per screen or dialog; the main action is a button, never small coloured text. Start a workout from its card with the white `IconButton.filled` play button; never a hand-built gradient button.
- **Tap targets**: a custom tappable area is `TapTarget` (`lib/core/widgets/tap_target.dart`), never a bare `GestureDetector`: it shows the hand pointer with a mouse (laptop browsers) while it has an `onTap`. Buttons and `InkWell` do this by themselves.
- **Snackbars**: `SnackBarService` only (`showSuccess`/`showWarning`/`showError`/`showInfo`); the theme gives them the card surface. Never set a snackbar `backgroundColor`.
- **Feedback colour**: `NotificationTone` (`lib/core/theme/notification_tone.dart`) is the only status colour in pop-ups: info white, success green, warning amber, error red. Snackbar icons and `DialogIconBadge` (`lib/core/widgets/dialog_icon_badge.dart`, the icon at the top of a dialog) take a tone. Dialog and sheet frames are a neutral hairline. Brand orange (`accent`) never marks status: users read it as a warning.
- **Structured training screen**: the background and target band show the hold. `HoldZoneTracker` (`lib/features/train/domain/services/hold_zone_tracker.dart`) measures the force against the zone and holds a change back 0.5 s; `holdZoneNotifierProvider` carries it. Colours: waiting dark, on target `success`, under target `danger` ("HARDER", hold paused), over target `warning` ("EASE OFF", hold keeps running), rep done gold, failed rep `danger`, rest `rest`. The target band uses the status colour; the background ends on its dark tint (`AppColors.zoneOnTarget` / `zoneUnder` / `zoneOver`) so the white force line stays readable. Red, green and amber backgrounds are kept for the hold zone: Playground and max pull use the normal gradient, with the red `AppColors.pullCue` shown only until the first pull. The band carries its target in the user's unit, and during a rest shows the next hold in rest blue. The last 3 s of a rest longer than that turn the readout box white with the count (`isRestFinalCount`, `rest_final_count.dart`). The max pull save page shows each hand's max and tags "New best" against the picked edge's record (`isMaxPullNewBest`); the record is per edge, so it can't be shown live.
- **Training screen layout**: `TrainingScreenLayout` (`lib/features/train/presentation/utils/training_screen_layout.dart`) is the only source of vertical positions on live training screens: title, hand boxes, arrow, readout, chart top. On a short screen the boxes shrink (to `AppComponentSizes.handContainerMin`) before the readout moves, so nothing covers the title. Never position by a fraction of the screen height elsewhere. The title is one line and its height follows the phone's text size. The readout box goes in `TrainingReadoutSlot` (it ignores the phone's text size, so its height is `TrainingScreenLayout.readoutHeight`, which the chart sits under); a word or count in it is a `ReadoutLine`, which scales it down to fit at the same height.
- **Hand boxes**: `HandBoxFrame` (`hand_box.dart`) draws every hand box (active gold, other glass, no L/R letter: position is the hand) and `HandArrowRow` the arrow under it. Workouts show rep progress; max pull and Playground (`PullHandIndicators`) show each hand's best pull, a dash before the hand pulls, and tapping a box switches hand (blocked mid-pull).

### Copy
Shared copy is in `AppStrings` (`lib/core/constants/app_strings.dart`) and `training_strings.dart` beside it. Feature copy is in `lib/features/<feature>/presentation/<feature>_strings.dart`. No `Text('Words')` literals.

### Motion: pages come alive
A page moves for a moment when it opens, then holds still. All of it lives in `lib/core/widgets/motion/` and the shared widgets use it, so a page built from them gets it for free.
- **Arrival run** (`ArrivalRun`, `arrival.dart`): a page is live for 3 s after its first card builds. Only then do cards arrive, numbers count and charts grow; a scroll, reload or new value later shows at once. Each pushed page has its own run; the main tabs are wrapped in `ArrivalScope` (in `MainNavigationPage`), so a tab comes alive only the first time it shows in an app run. Nothing arrives inside dialogs and sheets (they move in as a whole). Reduce motion turns all of it off (`motionReduced`).
- **Cards arrive**: every `GlassCard` (so `InsightCard`, `ListGroup`, `NoticeCard`) fades in and rises 8 px (its blur strengthens while its fill and content fade, since a backdrop blur under a fading layer loses its backdrop), `AppDurations.stagger` (120 ms) after the card above it. A surface that is a card but not a `GlassCard` wraps itself in `Arrive`.
- **Numbers count up**: `InsightValue`, `LeadValue` and `StatsDurationText` count from zero through `CountUp`, every number in the text at once and in its own format. A hero, value or lead number shown any other way goes through `CountUp` too. A value that is a name, not an amount (a weekday, a time of day, "2nd pull"), passes `countUp: false`.
- **Charts grow in**: `InsightSparkline` draws left to right, `InsightMiniBars`, `InsightColumnBars` and `ShareBar` grow from their baseline. Wrap every other data chart in `ChartReveal` (`Axis.horizontal` for lines, `Axis.vertical` for bars). Never a live chart (the training screen's force line).
- **Loading**: a card or page that loads data shows `InsightPlaceholder` (`.hero()`, `.handBoxes()`, `.chart()`, `.rows()`, `.bars()` for `ShareBar` cards, or custom `PlaceholderText`/`PlaceholderBox` shapes sized from the real text roles), never a spinner, and wraps loading/error/content in `ContentSwap` so the content fades in and the height follows. Spinners are for actions under way (saving, connecting, a button).
- **Press**: a tappable card is `GlassCard(onTap:)` or `InsightCard(onTap:)`; it sinks to 98% while pressed (`PressScale`). Never wrap a card in `TapTarget` or `InkWell` from outside.
- **Moments**: a box that turns gold while shown fades to it; a record (`InsightHandBoxes(glow: true)`) also casts the gold glow. A tag marking a moment pops in with `PopIn`, with one `HapticFeedback.mediumImpact`. Lifting an item to reorder it (`ReorderableListWrapper`) ticks the same way. Live training screens get no haptics: the phone is down while the user hangs.

### Guard
`test/design_system/design_token_guard_test.dart` fails when UI code leaves the system: typed layout numbers, typed radii, `fontSize`, `FontWeight.*`, typed alphas, text faded with an alpha, typed blur/spread/letter spacing, animation durations in milliseconds, spacing tokens used as sizes or radii, hard-coded colours, hand-built `BackdropFilter`/`Dialog`/`AlertDialog` outside `lib/core/widgets/`, `showDialog` outside `lib/core/widgets/`, `ElevatedButton`, bare `GestureDetector`, `Text('literal')`, a spinner in an async `loading:` branch (use `InsightPlaceholder`), files over 600 lines. The rules and their fixes are listed at the top of the test. Nothing is grandfathered: `design_token_baseline.json` is empty. If a finding ever has to be allowed, it is counted per file there; after removing some, regenerate the baseline (command at the top of the test). `app_theme_test.dart` pins the scale's weights and line heights, button heights, the one red and the dark base surface.

### Drag and Drop

**CRITICAL**: Use `ReorderableListWrapper` (not `ReorderableListView` directly) for themed drag feedback.

```dart
// ✅ Use ReorderableListWrapper
import '../../../../core/widgets/reorderable_list_wrapper.dart';

ReorderableListWrapper<MyEntity>(
  items: myItems,
  itemBuilder: (context, item, index) => MyCard(key: ValueKey(item.id), ...),
  onReorder: (oldIndex, newIndex) { /* ... */ },
)
```

## Mobile Responsiveness Rules

```dart
MobileAlignmentUtils.chartBottomPaddingForBaseline(context) // Chart zero line level with bottom bar buttons
```
Spacing, radii and icons do not scale with the screen; text scales by itself (see Typography). `ResponsiveUtils` only answers which layout to use (`isMobile`, `isTablet`, `responsiveLayout`).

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
- Run verification after each fix: `/mnt/c/Windows/System32/cmd.exe /c "flutter analyze"` and `/mnt/c/Windows/System32/cmd.exe /c "dart run build_runner build"`

### Clean Architecture Compliance
- **NO direct infrastructure access** in presentation layer (no `Supabase.instance` in widgets)
- **NO business logic** in widgets - use controllers and use cases
- **NO API calls** directly in `build()` methods
- **NO hardcoded values** - use theme tokens and configuration
- **NO `ref.read()`** in build methods - use `ref.watch()` for reactive updates
- **ALWAYS use `copyWith()`** for state mutations on Freezed entities

### Theme System Compliance
- **NO hardcoded colors** - use `colorScheme` roles or `AppColors` (see Theme System Rules)
- **NO hardcoded fonts or sizes** - use `Theme.of(context).textTheme.*` roles
- **NO direct GoogleFonts calls** - Montserrat comes from the theme
- **NO typed layout numbers** - use the grid tokens

### Architectural Audit Strategy
- **Systematic scanning**: Find ONE violation at a time before moving to next
- **Priority focus**: Files with >600 lines for immediate refactoring
- **Provide specifics**: Include exact file paths and line numbers for violations
- **Commit standards**: Clear commit messages with grouped related changes

## File Structure Rules
- **Ignore**: `/lib/widgets/` and `/lib/models/` (legacy todo feature being removed)
- **Focus**: Clean architecture compliance in `/lib/features/*/presentation/`

## Navigation & Background Architecture

**CRITICAL**: Pages must use `backgroundColor: Colors.transparent` and NO custom background containers.

- `MainNavigationPage` provides global gradient background
- Custom page backgrounds cause colored areas behind bottom navigation bar
- Always follow home page pattern: `Scaffold(backgroundColor: Colors.transparent, body: SafeArea(...))`
- Pages pushed on top of `MainNavigationPage` (training setup, save pages, device list, analytics detail pages) have nothing behind them, so they paint `AppColors.backgroundGradient` themselves.

### Unified Bottom Bar System
**CRITICAL**: All bottom buttons use `UnifiedBottomBar` for consistent positioning.

- **Single source of truth**: `/lib/core/widgets/unified_bottom_bar.dart`
- **Factory patterns**: `UnifiedBottomBar.backOnly()`, `backAndAdd()`, `backAndSave()`, `backAndSkip()` (pass `skipLabel` for a labelled pill), `backAndAction()` (back plus one labelled pill, e.g. "Finish" on max pull), `backAndDelete()`, `saveOrDiscard()`
- **Tab switch**: `TabFadeThrough` fades the main tabs through (300 ms, instant with reduce motion). Pages pushed on top keep the platform's own transition.
- **Main navigation**: `CustomBottomNavigation` is Home (circle), Train (centre pill, `AppTab.train` → `TrainingPage`, the workout list with Playground and Benchmarks pills and a "+" for a new workout) and Analytics (circle). Profile has no bar item: the Home header avatar opens `AppTab.profile`.
- **Geometry**: `BottomBarGeometry` (`lib/core/theme/bottom_bar_geometry.dart`) is the only source of the bar's size and position. The main navigation bar, `UnifiedBottomBar`, content clearance under the bar (`contentClearance`) and the training chart baseline all read it; `test/design_system/bottom_bar_alignment_test.dart` pins the bars to it.
- **Usage**: Place directly in Stack - `Stack([SafeArea(child: content), UnifiedBottomBar.backOnly()])`
- **NO wrappers**: Direct usage only, all legacy button widgets removed for consistency

### Training Page Titles
Use `TrainingTitleOverlayWidget` (icon optional) as a child of the page `Stack`, so every training mode puts its title in the same place

#### Chart Content Alignment
When overlaying titles on charts, ensure proper positioning alignment with bottom buttons.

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

## Device Link During Training

A running session never trusts a silent device or blocks the screen when it drops:
- **Which device**: a session starts only with exactly one device connected (`TrainingDeviceChoice.trainingDevice` throws `SeveralDevicesConnected` otherwise). After that, pause, loss, return and resume go by the session's own device, `TrainingLinkController.sessionDeviceId`, never `connectedDevices.first`.
- **Watching**: `TrainingStreamMonitor` (owned by `TrainingModeController`) checks the stream. No reading for 0.5 s is "no data": holds stop counting and the readout dims. 3 s is a dead stream: the device is disconnected.
- **Reconnecting**: `TrainingLinkController` keeps the session's device connected. A drop is reconnected once automatically (no browser device list); if that fails the status is `lost` and the user gets a one-tap Reconnect. Pages resume their session when the device is back. Pages only react to the device list, so Reconnect first drops a silent device that is still listed as connected; otherwise nothing would pause or resume.
- **Showing it**: every live training page puts `TrainingLinkBanner` in its `Stack` (above the bottom bar). It also tells the user once when the screen can't be kept on. A lost device never opens a pairing dialog by itself; the banner's Find device button opens one only when tapped.
- **Before the workout**: the pre-training tare dialog streams but has no banner, so a drop there closes it and stops the stream; the user starts again.
- **One at a time**: start, stop, pause and resume run through one `SerialTaskQueue` in `TrainingModeController`, so a stop waits for a resume under way. Pause and resume return a `TrainingStatePatch` applied to the live state, never a copy taken before their awaits.
- **Pulling**: whether the user is pulling (hand switch, leaving) is `isPulling` (`training_pull_check.dart`); a stale reading never counts.
- **Rep times**: a rep's duration and time above target are measured from when its readings arrived (`getRepPullSeconds`, `getTimeAboveTarget`, monotonic clock, stalls over 0.5 s left out), never sample count / 60: the sensor's real rate differs.
- **Rep outcome**: a structured rep ends only through `finishRep`, which takes its outcome from `decideRepOutcome` (`rep_outcome.dart`) and cancels the rep's timers; a rest ends only through `endRest`.
- **Resuming**: a resume waits for a pause still under way. It throws `TrainingPauseExpired` (end the session, show `showSessionTimedOutDialog`); any other failure (`TrainingStreamRestartFailed`, nothing paused) has disconnected the device, so wait for it to come back.

## Stored Times

Times are text in the local database, in two conventions that builds already in use keep writing. Read them through `StoredTime` (`lib/core/utils/stored_time.dart`), never bare `DateTime.parse`.

- **Max pull** (`maxpull_sessions`): UTC instants. Read with `StoredTime.parseUtcInstant`, write filters with `StoredTime.formatUtcInstant`, compare in SQL with `datetime(created_at)` (stored forms differ, so text comparison is wrong).
- **Structured training** (`training_session`, `training_breakdown`): device wall-clock time; the server adds a false `Z`. Read with `StoredTime.parseWallClock`. Do not switch saving to UTC while old builds are still in use: the two kinds of rows could not be told apart.
- Group by local day in Dart, not SQL `DATE()`/`'localtime'` (UTC in the browser build).

## Sync and Account Data

- **First sync**: before PowerSync's first sync an empty read means "not downloaded yet" (`LocalSyncStatus.notSyncedYet`). Providers that can return it watch `firstSyncProvider`, and controllers loaded by an explicit call use `reloadAfterFirstSync`, so they load again once the data arrives. Empty and error states wrap themselves in `FirstSyncGate` (`lib/core/widgets/first_sync_notice.dart`): it shows "Downloading your sessions" until the first sync, for an empty list or a `LocalSyncStatus.notSyncedYet` error only; any other error shows at once.
- **Whose data**: the local database belongs to the user whose rows it holds. `prepareLocalDatabaseFor` (`lib/powersync.dart`) clears another account's data before syncing, and refuses while that account has unsent changes.
- **Uploads**: `uploadData` uploads only with the row owner's session (otherwise it throws and PowerSync retries). Changes the server refuses for good are reported on `uploadDiscards` and shown to the user; only those (and later changes to the same row) are dropped, the rest of the transaction still uploads.
- **Max pull lists**: list queries in `MaxPullSessionLocalDataSource` leave out the force samples, so their sessions carry no `temporalDataBlob`. Anything that needs the samples (chart, export) reads the session by id.
- **User-scoped controllers** (keepAlive, watching `currentUserIdProvider`) check a `UserScope` token after each await, so a load for the previous user can't write into the next user's state.

## Bluetooth Errors

Map exceptions to `DeviceFailure` codes in `ble_error_classifier.dart`, by exception type and code (e.g. `FbpErrorCode.timeout`), never by message text.

## Workout Editor

`TrainingConfigurationPage` holds the sets; `TrainingConfigurationRepActions` (mixin) handles reps, select mode and bulk edits; every change goes through `TrainingConfigurationEditorService`.
- **Adding reps**: `RepetitionSheet.add` opens on `NextRepStart` (the other hand, the workout's last hold, target and rest) and builds a `RepetitionRun` (reps in a `RepOrder`: one hand only, switching each rep, or one hand then the other; rests between). The count is reps per hand (`repsPerHand`: "Left, then right" with 1 is L R, with 3 is L L L R R R); the sheet opens on one hand, one rep. The count row sits last, just above the button, so the rows it reveals appear above it and its + never moves. In kg mode each hand has its own target; a % target is of each hand's max, so one wheel serves both.
- **Editing several**: `BulkEditSheet` returns a `RepetitionEdit`; only a wheel the user moves changes anything, mixed values show "Mixed", and the change offers Undo.
- **No made-up targets**: a wheel's starting place is never saved as a target; a rep with no target gets one only when the user moves the wheel.
- **Sheets in a Cupertino popup** wrap their content in `Material(type: MaterialType.transparency)`: chips, buttons and switches need a Material.

## Session Export

`SessionExportButton` (analytics) exports a max pull or training session as CSV. Delivery goes through `lib/core/platform/file_export.dart`: share sheet on Android/iOS (`share_plus`), Web Share on touch browsers, a download otherwise.

## Training Insights

Cards that compare sessions (session overview, Home, Analytics trends) share these pieces; reuse them for new insights:
- **Data**: `TrainingHistoryRepository` (`lib/features/analytics/data/`) reads sessions and reps without force-sample blobs. A row that can't be read is counted (`SessionsRead`, `BreakdownsRead`) and the card says so; it never fails the other sessions. Rows are parsed by `training_session_row_parser.dart`.
- **Maths**: `SessionPerformanceCalculator` turns a session and its reps into per-hand and per-set results. `RepHandResolver` maps a recorded rep to its planned rep and hand (`rep_index` is 1-based and counts rests) and throws on a mismatch.
- **Rep counts**: "reps" a user reads are work reps only (`SetEntity.workRepCount`); rests are counted separately.
- **Same workout**: match on `TrainingProfileSnapshot.profileId` plus the saved device, never on the workout name.
- **Look**: `lib/core/widgets/insight_widgets.dart` (`InsightCard`, `InsightHandBoxes` where the left box is the left hand, `InsightSparkline`, `InsightMiniBars`, `InsightText`) and `data_rows.dart` (`LeadValue`, `ShareBar`, `LabelledDivider`).
- **Nothing to say, no card**: Home hides a card with no signal (`_hasSomethingToShow` in `home_page.dart`); it keeps its place in the saved order. Never fill a card with an "all fine" line, and never show a pop-up whose choices change nothing.
- **Copy**: `SessionInsightStrings`, `MaxPullInsightStrings`, `TrendInsightStrings` in `lib/core/constants/training_strings.dart`.

## Your Numbers (all-time stats)

`lib/features/stats/`: the "Your numbers" page (`YourNumbersPage`), opened from the Profile row (Training group) and the Home `all_time` card (`AllTimeCard(teaser: true)`). Everything comes from stored data; no schema or firmware change.
- **Inputs**: `trainingRunsProvider` (every session with its reps and `SessionPerformanceEntity`; a session whose reps don't match its plan is counted as unreadable, never guessed) and `statsMaxPullTestsProvider` (tests without samples).
- **Services**: `LifetimeStatsService` (time under load, reps per hand, load), `RecordsService`, `BestTimesService` (a test is compared with the mean of its own edge's tests, so edges never mix), `SessionHabitsService` (rests and length against the plan, pull order).
- **Pull order** decodes every max pull test's samples (`PullOrderExtractor`, cached in `StatsRepository`), so only the page watches `pullOrderStatProvider`, never Home or Profile.
- **Too little data**: each service returns null below its minimum (e.g. two slots of two tests, three hands, two records) and the page leaves that card out with one "More numbers appear as you train." line.
- **Labelled columns** (time of day, weekdays): `InsightColumnBars` (`lib/core/widgets/insight_column_bars.dart`), highlight in gold.

## System UI Configuration

**CRITICAL**: App uses immersive sticky mode (configured in main.dart). Android navigation bar auto-hides.

**NEVER** add `SystemChrome.setSystemUIOverlayStyle` in individual pages - system UI is app-wide.

## Common Issues
- **`Positioned` outermost**: a widget placed in a `Stack` that returns `Positioned` must return it as its outermost widget. Wrapped in anything else (an `AnimatedOpacity`), a debug build only logs "Incorrect use of ParentDataWidget" but a release build throws and shows Flutter's grey error box over the screen. Tests see it as an exception (`training_display_widget_test.dart`).
- **No animated gradient borders**: `GradientBoxBorder` can't be interpolated (`BoxBorder.lerp` throws), so it never goes in the decoration of an `AnimatedContainer` (or any decoration tween): every rebuild throws, and a release build draws the grey error box. Put the border on a plain `Container` and animate only the fill inside it (the rest box in `structured_training_display_widget.dart`). A debug test that builds once won't catch it: pump a second state (`structured_readout_states_test.dart`).
- **Code Generation**: Run build_runner after modifying annotated classes
- **BLE Permissions**: Ensure proper permission handling for device connectivity  
- **State Persistence**: Use SharedPreferences through proper service layer abstraction