# obers_ui — AI Integration Reference

> **Version:** Synced with codebase as of 2026-03-29 (includes Shop, Admin & new UI elements). Charts package and additional widgets added 2026-07-02.
> **Single import:** `import 'package:obers_ui/obers_ui.dart';` (charts: `import 'package:obers_ui_charts/obers_ui_charts.dart';`, auto-forms: `import 'package:obers_ui_autoforms/obers_ui_autoforms.dart';`)
> **Zero Material dependency** — do NOT use MaterialApp, Scaffold, AppBar, or any Material/Cupertino widgets.
> **Human docs:** The full documentation site lives in `doc/documentation` (MkDocs). It groups every widget, chart, and module by function, with source-verified examples. Keep both this file and that site in sync when widgets change.

---

## How to Use This Document

You are a coding AI implementing a Flutter application using the **obers_ui** library. This document is your single source of truth.

**Rules:**
1. **Always prefer an existing obers_ui widget** over building your own. Search this document by tag or use case before writing custom code.
2. **Check the tier** — use the highest-tier widget that fits. Modules > Composites > Components > Primitives.
3. **Never use Material/Cupertino widgets.** Use `OiApp` instead of `MaterialApp`, `OiButton` instead of `ElevatedButton`, `OiTextInput` instead of `TextField`, etc.
4. **All colors from theme.** Never hardcode colors. Use `context.colors.primary.base`, `context.spacing.md`, etc.
5. **All text via OiLabel.** Never use raw `Text()` widget. Use `OiLabel.body('...')`, `OiLabel.h1('...')`, etc.
6. **All layouts via Oi primitives.** Use `OiRow`, `OiColumn`, `OiGrid`, `OiPage`, `OiSection` instead of `Row`, `Column`, `GridView`.
7. **Accessibility is mandatory.** Every interactive element needs a `semanticLabel` or `label` parameter.
8. **Widgets marked [PLANNED] do NOT exist yet.** Never attempt to use them.

---

## Quick Start

```dart
import 'package:obers_ui/obers_ui.dart';

void main() {
  runApp(
    OiApp(
      theme: OiThemeData.fromBrand(color: Color(0xFF8B6914)),
      home: OiPage(
        breakpoint: OiBreakpoint.compact,
        children: [
          OiLabel.h1('Hello, ObersUI'),
          OiButton.primary(
            label: 'Get Started',
            onTap: () {},
          ),
        ],
      ),
    ),
  );
}
```

### With Router

```dart
OiApp.router(
  routerConfig: myGoRouter,
  theme: OiThemeData.light(),
  darkTheme: OiThemeData.dark(),
  themeMode: OiThemeMode.system,
)
```

---

## Architecture

### 4-Tier Composition Hierarchy

```
Tier 0: Foundation    — Theme, OiApp, overlays, responsive, accessibility, persistence
Tier 1: Primitives    — Low-level building blocks (OiLabel, OiSurface, OiTappable, OiGrid, ...)
Tier 2: Components    — Reusable UI elements (OiButton, OiTextInput, OiCard, OiDialog, ...)
Tier 3: Composites    — Multi-component patterns (OiTable, OiForm, OiSidebar, OiCalendar, ...)
Tier 4: Modules       — Full-feature screens (OiListView, OiKanban, OiChat, OiFileExplorer, ...)
```

**Rule:** Each tier only imports from the tier below. Never skip tiers in composition.

### File Structure

```
lib/
  obers_ui.dart              <- Single barrel export (use this)
  src/
    foundation/              <- Tier 0
    primitives/              <- Tier 1
    components/              <- Tier 2
    composites/              <- Tier 3
    modules/                 <- Tier 4
    models/                  <- Data classes
    tools/                   <- Dev tools
    utils/                   <- Helpers

packages/
  obers_ui_charts/           <- Charts package (30+ chart types) — see "obers_ui_charts" section
  obers_ui_autoforms/        <- Auto-form package — see "obers_ui_autoforms" section
```

---

## Theme System

### Creating Themes

```dart
// Level 1: Just works
OiThemeData.light()
OiThemeData.dark()

// Level 2: Brand it (generates full palette from one color)
OiThemeData.fromBrand(color: Color(0xFF8B6914))
OiThemeData.fromBrand(color: Color(0xFF8B6914), brightness: Brightness.dark)
// colors.textOnPrimary follows the brand colour: dark text on a light brand.

// Level 3: Full control
OiThemeData.light().copyWith(
  colors: OiColorScheme.light().copyWith(
    primary: OiColorSwatch(base: myColor, light: ..., dark: ..., muted: ..., foreground: ...),
  ),
  textTheme: OiTextTheme.standard(fontFamily: 'Inter'),
)
```

### OiThemeData Properties

| Property | Type | Description |
|---|---|---|
| `brightness` | `Brightness` | Light or dark mode |
| `colors` | `OiColorScheme` | All color tokens |
| `textTheme` | `OiTextTheme` | Typography styles |
| `spacing` | `OiSpacingScale` | Spacing tokens |
| `radius` | `OiRadiusScale` | Border radius tokens |
| `shadows` | `OiShadowScale` | Elevation shadows |
| `animations` | `OiAnimationConfig` | Duration/curve settings |
| `effects` | `OiEffectsTheme` | Hover/focus/active states |
| `decoration` | `OiDecorationTheme` | Border/gradient styles |
| `components` | `OiComponentThemes` | Per-widget theme overrides |
| `fontFamily` | `String?` | Custom font family |
| `monoFontFamily` | `String?` | Monospace font family |
| `performanceConfig` | `OiPerformanceConfig` | Performance tuning |

Factory params: `fontFamily`, `monoFontFamily`, `radiusPreference` (sharp/medium/rounded), `components`, `performanceConfig`, `breakpoints`.

### Accessing Theme in Code

```dart
// Via context extensions
final colors = context.colors;       // OiColorScheme
final spacing = context.spacing;     // OiSpacingScale
final radius = context.radius;       // OiRadiusScale
final components = context.components; // OiComponentThemes

// Full theme
final theme = OiTheme.of(context);
```

### Overriding the Theme for a Subtree — OiThemeScope

Wrap any subtree in `OiThemeScope` to give it a different `OiThemeData`. Everything below reads the new theme; the rest of the app is unchanged.

```dart
OiThemeScope(
  data: OiThemeData.dark(),
  child: mySidebar, // dark, even in a light app
)
```

### Color System — OiColorScheme

**6 Semantic Swatches** (each is an `OiColorSwatch` with `.base`, `.light`, `.dark`, `.muted`, `.foreground`):

| Swatch | Default (Light) | Usage |
|---|---|---|
| `primary` | Blue #2563EB | Brand/main actions, links, active states |
| `accent` | Teal #0D9488 | Secondary emphasis, highlights |
| `success` | Green #16A34A | Positive states, confirmations |
| `warning` | Amber #D97706 | Caution, attention needed |
| `error` | Red #DC2626 | Errors, destructive actions |
| `info` | Sky Blue #0284C7 | Informational, neutral feedback |

**Surface & Text Colors:**

| Token | Usage |
|---|---|
| `background` | Page background |
| `surface` | Card/container background |
| `surfaceHover` | Surface on hover |
| `surfaceActive` | Surface on press |
| `surfaceSubtle` | Subtle background (alternating rows, etc.) |
| `overlay` | Modal/dialog backdrop |
| `text` | Primary text |
| `textSubtle` | Secondary text |
| `textMuted` | Disabled/placeholder text |
| `textInverse` | Text on dark backgrounds |
| `textOnPrimary` | Text on primary color |
| `border` | Default borders |
| `borderSubtle` | Subtle borders |
| `borderFocus` | Focus ring color |
| `borderError` | Error state border |
| `glassBackground` | Frosted glass effect |
| `glassBorder` | Frosted glass border |
| `chart` | `List<Color>` for data viz |

**Opt-in perceptual color arithmetic:** `OiOklab` and `OiOklch` are immutable
numeric D65 colors; `OiColorMix.oklab`, `.oklch`, and `.srgb` use CSS percentage
and premultiplied-alpha semantics. `OiHueInterpolation` selects the circular hue
arc. `OiOklch.hue == null` means missing hue; an authored numeric hue is retained
even at zero chroma. `toColor()` returns unclipped extended sRGB;
`toSrgbClipped()` explicitly clips channels, not perceptual gamut mapping.
`OiOklab.toXyzD65()`, `.relativeLuminance`, and `.scaleLuminance(factor)` support
uncomposited XYZ arithmetic. These helpers do not change `OiColorSwatch.from`
HSL derivation, `OiThemeData.fromBrand`, or any existing theme defaults. See
[Color System](doc/documentation/docs/theming/color-system.md#perceptual-color-arithmetic).

**Opt-in explicit semantic groups:** `OiThemeData.semanticColors` accepts an
immutable `OiSemanticColors`; `resolvedSemanticColors` uses
`OiLegacySemanticColors.fromScheme(colors)` when absent. Existing widgets still
use legacy colors. Surface/ink/role/rail/chart groups have const constructors,
copy/equality/lerp and explicit optional-field clear flags; `OiColorRamp` and chart
views retain no mutable list aliases. `overlaySurface` is not the legacy scrim.
`OiBrandPalette.derive(primary:, secondary:, highlight:, brightness:, tint:)`
uses typed OKLCH and raw XYZ/OKLab arithmetic; `applyTo(base)` replaces only
source-derived roles, retaining info foreground/ink, secondary/highlight
interactions, chart4–6 and divergent negative. This pure generic engine is
separate from legacy HSL factories and hand-tuned presets. Semantic lerp uses
raw premultiplied sRGB; absent optional endpoints are carried. See
[Explicit semantic groups](doc/documentation/docs/theming/color-system.md#explicit-semantic-groups-and-generic-branding).

### Typography — OiTextTheme

14 text style variants, used via `OiLabel`:

| Variant | Constructor | Typical Use |
|---|---|---|
| `display` | `OiLabel.display()` | Hero sections, landing pages |
| `h1` | `OiLabel.h1()` | Page titles |
| `h2` | `OiLabel.h2()` | Section titles |
| `h3` | `OiLabel.h3()` | Subsection titles |
| `h4` | `OiLabel.h4()` | Card titles, group headers |
| `body` | `OiLabel.body()` | Default body text |
| `bodyStrong` | `OiLabel.bodyStrong()` | Emphasized body text |
| `small` | `OiLabel.small()` | Secondary info, captions |
| `smallStrong` | `OiLabel.smallStrong()` | Emphasized small text |
| `tiny` | `OiLabel.tiny()` | Timestamps, footnotes |
| `caption` | `OiLabel.caption()` | Image captions, form hints |
| `code` | `OiLabel.code()` | Code snippets, monospace |
| `overline` | `OiLabel.overline()` | Category labels, section markers |
| `link` | `OiLabel.link()` | Hyperlink-styled text |

### Spacing — OiSpacingScale

| Token | Value | Usage |
|---|---|---|
| `xs` | 4dp | Tight gaps, icon spacing |
| `sm` | 8dp | Form field gaps, button padding |
| `md` | 16dp | Section gaps, card padding |
| `lg` | 24dp | Major section gaps |
| `xl` | 32dp | Page sections |
| `xxl` | 48dp | Hero spacing |

### Quick-Access Constants (context-free)

Top-level `const` values for fast layout without `BuildContext`. The number is the dp value.

| Family | Constants | Example |
|---|---|---|
| Sizes (`double`) | `s0`..`s128` | `Container(width: s64)` |
| Vertical gaps | `gapH0`..`gapH64` | `gapH16` between column children |
| Horizontal gaps | `gapW0`..`gapW64` | `gapW8` between row children |
| Padding (all) | `pad4`..`pad48` | `Padding(padding: pad16, child: ...)` |
| Padding (horizontal) | `padX4`..`padX32` | `Padding(padding: padX24, child: ...)` |
| Padding (vertical) | `padY4`..`padY32` | `Padding(padding: padY16, child: ...)` |
| Shrink | `shrink` | Zero-size `SizedBox` |

Mapping: `s4`=xs, `s8`=sm, `s16`=md, `s24`=lg, `s32`=xl, `s48`=xxl.

Use `context.spacing.*` for theme-aware spacing; use these constants for fixed layout.

tags: `spacing`, `gap`, `padding`, `sizes`, `constants`, `layout`

### Radius — OiRadiusScale

Controlled by `OiRadiusPreference`: `sharp`, `medium` (default), `rounded`.

| Token | Sharp | Medium | Rounded |
|---|---|---|---|
| `xs` | 0 | 4 | 8 |
| `sm` | 0 | 8 | 12 |
| `md` | 2 | 12 | 16 |
| `lg` | 4 | 16 | 24 |
| `xl` | 4 | 20 | 32 |
| `full` | 999 | 999 | 999 |

### Component Themes — OiComponentThemes

Per-widget visual overrides (all nullable, all have `copyWith`):

| Field | Type | Controls |
|---|---|---|
| `button` | `OiButtonThemeData` | borderRadius |
| `textInput` | `OiTextInputThemeData` | Input field styling |
| `select` | `OiSelectThemeData` | Dropdown styling |
| `card` | `OiCardThemeData` | Card appearance |
| `dialog` | `OiDialogThemeData` | Dialog styling |
| `toast` | `OiToastThemeData` | Toast appearance |
| `tooltip` | `OiTooltipThemeData` | Tooltip styling |
| `table` | `OiTableThemeData` | Table appearance |
| `tabs` | `OiTabsThemeData` | Tab bar styling |
| `badge` | `OiBadgeThemeData` | Badge appearance |
| `checkbox` | `OiCheckboxThemeData` | Checkbox styling |
| `switchTheme` | `OiSwitchThemeData` | Switch styling |
| `sheet` | `OiSheetThemeData` | Sheet appearance |
| `avatar` | `OiAvatarThemeData` | Avatar styling |
| `progress` | `OiProgressThemeData` | Progress bar styling |
| `sidebar` | `OiSidebarThemeData` | Sidebar appearance |
| `fileExplorer` | `OiFileExplorerThemeData` | File explorer styling |
| `fieldDisplay` | `OiFieldDisplayThemeData` | Field display styling |
| `dialogShell` | `OiDialogShellThemeData` | Dialog shell styling |
| `refreshIndicator` | `OiRefreshIndicatorThemeData` | Refresh indicator styling |
| `navigationRail` | `OiNavigationRailThemeData` | Navigation rail styling |
| `sliverHeader` | `OiSliverHeaderThemeData` | Sliver header styling |
| `formSelect` | `OiFormSelectThemeData` | Form select styling |
| `switchTile` | `OiSwitchTileThemeData` | Switch tile styling |
| `segmentedControl` | `OiSegmentedControlThemeData` | Segmented control styling |
| `tabView` | `OiTabViewThemeData` | Tab view styling |
| `reorderableList` | `OiReorderableListThemeData` | Reorderable list styling |
| `datePickerField` | `OiDatePickerFieldThemeData` | Date picker field styling |
| `dataGrid` | `OiDataGridThemeData` | Data grid styling |

### Density — OiDensity

```dart
OiApp(
  density: OiDensity.comfortable,  // Touch-friendly (default)
  // OiDensity.compact             // Desktop-optimized
  // OiDensity.dense               // Data-heavy views
)
```

Access: `OiDensityScope.of(context)`

### Dark Mode

```dart
OiApp(
  theme: OiThemeData.light(),
  darkTheme: OiThemeData.dark(),
  themeMode: OiThemeMode.system,  // .light | .dark | .system
)
```

---

## Foundation Services

### OiApp
**Tags:** `app`, `root`, `setup`, `theme`, `entry-point`

Root widget replacing `MaterialApp`. Injects theme, overlays, undo stack, accessibility, platform info, density, shortcuts, tour scope, settings. Also injects `HeroController` (via `HeroControllerScope` for router, `navigatorObservers` for non-router), `AnnotatedRegion<SystemUiOverlayStyle>` for status-bar styling, and `ScrollConfiguration` with `OiScrollBehavior` to strip Material overscroll glow.

**System motion:** Live OS reduced-motion preference zeroes the resolved theme's four animation durations while retaining its page transition kind and entry/exit curves. Clearing the preference restores the selected authored configuration; an authored reduced-motion choice is not cleared. Performance and other theme groups remain unchanged. Individual animation consumers must still honor the motion policy.

**Key Parameters:**
- `home` (Widget, required) — Root widget for basic navigation
- `routerConfig` (RouterConfig, required for `.router()`) — For go_router / auto_route
- `theme` (OiThemeData?) — Light theme
- `darkTheme` (OiThemeData?) — Dark theme
- `themeMode` (OiThemeMode, default: system)
- `density` (OiDensity?)
- `settingsDriver` (OiSettingsDriver?) — Persistence backend
- `undoStackMaxHistory` (int, default: 50)
- `locale` (Locale?)
- `localizationsDelegates` (Iterable?)
- `supportedLocales` (Iterable, default: `[Locale('en', 'US')]`)
- `title` (String, default: '')
- `debugShowCheckedModeBanner` (bool, default: true)

### OiOverlays
**Tags:** `overlay`, `dialog`, `toast`, `sheet`, `popup`, `notification`

Singleton managing all overlays in a z-ordered stack.

**Z-Order Levels:** `base` < `dropdown` < `tooltip` < `panel` < `dialog` < `toast` < `critical`

**Static Methods:**
```dart
OiOverlays.of(context).show(label: '...', builder: (_) => widget, zOrder: ...);
// Returns OiOverlayHandle with .dismiss() and .isDismissed
```

Prefer the widget-specific static methods: `OiDialog.show()`, `OiToast.show()`, `OiSheet.show()`.
For `Future<T?>` semantics, use `showOiDialog<T>()`, `OiDialog.showAsync<T>()`, or `OiSheet.showAsync<T>()`.

### OiResponsive & Breakpoints
**Tags:** `responsive`, `breakpoint`, `adaptive`, `mobile`, `desktop`, `tablet`

**5 Standard Breakpoints:**

| Name | Min Width | Typical Device |
|---|---|---|
| `compact` | 0px | Phone portrait |
| `medium` | 600px | Phone landscape / small tablet |
| `expanded` | 840px | Tablet / small desktop |
| `large` | 1200px | Desktop |
| `extraLarge` | 1600px | Wide desktop |

**OiResponsive<T>** — Holds per-breakpoint values:
```dart
OiResponsive<int>(2)                              // Static value
OiResponsive<int>.responsive({compact: 1, expanded: 2, large: 3}) // Per-breakpoint
```

**Context Extensions:**
```dart
context.isCompact   // bool
context.isMedium
context.isExpanded  // etc.
```
The five tier getters are ranges of the active breakpoint's `minWidth` (compact 0–599, medium 600–839, expanded 840–1199, large 1200–1599, extraLarge 1600+), so exactly one is true at any width, also on scales with extra breakpoints such as `OiBreakpointScale.extended()`.

A breakpoint map without a value for the smallest breakpoint (`{OiBreakpoint.medium: 2}.responsive`) resolves smaller breakpoints to the nearest larger value; pass `defaultValue` to choose another base.

### OiPlatform & OiInputModality
**Tags:** `platform`, `ios`, `android`, `web`, `desktop`, `touch`, `pointer`

Detects platform (iOS/Android/macOS/Windows/Web) and input modality (touch vs pointer) independently of screen size.

- `OiPlatform.of(context)` — the whole `OiPlatformData`; rebuilds on every change, including each frame of the keyboard animation
- `OiPlatform.inputModalityOf(context)` / `context.inputModality` — rebuilds only when the modality changes
- `OiPlatform.platformOf(context)`, `OiPlatform.keyboardHeightOf(context)` — the other aspects
- Initial modality: touch on Android, iOS and Fuchsia, pointer on desktop, the `hover` media query on web; the first pointer event of the other kind switches it
- In widget tests `flutter test` reports Android, so apps start in touch mode; set `OiInputModalityDetector.debugInitialModalityOverride = OiInputModality.pointer` in `flutter_test_config.dart` to test desktop layouts

### OiAccessibility
**Tags:** `a11y`, `accessibility`, `screen-reader`, `reduced-motion`

- `OiA11y.announce(context, 'message')` — Screen reader announcement
- All components enforce 48dp minimum touch targets on touch devices
- Respects system `prefers-reduced-motion` setting

### OiOptimisticAction
**Tags:** `optimistic`, `undo`, `rollback`, `async`, `action`, `snackbar`, `utility`

Static utility for optimistic UI updates with undo and automatic rollback.

**Static Methods:**
- `OiOptimisticAction.execute(context, apply:, rollback:, commit:, message:)` — Apply immediately, show undo snackbar, commit or rollback
- `OiOptimisticAction.cancelPending(context)` — Cancel and rollback pending action

**Key Parameters (execute):**
- `apply` (VoidCallback, required) — Optimistic change
- `rollback` (VoidCallback, required) — Undo function
- `commit` (Future\<void\> Function(), required) — Real async operation
- `message` (String, required) — Snackbar message
- `undoDuration` (Duration, default: 5s) — Undo window
- `errorMessage` (String?) — Error toast on commit failure

Anything `commit` throws (an `Exception` or an `Error`) rolls back and completes the returned future with `false`. One action can be pending per `OiApp`.

**Use When:** Delete, archive, move, mark-as-read, status changes — any async mutation with undo.
**Avoid When:** Operations requiring confirmation — use `OiDialog.confirm()`. Irreversible ops.
**Combine With:** `OiSnackBar`, `OiToast`, `OiListView`, `OiTable`, `OiActionBar`

---

### OiUndoStack
**Tags:** `undo`, `redo`, `history`, `ctrl-z`

Global undo/redo with Ctrl+Z / Ctrl+Shift+Z (also Cmd on macOS, and Ctrl+Y for redo). In a focused text field the keys undo and redo the typing instead. Max history configurable via `OiApp.undoStackMaxHistory`.

### OiShortcutScope
**Tags:** `keyboard`, `shortcut`, `hotkey`

Register keyboard shortcuts scoped to a widget subtree.

`OiApp` registers Ctrl/Cmd+Z (`OiUndoIntent`), Ctrl/Cmd+Shift+Z and Ctrl+Y (`OiRedoIntent`), Ctrl/Cmd+K (`OiCommandBarIntent`) and `?` (`OiHelpIntent`). `OiShortcutScope.of(context)` exposes `commandBarActive` and `helpActive` notifiers: listen to them to show your command bar or help overlay, and set them back to `false` when it closes. `?` is typed as usual in text fields.

### OiTourScope
**Tags:** `tour`, `onboarding`, `spotlight`, `tutorial`

Scope for `OiTour` and `OiSpotlight` guided tours.

### Persistence — OiSettingsDriver
**Tags:** `settings`, `persistence`, `storage`, `preferences`

Abstract interface for persisting widget state (column widths, sort, filters, layout).

**Built-in Drivers:**
- `OiLocalStorageDriver()` — SharedPreferences-based (recommended)
- `OiInMemorySettingsDriver()` — Memory only (testing)

**Usage:**
```dart
OiApp(
  settingsDriver: OiLocalStorageDriver(),
  // All widgets with settingsDriver parameter will auto-persist state
)
```

**Companion Classes:**
- `OiSettingsData` — Settings storage model
- `OiSettingsProvider` — Change notifier
- `OiSettingsMixin` — Convenience mixin

### OiScrollBehavior
**Tags:** `scroll`, `overscroll`, `physics`, `glow`, `foundation`

Custom `ScrollBehavior` that strips Material's Android overscroll glow and picks platform-appropriate physics (bouncing on Apple, clamping elsewhere). Injected automatically by `OiApp` via `ScrollConfiguration` — every scrollable in the tree inherits it.

**Usage:** Automatic — no manual setup needed. If you need to override in a subtree:
```dart
ScrollConfiguration(
  behavior: const OiScrollBehavior(),
  child: myScrollable,
)
```

---

### OiTextSelectionControls

**Tags:** `text-selection`, `handles`, `context-menu`, `clipboard`, `foundation`

Custom `TextSelectionControls` that render selection handles as themed circles with a short stem (using `primary.base` colour) instead of Material/Cupertino handles. The deprecated toolbar API is suppressed — use `buildOiSelectionToolbar` as the `contextMenuBuilder` instead.

**Companion Function:**

- `buildOiSelectionToolbar(context, editableTextState)` — Builds an obers_ui-styled text-selection context menu (Cut/Copy/Paste/Select All). Pass as `contextMenuBuilder` on `EditableText` or `OiRawInput`.

**Usage:**
```dart
EditableText(
  selectionControls: OiTextSelectionControls(),
  contextMenuBuilder: buildOiSelectionToolbar,
  // ...
)
```

**Use When:** Any `EditableText` or custom text input that needs themed handles and context menu.
**Avoid When:** Using `OiTextInput` — it configures these automatically.

---

### OiPageRoute
**Tags:** `route`, `page`, `transition`, `navigation`, `animation`

Non-Material page route with 5 transition types. Drop-in replacement for `MaterialPageRoute` without Material dependency.

**Key Parameters:**
- `builder` (WidgetBuilder, required) — Page content builder
- `transition` (OiPageTransitionType, default: fade) — fade, slideHorizontal, slideVertical, scaleUp, none
- `transitionDuration` (Duration?) — Forward transition duration
- `reverseTransitionDuration` (Duration?) — Reverse transition duration
- `maintainState` (bool, default: true)
- `fullscreenDialog` (bool, default: false)
- `barrierColor` (Color?)
- `barrierDismissible` (bool, default: false)

**Static Methods:**
- `OiPageRoute.of(context:, builder:)` — Reads transition defaults from theme (`OiAnimationConfig`)

**Use When:** Programmatic navigation without go_router. Custom page transitions.
**Avoid When:** Using go_router — use `OiTransitionPage` instead.
**Combine With:** `Navigator`, `OiApp`

---

### OiTransitionPage
**Tags:** `route`, `page`, `go-router`, `transition`

Page subclass for go_router with OiPageRoute transitions. Use as `Page` in GoRouter route definitions.

**Key Parameters:**
- `child` (Widget, required) — Page content
- `transition` (OiPageTransitionType, default: fade) — fade, slideHorizontal, slideVertical, scaleUp, none
- `transitionDuration` (Duration?)
- `reverseTransitionDuration` (Duration?)

**Use When:** go_router navigation with custom transitions.
**Combine With:** `GoRouter`, `OiApp.router`

---

### OiPageTransitionType (Enum)
**Tags:** `route`, `transition`, `animation`, `enum`

Page transition animation type.

**Values:** `fade`, `slideHorizontal`, `slideVertical`, `scaleUp`, `none`

**Theme Integration:** `OiAnimationConfig` has `defaultPageTransition`, `pageTransitionDuration`, `pageEntryCurve`, `pageExitCurve`.

---

### OiPiecewiseCurve
**Tags:** `animation`, `curve`, `motion`, `easing`
**Tier:** Foundation

A Flutter `Curve` that linearly interpolates explicit `Offset(input, output)` stops, preserving overshoot. `OiPiecewiseCurve(stops)` snapshots its list and rejects fewer than two stops, nonfinite values, non-increasing/out-of-range inputs, or endpoints other than `(0,0)` and `(1,1)` with `ArgumentError` in release too.

**Use When:** Matching authored finite motion stops exactly.
**Combine With:** APIs accepting `Curve`, such as `CurvedAnimation` or `OiAnimationConfig`.
**Scope:** No CSS parsing, repeated input stops or out-of-domain extrapolation. The consumer controls duration and reduced motion; existing defaults are unchanged.

---

## Widget Catalog

---

### PRIMITIVES — Animation

---

#### OiAnimatedList
**Tags:** `animation`, `list`, `add`, `remove`, `transition`
**Tier:** Primitive

Auto-animates list differences (add/remove/reorder). Wraps Flutter's `AnimatedList` with a cleaner API.

**Use When:** You have a list where items are dynamically added or removed and want smooth transitions.
**Avoid When:** Static lists that don't change. Use regular `OiColumn` or `OiVirtualList` instead.
**Combine With:** `OiListTile`, `OiCard`, `OiSwipeable`

---

#### OiMorph
**Tags:** `animation`, `crossfade`, `morph`, `transition`, `state-change`
**Tier:** Primitive

Crossfade + size morph between two widget states.

**Use When:** Transitioning between two different widgets (e.g., loading -> content, collapsed -> expanded).
**Avoid When:** Simple show/hide — use `OiVisibility` instead.

---

#### OiPulse
**Tags:** `animation`, `pulse`, `attention`, `notification`, `live`, `dot`
**Tier:** Primitive

Pulsing attention indicator. Use for notification dots, live status indicators.

**Use When:** Drawing attention to a badge, unread count, or live status.
**Combine With:** `OiBadge`, `OiAvatar`, `OiLiveRing`

---

#### OiShimmer
**Tags:** `animation`, `loading`, `skeleton`, `placeholder`
**Tier:** Primitive

Loading skeleton shimmer effect. Use during content loading states.

**Use When:** Content is loading and you want to show a placeholder.
**Combine With:** `OiSkeletonGroup` (which orchestrates multiple shimmer placeholders)
**Avoid When:** You have a simple spinner — use `OiProgress` with indeterminate mode.

---

#### OiSpring
**Tags:** `animation`, `spring`, `physics`, `bounce`
**Tier:** Primitive

Spring physics-based animation builder. For natural-feeling motion.

**Use When:** You need physics-based animation (bouncy buttons, pull-to-refresh).
**Avoid When:** Simple fade/slide — use Flutter's built-in `AnimatedContainer`.

---

#### OiStagger
**Tags:** `animation`, `stagger`, `sequence`, `list-entrance`
**Tier:** Primitive

Children animate in sequentially with configurable delay.

**Use When:** List items should appear one by one (page load, search results).
**Combine With:** `OiPage`, `OiColumn`, any list of widgets

---

### PRIMITIVES — Clipboard

---

#### OiCopyButton
**Tags:** `clipboard`, `copy`, `button`
**Tier:** Primitive

Standalone copy button with checkmark animation on success.

**Use When:** Explicit copy action next to a value (API keys, codes, IDs).
**Combine With:** `OiCodeBlock`, `OiFieldDisplay`, `OiMetric`

---

#### OiCopyable
**Tags:** `clipboard`, `copy`, `tap-to-copy`
**Tier:** Primitive

Wraps any widget; copies text to clipboard on tap. Shows toast feedback.

**Use When:** Any text that should be copyable on click.
**Combine With:** `OiLabel`, `OiMetric`

---

#### OiPasteZone
**Tags:** `clipboard`, `paste`, `input`
**Tier:** Primitive

Detects paste events (Ctrl+V on desktop, tap-to-paste on mobile).

**Use When:** Accepting pasted content (codes, URLs, data).

---

### PRIMITIVES — Display

---

#### OiDivider
**Tags:** `divider`, `separator`, `line`, `hr`
**Tier:** Primitive

Separator line (horizontal/vertical). Supports solid/dashed/dotted styles.

**Key Parameters:**
- `axis` (Axis, default: horizontal)
- `thickness` (double, default: 1.0)
- `color` (Color?)
- `style` (OiBorderLineStyle, default: solid) — solid, dashed, dotted
- `spacing` (double, default: 0) — margin on both sides

**Factory Constructors:**
- `.withLabel(String)` — Divider with centered label text
- `.withContent(Widget)` — Divider with centered custom widget

**Use When:** Separating sections of content.
**Avoid When:** Visual grouping — use `OiCard` or `OiSection` instead.

---

#### OiHatch
**Tags:** `hatch`, `pattern`
**Tier:** Primitive

Static, continuous 135-degree decorative bands with optional content above them.

**Key Parameters:**
- `stripeColor` (Color, required) — Explicit ink, including alpha; no theme fallback
- `backgroundColor` (Color, default: transparent)
- `pitch` (double, default: 5) — Finite positive perpendicular repeat distance
- `stripeWidth` (double, default: 1) — Finite thickness from zero through pitch
- `phase` (double, default: 0) — Finite perpendicular translation
- `child` (Widget?) — Caller-owned content and interaction

**Contract:** Geometry is validated in release builds. Painting clips to the box, but the child is not clipped. The primitive adds no intrinsic size, semantics, pointer capture or animation loop; supply constraints and animate phase only when wanted. Subpixel rendering remains backend/precision dependent.

**Use When:** Authored hatch backgrounds or remainder regions.
**Avoid When:** Empty-selection explanation — use the separate, unchanged `OiHatchPlaceholder`. This primitive does not reproduce CSS background-image tile animation by itself.

---

#### OiIcon
**Tags:** `icon`, `glyph`, `symbol`
**Tier:** Primitive

Themed icon with required accessibility label.

**Key Parameters:**
- `icon` (IconData, required) — Use constants from `OiIcons`
- `label` (String, required) — Accessibility label
- `size` (double?)
- `color` (Color?)

**Factory Constructors:**
- `.decorative(icon:)` — For purely decorative icons (no screen reader label)

**Use When:** Any icon display. Always provide a `label` unless truly decorative.
**Avoid When:** Never use raw `Icon()` widget.

---

#### OiLabel
**Tags:** `text`, `typography`, `heading`, `body`, `caption`, `label`
**Tier:** Primitive

Text display with semantic variants. **Use this instead of `Text()` everywhere.**

**Key Parameters (all constructors):**
- First positional: `text` (String, required)
- `maxLines` (int?)
- `overflow` (TextOverflow?)
- `textAlign` (TextAlign?)
- `copyable` (bool, default: false)
- `selectable` (bool, default: false)
- `semanticsLabel` (String?)

**Named Constructors:** `OiLabel.display()`, `.h1()`, `.h2()`, `.h3()`, `.h4()`, `.body()`, `.bodyStrong()`, `.small()`, `.smallStrong()`, `.tiny()`, `.caption()`, `.code()`, `.overline()`, `.link()`, `.copyable()`

**Special Constructors:**
- `.copyable(text)` — Field-value display with built-in copy-to-clipboard. Selectable text with copy button on hover (desktop) or long-press (mobile). Ideal for IDs, API keys, URLs, error codes.

**Use When:** Any text display. Choose the variant matching the semantic level.
**Avoid When:** Never use raw `Text()` — always use `OiLabel`.

---

#### OiSurface
**Tags:** `container`, `card`, `background`, `border`, `glass`, `frosted`, `transparent`, `elevated`
**Tier:** Primitive

Themed container primitive. Renders backgrounds, borders, shadows, halos, glass effects.

**Key Parameters:**
- `color` (Color?)
- `border` (OiBorderStyle?)
- `borderRadius` (BorderRadius?)
- `shadow` (List<BoxShadow>?)
- `insetShadows` (List<OiInsetShadow>?) — Opt-in inner shadows; null/empty preserves the original decoration path
- `padding` (EdgeInsetsGeometry?)
- `halo` (OiHaloStyle?)
- `frosted` (bool, default: false) — Frosted glass blur effect
- `gradient` (OiGradientStyle?)
- `child` (Widget?)

**Named Constructors:**
- `.transparent(child:, borderRadius:)` — Transparent surface providing clipping and hit-test boundary without visual styling. Replaces `Material(color: transparent)`.
- `.elevated(elevation:, child:, borderRadius:)` — Transparent surface with elevation shadow. Adds shadow to a container without background fill.

**Use When:** Custom containers with visual styling. Building new component layouts.
**Avoid When:** Standard card layouts — use `OiCard` instead (it handles title/footer/interaction).

**Inset decoration:** `OiSurfaceDecoration(base: BoxDecoration, insetShadows:)`
is reusable anywhere a Flutter `Decoration` is accepted. Insets are front-to-back
and use explicit Gaussian `blurSigma`; existing outer-shadow order is unchanged.
Only the inset and retained outer-shadow lists are snapshotted. See
[Inner Surface Shadows](doc/documentation/docs/theming/surface-effects.md).

---

### PRIMITIVES — Drag & Drop

---

#### OiDraggable
**Tags:** `drag`, `drag-and-drop`, `draggable`, `move`
**Tier:** Primitive

Initiates drag on long-press (touch) or immediate drag (pointer). Returns typed data on drop.

**Combine With:** `OiDropZone<T>`, `OiDragGhost`

---

#### OiDropZone
**Tags:** `drop`, `drag-and-drop`, `drop-target`, `receive`
**Tier:** Primitive

Receives drops with visual feedback (hovering, canAccept states).

**Combine With:** `OiDraggable`, `OiDropHighlight`

---

#### OiDragGhost
**Tags:** `drag`, `preview`, `ghost`
**Tier:** Primitive

Visual representation during drag (translucent, elevated, slightly rotated).

---

#### OiReorderable
**Tags:** `reorder`, `drag`, `sort`, `list`, `rearrange`
**Tier:** Primitive

Drag-to-reorder list/grid. Keyboard fallback (Space-to-select, arrows-to-move, Enter-to-drop).

**Use When:** User needs to reorder items in a list.
**Combine With:** `OiListTile`, `OiCard`

---

### PRIMITIVES — Gesture

---

#### OiDoubleTap
**Tags:** `gesture`, `double-tap`, `interaction`
**Tier:** Primitive

Double-tap gesture detection.

---

#### OiLongPressMenu
**Tags:** `gesture`, `long-press`, `context-menu`, `mobile`
**Tier:** Primitive

Long-press gesture with optional menu trigger. The menu opens at the press point, is kept inside the screen by `OiFloating`, and uses the theme's surface colour, radius and shadow. A tap outside (or on the child) closes it.

**Combine With:** `OiContextMenu`

---

#### OiPinchZoom
**Tags:** `gesture`, `pinch`, `zoom`, `pan`, `image`
**Tier:** Primitive

Two-finger pinch zoom + pan with min/max zoom bounds.

**Use When:** Zoomable content (images, maps, diagrams).
**Combine With:** `OiImage`, `OiLightbox`

---

#### OiSwipeable
**Tags:** `gesture`, `swipe`, `delete`, `archive`, `action`, `mobile`
**Tier:** Primitive

Swipe actions (left/right reveals action buttons).

**Use When:** List items with swipe-to-delete or swipe-to-archive patterns.
**Combine With:** `OiListTile`, `OiAnimatedList`

---

### PRIMITIVES — Input

---

#### OiRawInput
**Tags:** `input`, `text-editing`, `unstyled`, `primitive`
**Tier:** Primitive

Unstyled text editing wrapper. Used internally by all styled inputs.
Uses Flutter's text-selection gestures for immediate caret placement, word
selection, long press and pointer dragging; keyboard edits retain their latest
selection after a click.

**Use When:** Building a completely custom input widget.
**Avoid When:** Standard text input — use `OiTextInput` instead.

---

### PRIMITIVES — Interaction

---

#### OiFocusTrap
**Tags:** `focus`, `trap`, `modal`, `keyboard`, `accessibility`
**Tier:** Primitive

Keyboard focus confinement for modals/dialogs. Cycles focus within subtree on Tab.

**Use When:** Building custom modal-like widgets. (Built-in overlays like OiDialog already use this.)

---

#### OiTappable
**Tags:** `tap`, `press`, `hover`, `focus`, `interaction`, `clickable`
**Tier:** Primitive

Foundation of every interactive element. Manages tap/long-press/double-tap/hover/focus/active states with automatic effects.

**Key Parameters:**
- `child` (Widget, required)
- `onTap` (VoidCallback?)
- `onDoubleTap` (VoidCallback?)
- `onLongPress` (VoidCallback?)
- `onHover` (ValueChanged<bool>?)
- `onFocusChange` (ValueChanged<bool>?)
- `enabled` (bool, default: true)
- `focusable` (bool, default: true)
- `semanticLabel` (String?) — replaces everything the child announces, nested controls included; for a tappable that wraps other controls put the label on a `Semantics` wrapper instead
- `cursor` (MouseCursor?)
- `role` (OiTappableRole, default: button) — `button`, `checkbox`, `radio`, `toggle`, `tab`, `menuItem`, `none`
- `checked`, `mixed`, `toggled`, `selected`, `expanded`, `inMutuallyExclusiveGroup` (bool?) — semantic state, announced only when set
- `onKeyEvent` (FocusOnKeyEventCallback?) — runs before the built-in Enter/Space activation; return `KeyEventResult.ignored` to let that run (arrows, Home/End, Escape)
- `skipTraversal` (bool, default: false) — Tab passes over it, focus in code still works (roving tab index)

**Semantics:** One node with the role, the enabled state and, while enabled, the tap / long-press actions. A disabled tappable is announced as disabled and offers no action. An enabled tappable without any callback, label or state announces nothing of its own. The `tab` role needs `selected`; the `menuItem` role needs an ancestor with the menu or menu bar role.

**State:** The child keeps its `State` across press, hover, focus, drag and enable/disable.

```dart
OiTappable(
  role: OiTappableRole.checkbox,
  checked: value,
  onTap: () => onChanged(!value),
  child: box,
)
```

**Use When:** Making any widget interactive. All higher-tier interactive widgets use this internally.
**Avoid When:** Standard buttons — use `OiButton`. Standard list items — use `OiListTile`.

---

#### OiTouchTarget
**Tags:** `touch`, `target`, `accessibility`, `minimum-size`
**Tier:** Primitive

Enforces 48dp minimum touch target size on touch devices.

---

### PRIMITIVES — Layout

---

#### OiAspectRatio
**Tags:** `layout`, `aspect-ratio`, `proportional`
**Tier:** Primitive

Maintains aspect ratio for child widget.

---

#### OiColumn
**Tags:** `layout`, `column`, `vertical`, `stack`
**Tier:** Primitive

Enhanced Column with responsive gap and collapse support. **Use instead of `Column`.**

**Key Parameters:**
- `breakpoint` (OiBreakpoint, required)
- `children` (List<Widget>, required)
- `gap` (OiResponsive<double>, default: 0) — Spacing between children
- `mainAxisAlignment` (MainAxisAlignment, default: start)
- `crossAxisAlignment` (CrossAxisAlignment, default: center)
- `collapse` (OiBreakpoint?) — Breakpoint below which to collapse
- `scale` (OiBreakpointScale)

---

#### OiRow
**Tags:** `layout`, `row`, `horizontal`, `inline`
**Tier:** Primitive

Enhanced Row with responsive gap and collapse support. **Use instead of `Row`.**

**Key Parameters:** Same as `OiColumn`.

---

#### OiContainer
**Tags:** `layout`, `container`, `padding`, `margin`, `box`
**Tier:** Primitive

Enhanced Container with padding/margin helpers.

---

#### OiGrid
**Tags:** `layout`, `grid`, `responsive`, `columns`, `masonry`
**Tier:** Primitive

Responsive grid layout with column count or min column width.

**Key Parameters:**
- `breakpoint` (OiBreakpoint, required)
- `children` (List<Widget>, required)
- `columns` (OiResponsive<int>?) — Fixed column count per breakpoint
- `minColumnWidth` (OiResponsive<double>?) — Auto columns by min width
- `gap` (OiResponsive<double>, default: 0)
- `rowGap` (OiResponsive<double>?)

**Factory Constructors:**
- `.containerRelative()` — Uses container width instead of viewport

**Use When:** Multi-column layouts. Product grids. Dashboard cards.
**Combine With:** `OiCard`, `OiFieldDisplay.pair()`, `OiDetailView`

---

#### OiSpan
**Tags:** `layout`, `grid`, `span`, `colspan`, `rowspan`

Wraps an `OiGrid` child to make it span multiple columns or rows, or to reorder it. Pass an `OiSpanData` describing the span.

**Key Parameters:**
- `data` (OiSpanData, required) — `columnSpan`, `columnStart`, `columnOrder`, `rowSpan`
- `child` (Widget, required)

**Use When:** A grid cell needs to be wider or taller than the rest.
**Combine With:** `OiGrid`

---

#### OiGridZoomControls
**Tags:** `grid`, `zoom`, `columns`, `controls`, `resize`
**Tier:** Primitive

Interactive wrapper around `OiGrid` with +/- buttons to change column count.

**Props:** `breakpoint`, `children`, `initialColumns`, `minColumns`, `maxColumns`, `onColumnsChanged`, `gap`, `rowGap`

**Use When:** User-adjustable grid density (gallery views, card grids).
**Combine With:** `OiGrid`

---

#### OiMasonry
**Tags:** `layout`, `masonry`, `pinterest`, `waterfall`
**Tier:** Primitive

Masonry/Pinterest-style layout with variable height items.

---

#### OiPage
**Tags:** `layout`, `page`, `container`, `max-width`, `responsive`
**Tier:** Primitive

Full-page layout container with responsive padding and max-width.

**Key Parameters:**
- `breakpoint` (OiBreakpoint, required)
- `children` (List<Widget>, required)
- `gap` (OiResponsive<double>, default: 0)
- `padding` (OiResponsive<EdgeInsetsGeometry>?)
- `crossAxisAlignment` (CrossAxisAlignment, default: stretch)

**Use When:** Top-level page wrapper. Controls max-width and gutters per breakpoint.

---

#### OiSection
**Tags:** `layout`, `section`, `semantic`, `grouping`
**Tier:** Primitive

Semantic layout section with optional accessibility label.

**Key Parameters:**
- `breakpoint` (OiBreakpoint, required)
- `children` (List<Widget>, required)
- `gap` (OiResponsive<double>, default: 0)
- `padding` (OiResponsive<EdgeInsetsGeometry>?)
- `semanticLabel` (String?)

**Use When:** Grouping related content within a page.
**Combine With:** `OiPage`, `OiLabel.h2()` (as section title)

---

#### OiSpacer
**Tags:** `layout`, `spacing`, `gap`, `whitespace`
**Tier:** Primitive

Flexible spacing widget.

---

#### OiWrapLayout
**Tags:** `layout`, `wrap`, `flow`, `responsive`, `tags`, `chips`
**Tier:** Primitive

Wrapping layout with gap control. Children wrap to next line when space runs out.

**Use When:** Tag/chip lists, button groups that should wrap on small screens.
**Combine With:** `OiBadge`, `OiButton`, `OiToggleButton`

---

### PRIMITIVES — Overlay

---

#### OiFloating
**Tags:** `overlay`, `positioning`, `anchor`, `dropdown`, `popover`
**Tier:** Primitive

Positioning engine for overlays. Anchors to target widgets with collision detection.

**Use When:** Building custom positioned overlays.
**Avoid When:** Standard overlays — use `OiPopover`, `OiTooltip`, `OiContextMenu`.

---

#### OiPortal
**Tags:** `overlay`, `portal`, `layer`, `escape`
**Tier:** Primitive

Renders widget into a separate overlay layer.

---

#### OiVisibility
**Tags:** `visibility`, `show`, `hide`, `conditional`
**Tier:** Primitive

Conditional widget visibility with optional animation. With `maintainState` (default) the hidden child keeps its State but takes no taps, focus or semantics.

**Use When:** Show/hide content based on state. Responsive visibility.

---

### PRIMITIVES — Scroll

---

#### OiInfiniteScroll
**Tags:** `scroll`, `infinite`, `pagination`, `load-more`
**Tier:** Primitive

Detects scroll-to-edge and fires load callback. Also loads when the first page does not fill the viewport. `onLoadMore` runs once per arrival at the end, and a load that brings nothing is not retried until the content changes or the user scrolls away and back. The nearest scrollable on `scrollDirection` (default vertical) counts, also inside a scroller on the other axis; scrollables on the other axis are ignored.

**Use When:** Infinite scrolling lists.
**Combine With:** `OiVirtualList`, `OiListView`

---

#### OiScrollbar
**Tags:** `scroll`, `scrollbar`, `custom`
**Tier:** Primitive

Themed scrollbar with hover fade.

---

#### OiVirtualList
**Tags:** `scroll`, `virtual`, `performance`, `large-list`, `lazy`
**Tier:** Primitive

Virtualized scrolling for large lists. Only renders visible items.

**Key Parameters:**
- `itemCount` (int, required)
- `itemBuilder` (IndexedWidgetBuilder, required)
- `cacheExtent` (double?)
- `onRefresh` (Future<void> Function()?) — pull-to-refresh on vertical lists: dragging past the top edge with a finger or stylus calls it once per pull (mouse and trackpad never do), at any density and with clamping or bouncing physics; spinner colour and trigger distance come from `OiRefreshIndicatorThemeData`
- `controller` (ScrollController?)
- `scrollDirection` (Axis, default: vertical)
- `padding` (EdgeInsetsGeometry?)

**Use When:** Lists with 100+ items. Always use for large datasets.
**Avoid When:** Short lists (<50 items) — use `OiColumn` with children.

---

#### OiVirtualGrid
**Tags:** `scroll`, `virtual`, `grid`, `performance`, `large-grid`
**Tier:** Primitive

Virtualized grid for large datasets.

---

#### OiSliverList
**Tags:** `sliver`, `list`, `scroll`, `lazy`
**Tier:** Primitive

Themed sliver list wrapper with builder/separated/children patterns. Use inside `CustomScrollView`.

**Key Parameters:**
- `itemCount` (int, required) — Number of items
- `itemBuilder` (IndexedWidgetBuilder, required) — Item builder
- `padding` (EdgeInsetsGeometry?)
- `separated` (bool, default: false) — Add separators between items
- `separatorBuilder` (IndexedWidgetBuilder?)
- `semanticLabel` (String?)

**Named Constructors:**
- `.children(children: [...])` — From explicit widget list

**Use When:** Sliver-based scrollable lists inside `CustomScrollView`.
**Avoid When:** Standalone lists — use `OiVirtualList`. Non-sliver contexts — use `OiColumn`.
**Combine With:** `OiSliverGrid`, `OiSliverHeader`, `CustomScrollView`

---

#### OiSliverGrid
**Tags:** `sliver`, `grid`, `scroll`, `responsive`, `lazy`
**Tier:** Primitive

Themed sliver grid with fixed or extent-based columns. Use inside `CustomScrollView`.

**Key Parameters:**
- `itemCount` (int, required) — Number of items
- `itemBuilder` (IndexedWidgetBuilder, required) — Item builder
- `crossAxisCount` (int, required) — Number of columns
- `mainAxisSpacing` (double?)
- `crossAxisSpacing` (double?)
- `childAspectRatio` (double, default: 1.0)
- `padding` (EdgeInsetsGeometry?)

**Named Constructors:**
- `.extent(minItemWidth:)` — Responsive columns based on minimum item width

**Use When:** Sliver-based grid layouts inside `CustomScrollView`.
**Avoid When:** Standalone grids — use `OiGrid` or `OiVirtualGrid`.
**Combine With:** `OiSliverList`, `OiSliverHeader`, `CustomScrollView`

---

### COMPONENTS — Buttons

---

#### OiButton
**Tags:** `button`, `action`, `submit`, `click`, `tap`, `cta`
**Tier:** Component

Universal button with variant factories.

**Key Parameters:**
- `label` (String?) — Button text
- `icon` (IconData?) — Optional icon
- `iconPosition` (OiIconPosition, default: leading)
- `variant` (OiButtonVariant, default: primary)
- `size` (OiButtonSize, default: medium) — small/medium/large
- `onTap` (VoidCallback?)
- `enabled` (bool, default: true)
- `loading` (bool, default: false) — Shows spinner
- `fullWidth` (bool, default: false)
- `semanticLabel` (String?)
- `tooltip` (String?)
- `borderRadius` (BorderRadius?) — Ghost/soft constructors only

**Named Constructors (Variants):**
- `OiButton.primary()` — Main action (filled, primary color)
- `OiButton.secondary()` — Secondary action (filled, neutral)
- `OiButton.outline()` — Bordered, transparent background
- `OiButton.ghost()` — No border, transparent background
- `OiButton.destructive()` — Delete/danger action (red)
- `OiButton.soft()` — Soft fill (muted background)

**Special Constructors:**
- `OiButton.icon(icon:, label:)` — Icon-only button (label for accessibility)
- `OiButton.split(label:, onTap:, dropdown:)` — Button with dropdown
- `OiButton.countdown(label:, onTap:, seconds:)` — Countdown before action
- `OiButton.confirm(label:, confirmLabel:, onConfirm:)` — Two-click confirmation

**Theme:** `context.components.button` -> `OiButtonThemeData`

**Opt-in Size Styles:** `copyWith(sizeStyles:)` can replace the size configuration. Configure `OiButtonThemeData(sizeStyles: OiButtonSizeStyles(small:, medium:, large:))`. Each nullable `OiButtonSizeStyle` supplies `textStyle`, `iconSize`, `iconOnlySize`, `padding`, `iconLabelPadding`, `iconGap`, and `minWidth`; numeric geometry and resolved LTR/RTL inset edges must be finite and nonnegative. Null/empty/missing slots retain exact legacy resolution. Label style merges after legacy typography in normal/split/countdown/confirm, while the current state's foreground still wins (including authored Paint/shader inputs).

**Geometry Precedence:** Adjacent glyph uses selected iconSize → global → old size. Icon-only adds selected iconOnlySize first, keeps its old height square and ignores minimum widths. Split chevron uses selected iconSize → old size, retaining its old global-icon exclusion. Selected iconLabelPadding applies even to SMALL and swaps start/end for trailing content, before selected plain padding. Explicit iconGap is directional, including zero; null preserves the old absolute gap/RTL behavior. Selected minWidth affects textual frames and split main only, never its chevron square; null preserves the old global-width exclusions. Size styles do not add a height or enlarge touch targets. The existing virtual theme `copyWith` signature is unchanged: it retains the current group, but configure a replacement group through the constructor.

**Use When:** Any clickable action.
**Avoid When:** Navigation links (use OiLabel.link or router navigation). Toggle state (use OiToggleButton).

---

#### OiButtonGroup
**Tags:** `button`, `group`, `toggle`, `segmented`, `toolbar`
**Tier:** Component

Row of connected or spaced buttons. Supports exclusive (single-select) or non-exclusive mode.

**Key Parameters:**
- `items` (List<OiButtonGroupItem>, required) — Each has `label`, `icon`, `onTap`, `enabled`, `semanticLabel`
- `exclusive` (bool, default: false) — Single-select toggle mode
- `selectedIndex` (int?) — For exclusive mode
- `spacing` (double, default: 0) — 0 = connected, >0 = gapped
- `direction` (Axis, default: horizontal)

**Use When:** Toolbar actions, segmented controls, view toggles (list/grid).
**Combine With:** `OiListView` (for layout toggle), `OiFileExplorer`

---

#### OiIconButton
**Tags:** `button`, `icon`, `action`, `toolbar`
**Tier:** Component

Convenience wrapper around `OiButton.icon()`.

**Key Parameters:**
- `icon` (IconData, required)
- `semanticLabel` (String, required)
- `onTap` (VoidCallback?)
- `size` (OiButtonSize, default: medium)
- `variant` (OiButtonVariant, default: ghost) — ghost: no fill, the icon tints on hover; any other variant fills the square like the text button of that variant (theme variant styles apply)
- `enabled` (bool, default: true)

---

#### OiToggleButton
**Tags:** `button`, `toggle`, `on-off`, `switch`, `state`
**Tier:** Component

Button that toggles between selected/unselected states.

**Key Parameters:**
- `selected` (bool, required)
- `semanticLabel` (String, required)
- `label` (String?)
- `icon` (IconData?)
- `onChanged` (ValueChanged<bool>?)
- `size` (OiButtonSize, default: medium)
- `enabled` (bool, default: true)

**Use When:** Toggle actions (bold, italic, favorite, bookmark).
**Avoid When:** On/off settings — use `OiSwitch`. Multiple exclusive options — use `OiButtonGroup` with `exclusive: true`.

---

### COMPONENTS — Dialogs (File Operations)

---

#### OiDeleteDialog
**Tags:** `dialog`, `delete`, `confirm`, `destructive`, `file`
**Tier:** Component

Deletion confirmation dialog with optional reason field.

---

#### OiFileInfoDialog
**Tags:** `dialog`, `file`, `info`, `properties`, `metadata`
**Tier:** Component

File metadata display dialog (name, size, dates, location).

---

#### OiMoveDialog
**Tags:** `dialog`, `file`, `move`, `copy`, `destination`
**Tier:** Component

Move/copy file/folder with destination folder selector.

---

#### OiNewFolderDialog
**Tags:** `dialog`, `folder`, `create`, `new`
**Tier:** Component

Dialog to create a new folder.

---

#### OiRenameDialog
**Tags:** `dialog`, `rename`, `edit`, `name`
**Tier:** Component

Dialog to rename a file/folder.

---

#### OiUploadDialog
**Tags:** `dialog`, `upload`, `file`, `progress`
**Tier:** Component

File upload dialog with drag-drop zone, progress tracking, pause/resume.

---

### COMPONENTS — Display

---

#### OiKeyValue
**Tags:** `key-value`, `label`, `value`, `detail`, `pair`, `field`, `read-only`, `display`
**Tier:** Component

Lightweight label-value pair for read-only data display. Simpler than `OiFieldDisplay.pair()` — no type-based formatting.

**Key Parameters:**
- `label` (String, required) — Field label
- `value` (String?) — Field value. Null/empty shows `emptyText`
- `direction` (Axis?) — Horizontal (default on desktop) or vertical (default on compact)
- `labelWidth` (double?) — Fixed label width for alignment
- `leading` (Widget?) — Icon before label
- `trailing` (Widget?) — Action after value
- `valueWidget` (Widget?) — Custom widget instead of text
- `emptyText` (String, default: '---') — Placeholder for null/empty
- `copyable` (bool, default: false) — Tap to copy value
- `onTap` (VoidCallback?) — Makes row tappable
- `dense` (bool, default: false) — Reduced padding

**Static Method:**
- `OiKeyValue.group(children:, title:, dividers:, wrapInCard:)` — Groups rows with dividers

**Theme:** `context.components.keyValue` -> `OiKeyValueThemeData`

**Use When:** Simple detail displays: user profiles, order details, metadata.
**Avoid When:** Formatted values — use `OiFieldDisplay.pair()`. Editable — use `OiForm`.
**Combine With:** `OiCard`, `OiDetailView`, `OiSheet`

---

#### OiAvatar
**Tags:** `avatar`, `user`, `profile`, `image`, `initials`, `presence`
**Tier:** Component

User/entity avatar. Shows image, initials fallback, or icon.

**Key Parameters:**
- `semanticLabel` (String, required)
- `imageUrl` (String?)
- `initials` (String?)
- `icon` (IconData?)
- `size` (OiAvatarSize, default: md) — xs(24)/sm(32)/md(40)/lg(56)/xl(72)
- `skeleton` (bool, default: false) — Loading state
- `presence` (OiPresenceStatus?) — online/offline/away/busy indicator

**Theme:** `context.components.avatar` -> `OiAvatarThemeData`
**Combine With:** `OiAvatarStack` (for multiple), `OiListTile` (as leading), `OiChat`

---

#### OiBadge
**Tags:** `badge`, `tag`, `label`, `status`, `category`, `chip`
**Tier:** Component

Status/tag badge with color variants.

**Named Constructors:**
- `OiBadge.filled(label:)` — Solid background
- `OiBadge.soft(label:)` — Muted background
- `OiBadge.outline(label:)` — Border only

**Key Parameters (all constructors):**
- `label` (String, required)
- `color` (OiBadgeColor, default: primary) — primary/accent/success/warning/error/info/neutral
- `size` (OiBadgeSize, default: medium) — small/medium/large
- `icon` (IconData?)
- `dot` (bool, default: false) — Shows dot indicator

**Theme:** `context.components.badge` -> `OiBadgeThemeData`

**Use When:** Status indicators, category labels, counts, tags.
**Combine With:** `OiListTile` (as trailing), `OiCard`, `OiFieldDisplay` (for choice fields)

---

#### OiCard
**Tags:** `card`, `container`, `panel`, `section`, `tile`, `box`
**Tier:** Component

Content container with optional title, subtitle, footer, interaction.

**Key Parameters:**
- `child` (Widget, required)
- `title` (Widget?)
- `subtitle` (Widget?)
- `leading` (Widget?)
- `trailing` (Widget?)
- `footer` (Widget?)
- `onTap` (VoidCallback?)
- `label` (String?) — Required for interactive cards
- `collapsible` (bool, default: false)
- `defaultCollapsed` (bool, default: false)
- `padding` (EdgeInsetsGeometry?)
- `border` (OiBorderStyle?)
- `gradient` (OiGradientStyle?)
- `color` (Color?) — Fill override, e.g. a soft highlight on the card a page leads with; null uses the theme's card background
- `halo` (OiHaloStyle?)

**Named Constructors:**
- `OiCard.flat()` — No shadow
- `OiCard.outlined()` — Border only, no shadow
- `OiCard.interactive()` — Hover/focus effects (requires `label`)
- `OiCard.compact()` — Reduced padding (8px)

**New props:** `statusBadge: Widget?`, `statusBadgePosition: OiBadgePosition` — overlays a badge widget (e.g. `OiBadge`) at the specified corner

**Theme:** `context.components.card` -> `OiCardThemeData`

**Use When:** Grouping related content. Product cards. Dashboard widgets.
**Avoid When:** Simple backgrounds — use `OiSurface`. Section grouping without visual boundary — use `OiSection`.

---

#### OiCodeBlock
**Tags:** `code`, `syntax`, `highlight`, `snippet`, `pre`, `monospace`
**Tier:** Component

Syntax-highlighted code display with copy button.

**Use When:** Showing code snippets, API responses, configuration.
**Combine With:** `OiCopyButton`, `OiDiffView`

---

#### OiDiffView
**Tags:** `diff`, `compare`, `code`, `changes`, `side-by-side`
**Tier:** Component

Side-by-side diff view highlighting added/removed/modified lines.

**Use When:** Comparing two versions of text/code.

---

#### OiDropHighlight
**Tags:** `drag-and-drop`, `drop`, `highlight`, `feedback`
**Tier:** Component

Visual feedback when item hovers over drop zone.

---

#### OiEmptyState
**Tags:** `empty`, `placeholder`, `no-data`, `no-results`, `error-page`, `404`, `illustration`
**Tier:** Component

Placeholder for empty views.

Short containers use compact spacing. Bounded content scrolls vertically when
needed, preserving the title, description and action at their ordinary text size.

**Key Parameters:**
- `title` (String, required) — e.g., "No items found"
- `icon` (IconData?)
- `illustration` (Widget?) — Custom illustration
- `description` (String?)
- `action` (Widget?) — Usually an `OiButton`

**Named Constructors:**
- `OiEmptyState.notFound()` — 404-style empty state
- `OiEmptyState.forbidden()` — 403-style empty state
- `OiEmptyState.error()` — generic error empty state

**Use When:** Empty lists, empty search results, inline error states. For full-page error screens use `OiErrorPage`.

---

#### OiFieldDisplay
**Tags:** `field`, `display`, `read-only`, `value`, `formatted`, `detail`, `data`
**Tier:** Component

Universal read-only field renderer. Formats values by type (date, currency, boolean, etc.).

**Key Parameters:**
- `value` (dynamic, required)
- `type` (OiFieldType, default: text) — Controls formatting
- `label` (String?)
- `emptyText` (String, default: '---')
- `copyable` (bool, default: false)
- `maxLines` (int?)
- `dateFormat` (String?) — Custom date format
- `numberFormat` (String?) — Custom number format
- `currencyCode` (String?) — e.g., 'EUR'
- `currencySymbol` (String?) — e.g., 'EUR'
- `decimalPlaces` (int?)
- `choices` (Map<String, String>?) — Value->display mapping for select fields
- `choiceColors` (Map<String, OiBadgeColor>?) — Value->badge color for select fields
- `formatValue` (String Function(dynamic)?) — Custom formatter
- `onTap` (VoidCallback?) — Makes value tappable
- `leading` (Widget?) — Icon/widget before value

**Named Constructors:**
- `.pair(label:, value:)` — Label + value layout
  - Extra params: `direction` (Axis, default: horizontal), `labelWidth` (double?)

**Theme:** `context.components.fieldDisplay` -> `OiFieldDisplayThemeData`

**Use When:** Displaying read-only data fields. Detail pages. Record views.
**Combine With:** `OiDetailView` (orchestrates multiple fields), `OiCard`
**Avoid When:** Editable fields — use `OiTextInput`, `OiSelect`, etc.

---

#### OiFileGridCard
**Tags:** `file`, `grid`, `card`, `preview`, `thumbnail`
**Tier:** Component

File card for grid view with preview/thumbnail, name, selection.

---

#### OiFileIcon
**Tags:** `file`, `icon`, `type`, `extension`
**Tier:** Component

File type icon with different shapes/colors per file category.

---

#### OiFilePreview
**Tags:** `file`, `preview`, `thumbnail`, `image`
**Tier:** Component

File preview (thumbnail or type icon).

---

#### OiFileTile
**Tags:** `file`, `list`, `row`, `item`
**Tier:** Component

File list row with icon, name, size, date.

---

#### OiFolderIcon
**Tags:** `folder`, `icon`, `directory`
**Tier:** Component

Folder icon with optional custom color.

---

#### OiFolderTreeItem
**Tags:** `folder`, `tree`, `expand`, `hierarchy`
**Tier:** Component

Expandable tree node for folder hierarchy.

---

#### OiImage
**Tags:** `image`, `photo`, `picture`, `lazy`, `responsive`
**Tier:** Component

Image with required alt text, placeholder/error states, lazy loading.

**Use When:** Any image display. Always provide alt text.
**Avoid When:** Never use raw `Image()` widget.

---

#### OiListTile
**Tags:** `list`, `tile`, `row`, `item`, `cell`
**Tier:** Component

Standardized list row.

**Key Parameters:**
- `title` (String, required)
- `subtitle` (String?)
- `leading` (Widget?) — Icon, avatar, etc.
- `trailing` (Widget?) — Badge, action, etc.
- `onTap` (VoidCallback?)
- `selected` (bool, default: false)
- `enabled` (bool, default: true)
- `dense` (bool, default: false)
- `titleMaxLines` (int?, default: 1), `subtitleMaxLines` (int?, default: 2) — null permits unrestricted wrapping; row height grows with its text.

**Use When:** List items, settings rows, navigation menus.
**Combine With:** `OiAvatar` (leading), `OiBadge` (trailing), `OiSwipeable`

---

#### OiMarkdown
**Tags:** `markdown`, `rich-text`, `content`, `documentation`, `mermaid`
**Tier:** Component

Rendered markdown content (headings, lists, code blocks, links, images, tables).

**Mermaid support:** `enableMermaid: bool`, `mermaidBuilder: Widget Function(String)?`, `onMermaidError: void Function(String)?` — renders mermaid code blocks via builder or default placeholder

---

#### OiMetric
**Tags:** `metric`, `kpi`, `number`, `statistic`, `dashboard`, `value`
**Tier:** Component

KPI/metric display with large value, label, trend indicator.

**Key Parameters:**
- `label` (String, required) — Metric name
- `value` (String, required) — The number
- `subValue` (String?) — Additional context
- `trend` (OiMetricTrend?) — up/down/neutral
- `trendPercent` (double?)
- `sparkline` (Widget?) — Inline chart

**Use When:** Dashboard metrics, KPI cards.
**Combine With:** `OiCard`, `OiDashboard`, `OiGrid`

---

#### OiPathBar
**Tags:** `path`, `breadcrumb`, `navigation`, `file-path`
**Tier:** Component

Breadcrumb-style path navigation for file explorers.

---

#### OiPopover
**Tags:** `popover`, `floating`, `tooltip`, `dropdown`, `content`
**Tier:** Component

Floating content box anchored to a trigger widget.

**Use When:** Rich hover/click content (menus, previews, detail panels).
**Avoid When:** Simple text hints — use `OiTooltip`. Full page overlays — use `OiDialog` or `OiSheet`.

---

#### OiProgress
**Tags:** `progress`, `loading`, `bar`, `circular`, `spinner`, `percentage`, `bulk`, `counter`
**Tier:** Component

Progress indicator: linear, circular, steps, or bulk. Determinate or indeterminate.

**Variants:**
- `.linear()` — horizontal bar
- `.circular()` — arc
- `.steps()` — row of step dots
- `.bulk({required int current, required int total})` — linear bar with "label (current/total)" counter, optional percentage, optional `currentItemLabel`

**Theme:** `context.components.progress` -> `OiProgressThemeData`

**Use When:** Loading states, upload/download progress, step completion, batch operations.

---

#### OiStatusBar
**Tags:** `status`, `bar`, `bottom`, `indicator`, `desktop`
**Tier:** Component

Compact bottom status bar (default 24dp) with leading/trailing widget slots and top border.

**Props:** `label` (a11y), `leading: List<Widget>`, `trailing: List<Widget>`, `height`, `backgroundColor`

**Use When:** IDE status bars, connection indicators, encoding/line info.
**Combine With:** `OiStatusBarItem`

---

#### OiStatusBarItem
**Tags:** `status`, `indicator`, `icon`, `dot`, `label`
**Tier:** Component

Individual status indicator: optional icon + label + optional color dot. Wraps in `OiTappable` when `onTap` provided.

**Props:** `label`, `icon`, `color` (status dot), `onTap`, `tooltip`

**Combine With:** `OiStatusBar`

---

#### OiMenuBar
**Tags:** `menu`, `menubar`, `dropdown`, `desktop`, `navigation`
**Tier:** Component

Horizontal menu bar with dropdown menus. Desktop-oriented (default height 28dp). Uses overlay for dropdowns.

**Props:** `items: List<OiMenuItem>`, `label` (a11y), `height`, `backgroundColor`

**Use When:** Desktop app menu bars (File/Edit/View).
**Combine With:** `OiMenuItem`, `OiMenuDivider`, `OiStatusBar`

**Note:** `OiMenuBarItem` and `OiMenuBarDivider` are deprecated typedefs for `OiMenuItem` and `OiMenuDivider`.

---

#### OiMenuItem
**Tags:** `menu`, `item`, `dropdown`, `shortcut`, `checked`, `context-menu`
**Tier:** Data model

Shared menu item model used by both `OiContextMenu` and `OiMenuBar`. Supports label, icon, shortcut hint, checked state, destructive styling, and nested children for sub-menus.

**Props:** `label`, `icon`, `shortcut`, `onTap`, `enabled`, `checked`, `children`, `semanticLabel`, `destructive`

**Companion:** `OiMenuDivider` — renders a horizontal separator line.

---

#### OiPipelineProgress
**Tags:** `pipeline`, `progress`, `steps`, `sequential`, `loading`
**Tier:** Component

Vertical multi-step progress indicator. Shows completed (checkmark), active (spinner), future (grey) steps with connecting lines.

**Props:** `steps: List<OiPipelineProgressStep>`, `currentStepIndex`, `label` (a11y), `onCancel`, `error`, `onRetry`

**Use When:** Multi-step operations (export pipelines, deploy sequences, setup wizards).
**Combine With:** `OiProgress.bulk`, `OiDialog.fullScreen`

---

#### OiImagePreviewCard
**Tags:** `image`, `preview`, `card`, `loading`, `shimmer`, `version`, `badge`
**Tier:** Component

Image display card with loading shimmer, regeneration overlay, status badge, edit overlay on hover, version label, and context menu support.

**Props:** `alt` (a11y), `imageUrl`, `statusBadge`, `onTap`, `onEdit`, `loading`, `regenerating`, `enableZoom`, `versionLabel`, `aspectRatio`, `placeholder`

**Use When:** Wireframe/design previews, image galleries with status overlays.
**Combine With:** `OiBadge`, `OiGrid`, `OiContextMenu`

---

#### OiColorPalettePicker
**Tags:** `color`, `palette`, `picker`, `swatch`, `preset`, `design-system`
**Tier:** Component

Multi-slot color palette picker with preset palettes. Row of tappable color circles (filled or dashed for unset), with optional preset palette cards below.

**Props:** `slots: List<OiColorSlot>`, `onSlotChanged`, `label` (a11y), `compact`, `presets: List<OiColorPalette>?`, `onPresetSelected`, `showPresets`

**Use When:** Design system color selection, theme customization, brand color pickers.
**Combine With:** `OiColorInput`

---

#### OiRelativeTime
**Tags:** `time`, `relative`, `ago`, `timestamp`, `live`
**Tier:** Component

Auto-refreshing relative time display ("2m ago", "just now", "yesterday at 14:32").

**Use When:** Chat timestamps, activity feeds, notifications.
**Combine With:** `OiChatMessage`, `OiActivityFeed`, `OiComments`

---

#### OiRenameField
**Tags:** `rename`, `inline-edit`, `text-input`, `file`
**Tier:** Component

Inline text input for file/folder rename.

---

#### OiReplyPreview
**Tags:** `reply`, `quote`, `preview`, `message`, `chat`
**Tier:** Component

Quoted reply display within message bubbles.

---

#### OiSkeletonGroup
**Tags:** `skeleton`, `loading`, `placeholder`, `shimmer`
**Tier:** Component

Multiple skeleton loaders for content loading state.

**Use When:** Loading state for multiple elements (card grid, form, list).
**Combine With:** `OiShimmer`

---

#### OiStorageIndicator
**Tags:** `storage`, `usage`, `disk`, `quota`, `progress`
**Tier:** Component

Storage usage visualization (circular or linear).

---

#### OiTooltip
**Tags:** `tooltip`, `hint`, `help`, `hover`, `info`
**Tier:** Component

Hover/focus tooltip.

**Theme:** `context.components.tooltip` -> `OiTooltipThemeData`

**Use When:** Brief explanatory text on hover/focus.
**Avoid When:** Rich content — use `OiPopover`.

---

#### OiStatusDot
**Tags:** `status`, `dot`, `indicator`, `live`, `pulse`, `health`, `online`
**Tier:** Component

Semantic live-status indicator dot with optional pulse animation via `OiPulse`.

**Key Parameters:**

- `label` (String, required) — Accessibility label
- `variant` (OiStatusVariant, default: neutral) — success/warning/error/info/neutral/muted
- `color` (Color?) — Explicit colour override (takes precedence over variant)
- `size` (double, default: 8.0) — Diameter in logical pixels
- `pulsing` (bool, default: false) — Whether the dot animates with a pulsing glow

**Factory Constructor:**

- `OiStatusDot.active(active:, label:)` — Boolean shorthand: `active: true` -> success + pulse, `active: false` -> muted

**Enum — OiStatusVariant:** success (green), warning (amber), error (red), info (blue), neutral (text), muted (dimmed)

**Usage:**
```dart
OiStatusDot(label: 'Service health', variant: OiStatusVariant.success, pulsing: true)
OiStatusDot.active(active: isOnline, label: 'Connection status')
```

**Use When:** Health indicators, online/offline status, build status, server monitoring.
**Avoid When:** Category labels — use `OiBadge`. Presence on avatars — use `OiAvatar(presence:)`.
**Combine With:** `OiListTile`, `OiWorkflowTree`, `OiStatusBar`, `OiPipeline`

---

### COMPONENTS — Display (Admin)

---

#### [ADMIN] OiPriceTag
**Tags:** `price`, `currency`, `money`, `cost`, `shop`, `e-commerce`
**Tier:** Component

Formatted price display with optional compare-at (strikethrough) price.

**Key Parameters:**
- `price` (double, required)
- `label` (String, required)
- `compareAtPrice` (double?) — Shows strikethrough "was" price
- `currencyCode` / `currencySymbol` (String?)
- `decimalPlaces` (int, default: 2)
- `size` (OiPriceTagSize, default: medium) — small/medium/large

**Use When:** Any price display.
**Combine With:** OiProductCard, OiCartItemRow, OiOrderSummaryLine
**Avoid When:** Non-price numbers — use OiFieldDisplay(type: currency) for read-only data fields.

---

#### [ADMIN] OiOrderStatusBadge
**Tags:** `order`, `status`, `badge`, `shop`
**Tier:** Component

Badge displaying order status with color coding.

**Key Parameters:**
- `status` (OiOrderStatus, required) — pending/confirmed/processing/shipped/delivered/cancelled/refunded
- `label` (String, required)
- `statusLabels` (Map<OiOrderStatus, String>?) — i18n overrides
- `statusColors` (Map<OiOrderStatus, Color>?) — Theme overrides

**Default Colors:** pending->warning, confirmed->info, processing->info, shipped->primary, delivered->success, cancelled->error, refunded->muted

**Use When:** Order lists, order detail pages.
**Combine With:** OiListView, OiDetailView, OiOrderTracker

---

### COMPONENTS — Feedback

---

#### OiBanner
**Tags:** `banner`, `alert`, `inline`, `notification`, `callout`, `info`, `warning`, `error`, `success`
**Tier:** Component

Inline persistent notification bar with severity levels. Stays visible in the page flow until dismissed.

**Named Constructors:**
- `OiBanner.info(message:)` — Informational (blue)
- `OiBanner.success(message:)` — Success (green)
- `OiBanner.warning(message:)` — Warning (amber)
- `OiBanner.error(message:)` — Error (red)
- `OiBanner.neutral(message:)` — Neutral (grey)
- `OiBanner.loading({required String message})` — Non-dismissible banner with indeterminate progress bar at top

**Key Parameters (all constructors):**
- `message` (String, required) — Primary message text
- `title` (String?) — Bold title above message
- `icon` (IconData?) — Override default level icon
- `action` (Widget?) — Primary action button
- `secondaryAction` (Widget?) — Secondary action button
- `onDismiss` (VoidCallback?) — Dismiss callback. If null, self-dismisses with animation
- `dismissible` (bool, default: true) — Show/hide dismiss button
- `compact` (bool, default: false) — Hides icon, reduces padding
- `border` (bool, default: true) — Left accent border

**Theme:** `context.components.banner` -> `OiBannerThemeData`

**Use When:** Persistent inline messages: validation summaries, environment indicators, subscription warnings, maintenance notices.
**Avoid When:** Transient feedback — use `OiToast`/`OiSnackBar`. Blocking decisions — use `OiDialog`.
**Combine With:** `OiPage`, `OiForm`, `OiCard`, `OiAppShell`

---

#### OiSkeletonPreset
**Tags:** `skeleton`, `loading`, `placeholder`, `shimmer`, `preset`, `text`, `avatar`, `card`
**Tier:** Component

Pre-shaped skeleton loading placeholders that compose `OiSkeletonLine`/`OiSkeletonBox` in `OiSkeletonGroup`.

**Named Constructors:**
- `OiSkeletonPreset.text(lines:, lastLineWidth:)` — Text line placeholders
- `OiSkeletonPreset.avatar(height:)` — Circular avatar placeholder
- `OiSkeletonPreset.card(height:, aspectRatio:)` — Card placeholder
- `OiSkeletonPreset.image(height:, aspectRatio:)` — Image/banner placeholder
- `OiSkeletonPreset.badge(width:)` — Badge/chip placeholder
- `OiSkeletonPreset.listTile(showAvatar:, showTrailing:)` — List tile placeholder
- `OiSkeletonPreset.tableRow(columns:)` — Table row placeholder
- `OiSkeletonPreset.metric()` — Metric card placeholder

**Static Factory:**
- `OiSkeletonPreset.list(itemSkeleton:, count:)` — Repeats a skeleton N times

**Use When:** Any content loading state. Compose presets to match actual content layout.
**Avoid When:** Simple spinner — use `OiProgress`. Custom layouts — use `OiShimmer` directly.
**Combine With:** `OiMorph`, `OiPage`, `OiCard`, `OiListView`

---

#### OiReactionBar
**Tags:** `reaction`, `emoji`, `like`, `social`, `feedback`
**Tier:** Component

Emoji reaction buttons (like Discord). Shows most-used first.

**Use When:** Social reactions on messages, comments, posts.
**Combine With:** `OiChat`, `OiComments`, `OiEmojiPicker`

---

#### OiScaleRating
**Tags:** `rating`, `scale`, `1-10`, `feedback`, `nps`
**Tier:** Component

Numeric scale rating (1-10) with visual feedback.

**Use When:** NPS scores, satisfaction ratings.
**Avoid When:** Simple like/dislike — use `OiThumbs`. Star rating — use `OiStarRating`.

---

#### OiSentiment
**Tags:** `sentiment`, `feedback`, `emoji`, `happy`, `sad`, `mood`
**Tier:** Component

Sentiment input (happy/neutral/sad faces).

---

#### OiStarRating
**Tags:** `rating`, `stars`, `review`, `5-star`, `feedback`
**Tier:** Component

5-star rating input/display.

**Use When:** Product reviews, content ratings.

---

#### OiThumbs
**Tags:** `thumbs`, `like`, `dislike`, `vote`, `feedback`
**Tier:** Component

Thumbs up/down voting control.

**Use When:** Simple binary feedback.

---

### COMPONENTS — Inline Edit

---

#### OiEditable
**Tags:** `inline-edit`, `editable`, `click-to-edit`, `in-place`
**Tier:** Component

Base wrapper for inline edit patterns.

---

#### OiEditableText
**Tags:** `inline-edit`, `text`, `click-to-edit`
**Tier:** Component

Display text -> inline input on click/double-click.

**Use When:** Inline text editing in tables, lists, cards.

---

#### OiEditableDate
**Tags:** `inline-edit`, `date`, `click-to-edit`
**Tier:** Component

Display date -> date picker on click.

---

#### OiEditableNumber
**Tags:** `inline-edit`, `number`, `click-to-edit`
**Tier:** Component

Display number -> number input on click.

---

#### OiEditableSelect
**Tags:** `inline-edit`, `select`, `dropdown`, `click-to-edit`
**Tier:** Component

Display value -> dropdown on click.

---

### COMPONENTS — Inputs

---

#### OiTextInput
**Tags:** `input`, `text`, `field`, `form`, `search`, `textarea`, `otp`, `password`, `validation`
**Tier:** Component

Standard text input field with validation, OTP, password, and multiline support.

**Key Parameters:**
- `controller` (TextEditingController?)
- `label` (String?)
- `hint` (String?)
- `placeholder` (String?)
- `error` (String?)
- `leading` (Widget?)
- `trailing` (Widget?)
- `maxLines` (int?, default: 1) — Set >1 for textarea
- `minLines` (int?) — Minimum lines for multiline
- `maxLength` (int?)
- `keyboardType` (TextInputType?)
- `textInputAction` (TextInputAction?)
- `textCapitalization` (TextCapitalization, default: none)
- `textAlign` (TextAlign, default: start)
- `onChanged` (ValueChanged<String>?)
- `onSubmitted` (ValueChanged<String>?)
- `autofillHints` (Iterable<String>?) — platform email, username and password autofill
- `onTap` (VoidCallback?)
- `onTapOutside` (VoidCallback?)
- `enabled` (bool, default: true)
- `readOnly` (bool, default: false)
- `obscureText` (bool, default: false) — For passwords
- `autofocus` (bool, default: false)
- `inputFormatters` (List<TextInputFormatter>?)
- `focusNode` (FocusNode?)
- `validator` (String? Function(String?)?) — Form validation function
- `autovalidateMode` (AutovalidateMode?)
- `onSaved` (ValueChanged<String?>?)
- `showCounter` (bool, default: false) — Show character counter
- `counterBuilder` (Widget Function(int current, int? max)?) — Custom counter widget

**Named Constructors:**
- `OiTextInput.search()` — Pre-configured search input with search icon
- `OiTextInput.password()` — Password input with visibility toggle
- `OiTextInput.multiline(minLines:)` — Multi-line text area
- `OiTextInput.otp(length:, onCompleted:, obscure:)` — OTP/PIN code input with separate digit boxes

**Theme:** `context.components.textInput` -> `OiTextInputThemeData` (includes `validationErrorColor`, `errorAnimationDuration`, `otp` -> `OiOtpThemeData`)

**Use When:** Any text entry. Email, password, search, comments, notes, OTP codes.
**Avoid When:** Number entry — use `OiNumberInput`. Date entry — use `OiDateInput`. Dropdown — use `OiSelect`.

---

#### OiNumberInput
**Tags:** `input`, `number`, `numeric`, `stepper`, `quantity`, `amount`
**Tier:** Component

Number input with stepper, min/max, decimal places.

**Key Parameters:**
- `value` (double?)
- `onChanged` (ValueChanged<double?>?)
- `min` (double?)
- `max` (double?)
- `step` (double, default: 1)
- `decimalPlaces` (int?)
- `label` (String?)
- `hint` (String?)
- `error` (String?)
- `enabled` (bool, default: true)

**Use When:** Quantity, price, percentage, any numeric value.

---

#### OiDateInput
**Tags:** `input`, `date`, `calendar`, `picker`
**Tier:** Component

Date picker input with calendar UI.

**Use When:** Date selection (birth date, event date, deadline).

---

#### OiTimeInput
**Tags:** `input`, `time`, `clock`, `picker`
**Tier:** Component

Time picker input with hour/minute/second selection.

---

#### [ADMIN] OiDateTimeInput
**Tags:** `input`, `date`, `time`, `datetime`, `combined`
**Tier:** Component

Combined date + time input in a single form field.

**Key Parameters:**
- `label` (String, required)
- `value` (DateTime?)
- `onChange` (ValueChanged<DateTime?>?)
- `min` / `max` (DateTime?)
- `error` (String?)
- `hint` (String?)
- `required` (bool, default: false)
- `readOnly` / `disabled` (bool)

**Use When:** Scheduling, event creation, deadlines requiring both date and time.
**Avoid When:** Date-only — use OiDateInput. Time-only — use OiTimeInput.

---

#### OiSelect
**Tags:** `input`, `select`, `dropdown`, `picker`, `option`, `choice`
**Tier:** Component

Dropdown selector from options list.

**Key Parameters:**
- `options` (List<OiSelectOption<T>>, required) — Each has `value`, `label`, `enabled`
- `value` (T?)
- `onChanged` (ValueChanged<T?>?)
- `label` (String?)
- `hint` (String?)
- `error` (String?)
- `placeholder` (String?)
- `enabled` (bool, default: true)
- `searchable` (bool, default: false)
- `bottomSheetOnCompact` (bool, default: false) — Use bottom sheet on mobile

**Theme:** `context.components.select` -> `OiSelectThemeData`

**Use When:** Choosing from a predefined list of options.
**Avoid When:** Async/large option lists — use `OiComboBox`. Free-text with suggestions — use `OiTagInput`.

---

#### OiComboBox (Composite-tier, but important input)
**Tags:** `input`, `combobox`, `search`, `autocomplete`, `async`, `typeahead`
**Tier:** Composite

Searchable dropdown with async option loading, fuzzy match, virtual scroll.

**Key Parameters:**
- `label` (String, required)
- `labelOf` (String Function(T), required) — How to display each item
- `items` (List<T>, default: [])
- `value` (T?)
- `onSelect` (ValueChanged<T?>?)
- `search` (Future<List<T>> Function(String)?) — Async search
- `onCreate` (ValueChanged<String>?) — Allow creating new items
- `placeholder` (String?)
- `clearable` (bool, default: true)
- `enabled` (bool, default: true)
- `hint` (String?)
- `error` (String?)
- `multiSelect` (bool, default: false)
- `selectedValues` (List<T>, default: [])
- `onMultiSelect` (ValueChanged<List<T>>?)
- `groupBy` (String Function(T)?) — Group options
- `recentItems` (List<T>?)
- `favoriteItems` (List<T>?)
- `virtualScroll` (bool, default: false)
- `loadMore` (Future<List<T>> Function()?)
- `moreAvailable` (bool, default: false)
- `optionBuilder` (Widget Function(T)?) — Custom option rendering
- `labels` (OiComboBoxLabels, default: English) — Dropdown texts: `searchPlaceholder`, `loading`, `create` (String Function(String query)), `loadMore`. `noResultsLabel`, `recentLabel`, `favoritesLabel` stay flat parameters

Keyboard: the trigger is focusable; Enter, Space or Arrow Down opens the dropdown, the arrow keys follow the on-screen order (recent, favorites, then groups), Enter selects, Escape closes and returns focus to the trigger, Tab / Shift+Tab closes and moves focus to the next / previous field.

**Use When:** Large option lists, async search, user/entity pickers.
**Avoid When:** Small static lists (<20 options) — use `OiSelect`.

---

#### OiAutocomplete
**Tags:** `input`, `search`, `autocomplete`, `typeahead`, `suggestions`, `async`
**Tier:** Composite

Search input with suggestions floating below it. Nothing opens until the user types; selecting a suggestion is an action (e.g. navigate) — `onSelect` fires and the field resets. Arrow keys move the highlight, Enter (or the keyboard's search action) selects, Escape or a tap outside closes. A slow search result arriving after a newer query is discarded.

**Key Parameters:**
- `label` (String, required) — Accessibility label
- `search` (Future<List<T>> Function(String), required) — Called for each non-blank query
- `labelOf` (String Function(T), required) — Display text of a suggestion
- `onSelect` (ValueChanged<T>, required)
- `placeholder` (String?)
- `emptyLabel` (String?) — Shown when nothing matches; null keeps the list closed instead
- `maxListHeight` (double, default: 320) — Height after which the list scrolls

**Use When:** Site/catalogue search where picking a result opens it.
**Avoid When:** The field should hold the picked value — use `OiComboBox`. Global multi-source search — use `OiSearch`.

---

#### OiCheckbox
**Tags:** `input`, `checkbox`, `toggle`, `boolean`, `check`
**Tier:** Component

Checkbox with 3-state support (unchecked/checked/indeterminate).

**Key Parameters:**
- `value` (bool?, required) — null = indeterminate
- `onChanged` (ValueChanged<bool>?)
- `label` (String?)
- `labelGap` (double?, default: theme `spacing.sm`) — Space before the visible label
- `enabled` (bool, default: true)

**Theme:** `context.components.checkbox` -> `OiCheckboxThemeData`

**Use When:** Boolean fields, multi-select lists, terms acceptance.

---

#### OiSwitch
**Tags:** `input`, `switch`, `toggle`, `on-off`, `setting`
**Tier:** Component

Toggle switch (on/off).

**Key Parameters:**
- `value` (bool, required)
- `onChanged` (ValueChanged<bool>?)
- `size` (OiSwitchSize, default: medium) — small/medium/large
- `enabled` (bool, default: true)
- `label` (String?)

**Theme:** `context.components.switchTheme` -> `OiSwitchThemeData`

**Use When:** Settings toggles, enable/disable features.
**Avoid When:** Form fields — use `OiCheckbox`. Button toggle — use `OiToggleButton`.

---

#### OiRadio
**Tags:** `input`, `radio`, `choice`, `single-select`, `option`
**Tier:** Component

Radio button group for single selection.

**Key Parameters:**
- `options` (List<OiRadioOption<T>>, required) — Each has `value`, `label`, `enabled`
- `value` (T?)
- `onChanged` (ValueChanged<T>?)
- `enabled` (bool, default: true)
- `direction` (Axis, default: vertical)

**Use When:** Choosing one from 2-5 mutually exclusive options (visible at once).
**Avoid When:** Many options — use `OiSelect`. Two options — consider `OiSwitch`.

---

#### OiSlider
**Tags:** `input`, `slider`, `range`, `value`, `continuous`
**Tier:** Component

Range slider (single or dual track).

**Key Parameters:**
- `value` (double, required)
- `min` (double, required)
- `max` (double, required)
- `secondaryValue` (double?) — For range slider
- `divisions` (int?) — Discrete steps
- `onChanged` (ValueChanged<double>?)
- `onRangeChanged` (void Function(double, double)?)
- `label` (String?)
- `showLabels` (bool, default: false)
- `showTicks` (bool, default: false)
- `enabled` (bool, default: true)

**Use When:** Numeric range selection, volume, brightness.

---

**Custom surfaces and accessibility:** `surfaceBuilder(context, lowerFraction, upperFraction)` supplies only the visual surface; `height` sets its extent. `OiSlider` keeps range dragging, tap-to-seek, keyboard arrows, focus rings and increase/decrease semantics. Name handles with `semanticLabel` and `secondarySemanticLabel`. Fractions stay in 0–1; a nonzero `min` is respected when snapping divisions. On Flutter web the engine places the accessible label on the enclosing `flt-semantics` element and the range input inside it; browser automation can locate the named host then its slider.

#### OiTagInput
**Tags:** `input`, `tag`, `multi-value`, `chips`, `labels`
**Tier:** Component

Multi-item tag input.

**Key Parameters:**
- `tags` (List<String>, required)
- `onChanged` (ValueChanged<List<String>>?)
- `label` (String?)
- `hint` (String?)
- `error` (String?)
- `placeholder` (String?)
- `enabled` (bool, default: true)
- `maxTags` (int?)

**Use When:** Multiple text values (tags, skills, categories).

> **Note:** Planned additions include `suggestions`, `asyncSuggestions`, and `allowCustomTags` props for enhanced tag entry with autocompletion.

---

#### OiColorInput
**Tags:** `input`, `color`, `picker`, `swatch`, `palette`
**Tier:** Component

Color picker with swatch palette and hex input.

---

#### OiFileInput
**Tags:** `input`, `file`, `upload`, `attachment`, `drag-drop`
**Tier:** Component

File picker input with drag-drop zone and upload progress.

---

#### OiFormSelect
**Tags:** `select`, `dropdown`, `form`, `validation`
**Tier:** Component

Form-integrated dropdown wrapping `OiSelect` with `FormField<T>`. When `validator` is non-null the widget wraps itself in a `FormField<T>` so it participates in ancestor `Form` validation, saving, and auto-validate flows. When `validator` is null, it renders a plain `OiSelect<T>`.

**Key Parameters:**
- `options` (List\<T\>, required) — Values to choose from
- `labelOf` (String Function(T), required) — Converts value to display label
- `value` (T?) — Currently selected value
- `onChanged` (ValueChanged\<T?\>?) — Selection callback
- `validator` (String? Function(T?)?) — Form validation; enables FormField wrapping
- `onSaved` (void Function(T?)?) — Called by Form.save()
- `autovalidateMode` (AutovalidateMode?) — Controls auto-validation
- `label` (String?) — Label above the input frame
- `hint` (String?) — Hint below the input frame
- `placeholder` (String?) — Placeholder when no value selected
- `error` (String?) — Manual error (takes precedence over validator error)
- `enabled` (bool, default: true)
- `searchable` (bool, default: false) — Show search field in dropdown
- `bottomSheetOnCompact` (bool, default: false) — Bottom sheet on mobile
- `semanticLabel` (String?) — Accessibility label

**Use When:** Dropdown selection inside a `Form` that needs validation. Simplifies `OiSelect` + `FormField` boilerplate.
**Avoid When:** Standalone dropdowns without form validation -- use `OiSelect` directly. Large/async lists -- use `OiComboBox`.
**Combine With:** `OiForm`, `OiTextInput` (other form fields), `OiSelect`

---

#### OiSwitchTile
**Tags:** `switch`, `toggle`, `tile`, `settings`
**Tier:** Component

A list tile with an `OiSwitch` as its trailing widget. Tapping anywhere on the tile toggles the switch. When `enabled` is `false` the tile is rendered at reduced opacity and does not respond to taps.

**Key Parameters:**
- `title` (String, required) — Primary text content
- `value` (bool, required) — Whether the switch is on
- `onChanged` (ValueChanged\<bool\>, required) — Toggle callback
- `subtitle` (String?) — Secondary text below title
- `leading` (Widget?) — Widget at the start of the row
- `enabled` (bool, default: true)
- `dense` (bool, default: false) — Reduced vertical padding
- `contentPadding` (EdgeInsetsGeometry?) — Custom padding
- `semanticLabel` (String?) — Falls back to title

**Use When:** Settings screens, preferences, feature toggles with descriptive labels.
**Avoid When:** Bare toggle without label -- use `OiSwitch`. Form checkbox -- use `OiCheckbox`.
**Combine With:** `OiListTile`, `OiSwitch`, `OiAccordion` (as section content)

---

#### OiCheckboxTile
**Tags:** `checkbox`, `tile`, `settings`
**Tier:** Component

A list tile with an `OiCheckbox` as its trailing widget. Tapping anywhere on the tile toggles the checkbox. Supports tristate (`true`/`false`/`null`) when `tristate` is `true`.

**Key Parameters:**
- `title` (String, required) — Primary text content
- `value` (bool?) — Current state (null = indeterminate when tristate)
- `onChanged` (ValueChanged\<bool\>, required) — Toggle callback
- `tristate` (bool, default: false) — Enable 3-state cycling
- `subtitle` (String?) — Secondary text below title
- `leading` (Widget?) — Widget at the start of the row
- `enabled` (bool, default: true)
- `dense` (bool, default: false) — Reduced vertical padding
- `contentPadding` (EdgeInsetsGeometry?) — Custom padding
- `semanticLabel` (String?) — Falls back to title

**Use When:** Multi-select lists with descriptions, settings with explanatory subtitles.
**Avoid When:** Bare checkbox -- use `OiCheckbox`. Single on/off -- use `OiSwitchTile`.
**Combine With:** `OiListTile`, `OiCheckbox`, `OiForm`

---

#### OiRadioTile
**Tags:** `radio`, `tile`, `settings`, `selection`
**Tier:** Component

A list tile with an `OiRadio` indicator as its trailing widget. Tapping anywhere on the tile selects this option. Generic type `T` identifies the option value.

**Key Parameters:**
- `title` (String, required) — Primary text content
- `value` (T, required) — The value this tile represents
- `groupValue` (T?, required) — Currently selected value in the radio group
- `onChanged` (ValueChanged\<T\>, required) — Selection callback
- `subtitle` (String?) — Secondary text below title
- `leading` (Widget?) — Widget at the start of the row
- `enabled` (bool, default: true)
- `dense` (bool, default: false) — Reduced vertical padding
- `contentPadding` (EdgeInsetsGeometry?) — Custom padding
- `semanticLabel` (String?) — Falls back to title

**Use When:** Radio selection lists with descriptive labels, settings with explanatory subtitles.
**Avoid When:** Simple radio group -- use `OiRadio`. Many options -- use `OiSelect`.
**Combine With:** `OiListTile`, `OiRadio`, `OiForm`

---

#### OiSegmentedControl
**Tags:** `segmented`, `toggle`, `button-group`, `exclusive`
**Tier:** Component

An exclusive segment toggle that renders 2-5 options as connected buttons. Exactly one segment is selected at a time. Renders as a horizontal row of connected segments sharing a common border. Supports keyboard navigation (Tab to focus, arrow keys to move selection).

**Key Parameters:**
- `segments` (List\<OiSegment\<T\>\>, required) — 2-5 segment entries
- `selected` (T, required) — Currently selected segment value
- `onChanged` (ValueChanged\<T\>, required) — Selection callback
- `enabled` (bool, default: true) — Whether the entire control is interactive
- `size` (OiSegmentedControlSize, default: medium) — small(28dp)/medium(36dp)/large(44dp)
- `expand` (bool, default: false) — Equal-width segments filling available space
- `semanticLabel` (String?) — Accessibility label for the group

**Companion Models:**
- `OiSegment<T>` — `value` (T), `label` (String), `icon` (IconData?), `enabled` (bool), `semanticLabel` (String?)
- `OiSegmentedControlSize` — Enum: `small`, `medium`, `large`

**Use When:** Switching between 2-5 mutually exclusive views (Day/Week/Month, List/Grid, Tab-like toggles).
**Avoid When:** More than 5 options -- use `OiTabs` or `OiSelect`. Non-exclusive toggles -- use `OiButtonGroup`.
**Combine With:** `OiPage`, `OiSection`, `OiTabView`

---

#### OiDatePickerField
**Tags:** `date`, `picker`, `field`, `form`, `calendar`
**Tier:** Component

A date input field that displays a formatted date and opens an `OiDatePicker` dialog when tapped. Renders an `OiInputFrame` with a read-only display and trailing calendar icon. Supports form validation when `validator` is provided.

**Key Parameters:**
- `value` (DateTime?) — Currently selected date
- `onChanged` (ValueChanged\<DateTime?\>?) — Selection/clear callback
- `minDate` (DateTime?) — Earliest selectable date
- `maxDate` (DateTime?) — Latest selectable date
- `selectableDayPredicate` (bool Function(DateTime)?) — Per-day enable predicate
- `label` (String?) — Label above the input frame
- `hint` (String?) — Hint below the input frame
- `placeholder` (String?) — Placeholder text (default: 'Select date')
- `error` (String?) — Manual error (takes precedence over validator)
- `dateFormat` (String?) — Date format pattern (default: 'MMM d, yyyy')
- `clearable` (bool, default: false) — Show clear icon when value is set
- `enabled` (bool, default: true)
- `readOnly` (bool, default: false)
- `validator` (String? Function(DateTime?)?) — Form validation
- `onSaved` (void Function(DateTime?)?) — Called by Form.save()
- `autovalidateMode` (AutovalidateMode?)
- `semanticLabel` (String?)

**Use When:** Date selection in forms, filters, scheduling UIs where the field itself is a read-only display that opens a calendar dialog.
**Avoid When:** Inline date editing -- use `OiDateInput`. Inline editable cells -- use `OiEditableDate`.
**Combine With:** `OiForm`, `OiDatePicker`, `OiDateRangePickerField`, `OiTimePickerField`

---

#### OiDateRangePickerField
**Tags:** `date-range`, `picker`, `field`, `form`, `filter`
**Tier:** Component

A date range input field that opens a dialog with optional preset chips and an `OiDatePicker` in range mode. Displays the selected range formatted as "Mar 1 - Mar 23, 2026". Dialog contains preset chips (Today, Last 7 days, etc.), a calendar, and Cancel/Apply buttons.

**Key Parameters:**
- `startDate` (DateTime?) — Start of selected range
- `endDate` (DateTime?) — End of selected range
- `onChanged` (void Function(DateTime start, DateTime end)?) — Selection callback
- `minDate` (DateTime?) — Earliest selectable date
- `maxDate` (DateTime?) — Latest selectable date
- `label` (String?) — Label above the input frame
- `hint` (String?) — Hint below the input frame
- `error` (String?) — Manual error
- `dateFormat` (String?) — Date format pattern (default: 'MMM d, yyyy')
- `clearable` (bool, default: false) — Show clear icon
- `enabled` (bool, default: true)
- `presets` (List\<OiDateRangePreset\>?) — Custom presets (defaults to `OiDateRangePreset.defaults`)
- `showPresets` (bool, default: true) — Whether to show preset chips
- `validator` (String? Function((DateTime, DateTime)?)?) — Form validation
- `onSaved` (void Function((DateTime, DateTime)?)?) — Called by Form.save()
- `autovalidateMode` (AutovalidateMode?)
- `semanticLabel` (String?)

**Companion Model:**
- `OiDateRangePreset` — `label` (String), `resolve` (() => (DateTime, DateTime)), `icon` (IconData?)
  - Built-in presets: `.today`, `.last7Days`, `.last30Days`, `.thisWeek`, `.thisMonth`, `.lastMonth`, `.thisYear`
  - `.defaults` — List of all built-in presets

**Use When:** Date range filtering (reports, analytics, logs), booking date ranges.
**Avoid When:** Single date selection -- use `OiDatePickerField`. Inline date range editing -- use two `OiDateInput` widgets.
**Combine With:** `OiFilterBar`, `OiForm`, `OiDatePickerField`, `OiDatePicker`

---

#### OiTimePickerField
**Tags:** `time`, `picker`, `field`, `form`, `clock`
**Tier:** Component

A time input field that displays a formatted time and opens an `OiTimePicker` dialog when tapped. Renders an `OiInputFrame` with a read-only display and trailing clock icon. Supports 24-hour and 12-hour format.

**Key Parameters:**
- `value` (OiTimeOfDay?) — Currently selected time
- `onChanged` (ValueChanged\<OiTimeOfDay?\>?) — Selection/clear callback
- `minTime` (OiTimeOfDay?) — Earliest selectable time (reserved for future)
- `maxTime` (OiTimeOfDay?) — Latest selectable time (reserved for future)
- `minuteInterval` (int, default: 1) — Minute granularity (reserved for future)
- `label` (String?) — Label above the input frame
- `hint` (String?) — Hint below the input frame
- `placeholder` (String?) — Placeholder text (default: 'Select time')
- `error` (String?) — Manual error (takes precedence over validator)
- `use24Hour` (bool, default: true) — 24h (14:30) vs 12h (2:30 PM)
- `clearable` (bool, default: false) — Show clear icon when value is set
- `enabled` (bool, default: true)
- `validator` (String? Function(OiTimeOfDay?)?) — Form validation
- `onSaved` (void Function(OiTimeOfDay?)?) — Called by Form.save()
- `autovalidateMode` (AutovalidateMode?)
- `semanticLabel` (String?)

**Use When:** Time selection in forms, scheduling UIs where the field opens a time picker dialog.
**Avoid When:** Inline time editing -- use `OiTimeInput`. Combined date+time -- use `OiDateTimeInput`.
**Combine With:** `OiForm`, `OiTimePicker`, `OiDatePickerField`

---

#### OiClockDial
**Tags:** `time`, `picker`, `clock`, `dial`, `touch`
**Tier:** Component

A clock face for picking a time of day with taps: the hour on the outer ring (12 and 1–11) or the inner one (00 and 13–23), then the face turns to minutes; a tap on a minute (steps of five, drag for the exact one) reports the time. A readout above the face shows the time and switches between the two faces when tapped. The pick is marked with the primary fill; the digits use the code face.

**Key Parameters:**
- `onChanged` (ValueChanged\<OiTimeOfDay\>, required) — Called once a minute is picked
- `value` (OiTimeOfDay?) — The time to start from (default: 9:00)
- `labels` (OiClockDialLabels) — Screen reader names of the two faces (`hours`, `minutes`)
- `size` (double, default: 240) — The face's diameter

**Use When:** Picking a time by touch, inside a popover or a dialog next to a calendar; reminders, alarms.
**Avoid When:** Typing is quicker (desktop forms) -- use `OiTimeInput`. A field that opens a dialog -- use `OiTimePickerField`.
**Combine With:** `OiPopover`, `OiDatePicker`, `OiDialog`

---

#### [ADMIN] OiArrayInput
**Tags:** `input`, `array`, `repeatable`, `dynamic-fields`, `form`, `list-input`
**Tier:** Component

Repeatable form field group. Add/remove/reorder rows.

**Key Parameters:**
- `label` (String, required)
- `items` (List<T>, required)
- `itemBuilder` (Widget Function(T, int, ValueChanged<T>), required)
- `createEmpty` (T Function(), required)
- `onChange` (ValueChanged<List<T>>?)
- `reorderable` (bool, default: true)
- `addable` / `removable` (bool, default: true)
- `minItems` / `maxItems` (int?)
- `addLabel` (String, default: 'Add')
- `error` (String?)

**Use When:** Multiple addresses, phone numbers, line items, ingredients, any repeatable field group.
**Combine With:** OiForm

---

### COMPONENTS — Inputs (Utility)

---

#### OiSelectScope
**Tags:** `select`, `dropdown`, `scope`, `mutual-exclusion`, `utility`
**Tier:** Component

Wraps a subtree to ensure only one `OiSelect` dropdown is open at a time. When a new select opens, any previously open one closes automatically.

**Key Parameters:**
- `child` (Widget, required)

**Static Method:** `OiSelectScopeNotifier? of(BuildContext context)` — Access the notifier

**Use When:** Forms or layouts with multiple `OiSelect` / `OiFormSelect` widgets side by side.
**Avoid When:** Single select inputs — mutual exclusion is unnecessary.

---

### COMPONENTS — Inputs (Admin)

---

#### [ADMIN] OiCouponInput
**Tags:** `coupon`, `discount`, `promo`, `voucher`, `shop`
**Tier:** Component

Coupon/discount code input with Apply button and success/error feedback.

**Key Parameters:**
- `label` (String, required)
- `onApply` (Future<OiCouponResult> Function(String), required) — Returns `{valid, message, discountAmount}`
- `onRemove` (VoidCallback?)
- `appliedCode` (String?)
- `loading` (bool, default: false)

**Use When:** Cart/checkout for discount codes.
**Combine With:** OiCartPanel, OiCheckout

---

### COMPONENTS — Inputs (Shop)

---

#### [SHOP] OiQuantitySelector
**Tags:** `quantity`, `stepper`, `counter`, `amount`, `shop`, `cart`
**Tier:** Component

Compact number stepper for product quantities. Minus/value/plus layout.

**Key Parameters:**
- `value` (int, required)
- `label` (String, required)
- `onChange` (ValueChanged<int>?)
- `min` (int, default: 1)
- `max` (int, default: 99)
- `compact` (bool, default: false)
- `suffix` (String?) — Localized quantity unit, also included in semantics
- `disabled` (bool, default: false)

**Use When:** Cart item quantities, product detail add-to-cart.
**Combine With:** OiCartItemRow, OiShopProductDetail
**Avoid When:** General number input — use OiNumberInput.

---

#### [SHOP] OiAddressForm
**Tags:** `address`, `form`, `shipping`, `billing`, `location`, `shop`
**Tier:** Component

Standardized address form (name, company, address lines, city, state, postal, country, phone).

**Key Parameters:**
- `label` (String, required)
- `initialValue` (OiAddressData?)
- `onChange` (ValueChanged<OiAddressData>?)
- `onSubmit` (ValueChanged<OiAddressData>?)
- `countries` (List<OiCountryOption>?) — Each has `code`, `name`, `states`
- `showCompany` / `showPhone` / `showName` (bool, default: true)
- `readOnly` (bool, default: false)
- `error` (String?)

**Use When:** Checkout shipping/billing, user profile address.
**Combine With:** OiCheckout, OiForm

---

#### [SHOP] OiShippingMethodPicker
**Tags:** `shipping`, `delivery`, `method`, `picker`, `shop`
**Tier:** Component

Radio-style selector for shipping methods with label, price, and delivery estimate.

**Key Parameters:**
- `methods` (List<OiShippingMethod>, required) — Each has `key`, `label`, `description`, `price`, `estimatedDelivery`, `icon`
- `label` (String, required)
- `selectedKey` (Object?)
- `onSelect` (ValueChanged<OiShippingMethod>?)
- `loading` (bool, default: false)

**Use When:** Checkout shipping step.
**Combine With:** OiCheckout

---

#### [SHOP] OiPaymentMethodPicker
**Tags:** `payment`, `method`, `credit-card`, `picker`, `shop`
**Tier:** Component

Selector for payment methods (credit card, PayPal, bank transfer, saved cards).

**Key Parameters:**
- `methods` (List<OiPaymentMethod>, required) — Each has `key`, `label`, `icon`, `lastFour`, `expiryDate`, `logo`
- `label` (String, required)
- `selectedKey` (Object?)
- `onSelect` (ValueChanged<OiPaymentMethod>?)
- `addNewCard` (Widget?)

**Use When:** Checkout payment step.
**Combine With:** OiCheckout

---

#### [SHOP] OiPaymentOption
**Tags:** `payment`, `option`, `row`, `radio`, `shop`
**Tier:** Component

A single selectable payment-method row. Used inside `OiPaymentMethodPicker`, or on its own.

**Key Parameters:**
- `method` (OiPaymentMethod, required) — The payment method to show
- `label` (String, required) — Accessibility label
- `selected` (bool, default: false)
- `onSelect` (VoidCallback?)

---

#### [SHOP] OiShippingOption
**Tags:** `shipping`, `option`, `row`, `radio`, `shop`
**Tier:** Component

A single selectable shipping-method row (name, price, ETA). Used inside `OiShippingMethodPicker`.

**Key Parameters:**
- `method` (OiShippingMethod, required) — The shipping method to show
- `label` (String, required) — Accessibility label
- `selected` (bool, default: false)
- `onSelect` (VoidCallback?)
- `currencyCode` (String, default: 'EUR')

---

### COMPONENTS — Interaction

---

#### OiSelectionOverlay
**Tags:** `selection`, `rubber-band`, `multi-select`, `lasso`
**Tier:** Component

Rubber-band selection rectangle for multi-select in list/grid.

---

#### OiKbd
**Tags:** `keyboard`, `shortcut`, `key`, `hotkey`, `keybinding`, `display`
**Tier:** Component

Displays a sequence of keyboard keys as styled chips with platform-specific glyph mapping (e.g. `meta` renders as `⌘` on Apple, `Ctrl` elsewhere).

**Key Parameters:**

- `keys` (List\<String\>, required) — Logical key names to display
- `combineKeys` (bool, default: false) — One cap for the whole shortcut: glyphs run together (`⌘K`), a word key is joined with a plus (`Ctrl+K`)

**Recognised Keys (case-insensitive):** `meta`/`cmd`, `ctrl`, `shift`, `alt`/`option`, `enter`, `tab`, `esc`, `backspace`, `delete`, `up`, `down`, `left`, `right`, `space`. Unrecognised strings pass through capitalised.

**Usage:**
```dart
OiKbd(keys: const ['meta', 'shift', 'K'])
// Apple:  ⌘  ⇧  K
// Other: Ctrl Shift K
```

**Use When:** Keyboard shortcut hints in menus, tooltips, command palettes, documentation.
**Combine With:** `OiCommandBar`, `OiMenuBar`, `OiTooltip`, `OiShortcutScope`

---

### COMPONENTS — Navigation

---

#### OiAccountSwitcher
**Tags:** `account`, `switcher`, `workspace`, `organization`, `tenant`, `multi-account`, `dropdown`
**Tier:** Component

Generic workspace/org/account selector dropdown. Changes entire app context.

**Key Parameters:**
- `accounts` (List\<T\>, required) — All available accounts
- `activeAccount` (T, required) — Currently active
- `onSelect` (ValueChanged\<T\>, required) — Selection callback
- `label` (String, required) — Accessibility
- `labelOf` (String Function(T)?) — Display name
- `avatarOf` (String Function(T)?) — Avatar initials/URL
- `descriptionOf` (String Function(T)?) — Subtitle per account
- `onAddAccount` (VoidCallback?) — "Add account" action
- `searchable` (bool, default: false) — Search field in dropdown
- `compact` (bool, default: false) — Avatar-only trigger

**Theme:** `context.components.accountSwitcher` -> `OiAccountSwitcherThemeData`

**Use When:** Multi-tenant SaaS, workspace switching, organization selectors.
**Avoid When:** User profile actions — use `OiUserMenu`. Simple dropdowns — use `OiSelect`.
**Combine With:** `OiAppShell`, `OiSidebar`, `OiAvatar`

---

#### OiActionBar
**Tags:** `toolbar`, `actions`, `contextual`, `entity`, `bar`, `quick-actions`
**Tier:** Component

Contextual action toolbar for single-entity operations (email actions, document toolbar).

**Key Parameters:**
- `actions` (List\<OiActionBarItem\>, required) — Primary visible buttons
- `label` (String, required) — Accessibility
- `overflowActions` (List\<OiActionBarItem\>?) — Behind "more" menu
- `leading` (Widget?) — Before actions
- `trailing` (Widget?) — After actions
- `style` (OiActionBarStyle, default: flat) — flat/surface/outlined/elevated
- `showLabels` (bool?) — Show text labels (auto: show on expanded, hide on compact)
- `separator` (bool, default: false) — Dividers between action groups

**Companion:** `OiActionBarItem` — icon, label, semanticLabel, onTap, enabled, toggled, variant, loading, confirm

**Theme:** `context.components.actionBar` -> `OiActionBarThemeData`

**Use When:** Email toolbars, document actions, CMS toolbars, record detail pages.
**Avoid When:** Multi-select — use `OiBulkBar`. Navigation — use `OiBottomBar`/`OiSidebar`.
**Combine With:** `OiDetailView`, `OiCard`, `OiSliverHeader`

---

#### OiIndexBar
**Tags:** `index`, `alphabet`, `sidebar`, `jump`, `scroll`, `A-Z`, `fast-scroll`
**Tier:** Component

Vertical alphabet/index sidebar for fast jumping in grouped lists.

**Named Constructors:**
- `OiIndexBar(labels:, onLabelSelected:, semanticLabel:)` — Custom labels
- `OiIndexBar.alphabet(onLabelSelected:, semanticLabel:, includeHash:)` — A-Z + #

**Key Parameters:**
- `activeLabel` (String?) — Highlighted label
- `availableLabels` (Set\<String\>?) — Labels with content; others dimmed
- `size` (OiIndexBarSize, default: medium) — small/medium/large

**Theme:** `context.components.indexBar` -> `OiIndexBarThemeData`

**Use When:** Alongside `OiGroupedList` for fast navigation in alphabetical lists.
**Avoid When:** Short lists (< 50 items).
**Combine With:** `OiGroupedList`, `OiGroupedListController.scrollToGroup()`

---

#### OiWeekStrip
**Tags:** `calendar`, `week`, `strip`, `date`, `selector`, `compact`, `schedule`, `horizontal`
**Tier:** Component

Compact horizontal 7-day week selector for date-oriented interfaces.

**Key Parameters:**
- `selectedDate` (DateTime, required) — Currently selected date
- `onDateSelected` (ValueChanged\<DateTime\>, required) — Day tap callback
- `label` (String, required) — Accessibility
- `eventCounts` (Map\<DateTime, int\>?) — Days with events show dot
- `firstDayOfWeek` (int, default: DateTime.monday)
- `firstDate`/`lastDate` (DateTime?) — Navigation constraints
- `showNavigation` (bool, default: true) — Prev/next arrows
- `showMonth` (bool, default: true) — Month name label
- `todayLabel` (String?) — "Today" jump button
- `compact` (bool, default: false) — Smaller cells

**Theme:** `context.components.weekStrip` -> `OiWeekStripThemeData`

**Use When:** Daily planners, schedulers, booking UIs, fitness trackers.
**Avoid When:** Full calendar — use `OiCalendar`. Date input — use `OiDateInput`.
**Combine With:** `OiGroupedList`, `OiPage`, `OiSliverHeader`

---

#### OiAccordion
**Tags:** `accordion`, `collapse`, `expand`, `faq`, `section`
**Tier:** Component

Collapsible sections.

**Key Parameters:**
- `sections` (List<OiAccordionSection>, required) — Each has `title`, `content`, `initiallyExpanded`
- `allowMultiple` (bool, default: false)
- `settingsDriver` / `settingsKey` / `settingsNamespace` — Persistence

**Use When:** FAQ sections, settings groups, collapsible content areas.

---

#### OiBottomBar
**Tags:** `navigation`, `bottom-bar`, `mobile`, `tab-bar`, `app-bar`
**Tier:** Component

Mobile bottom navigation bar.

**Key Parameters:**
- `items` (List<OiNavigationItem>, required) — Each has `icon`, `label`, `activeIcon`, `badge`
- `currentIndex` (int, required)
- `onTap` (ValueChanged<int>, required)
- `style` (OiBottomBarStyle, default: fixed) — fixed/shifting/labeled/iconOnly
- `floatingAction` (Widget?) — FAB
- `showLabels` (bool, default: true)
- `landscapeMode` (OiBottomBarLandscapeMode, default: compact) — compact/rail/hidden

**Use When:** Mobile app navigation (3-5 tabs).
**Avoid When:** Desktop — use `OiSidebar` or `OiTabs`. Responsive apps — use `OiResponsiveShell` instead.

---

#### OiBreadcrumbs
**Tags:** `navigation`, `breadcrumb`, `path`, `hierarchy`, `trail`
**Tier:** Component

Navigation breadcrumb trail.

**Key Parameters:**
- `items` (List<OiBreadcrumbItem>, required) — Each has `label`, `onTap`
- `separator` (String, default: '/')
- `maxVisible` (int?) — Collapse middle items if too many

**Use When:** Page hierarchy navigation. Admin pages. Detail pages.

---

#### OiDatePicker
**Tags:** `picker`, `date`, `calendar`, `month`, `year`
**Tier:** Component

Calendar UI for date selection with month/year navigation.

**Static Method:**

```dart
/// Shows date picker in dialog, returns selected date.
static Future<DateTime?> OiDatePicker.show(
  BuildContext context, {
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  String semanticLabel,
})
```

---

#### OiMonthPicker
**Tags:** `picker`, `month`, `year`, `date`
**Tier:** Component

Wheel-style month and year picker. The value is an `OiMonth(year, month)`.

**Key Parameters:**
- `value` (OiMonth?) — Selected month
- `onChanged` (ValueChanged<OiMonth>?) — Fires on selection
- `minYear` (int, default: 1900)
- `maxYear` (int, default: 2100)

Also available as a dialog: `OiMonthPicker.show(context, ...)` returns `Future<OiMonth?>`.

---

#### OiCalendarWeekPicker
**Tags:** `picker`, `week`, `calendar`, `iso-week`
**Tier:** Component

ISO week picker. The value is an `OiCalendarWeek(week, year)`.

**Key Parameters:**
- `value` (OiCalendarWeek?) — Selected week
- `onChanged` (ValueChanged<OiCalendarWeek>?) — Fires on selection
- `highlightedWeeks` (Set<OiCalendarWeek>?) — Weeks to emphasize
- `weekFormatter` (String Function(OiCalendarWeek)?) — Custom label builder

Also available as a dialog: `OiCalendarWeekPicker.show(context, ...)`.

---

#### OiTimePicker
**Tags:** `picker`, `time`, `hours`, `minutes`
**Tier:** Component

Time selection with hours/minutes/seconds.

**Static Method:**

```dart
/// Shows time picker in dialog, returns selected time.
static Future<OiTimeOfDay?> OiTimePicker.show(
  BuildContext context, {
  OiTimeOfDay? initialTime,
  bool use24Hour,
  String semanticLabel,
})
```

---

#### OiDrawer
**Tags:** `navigation`, `drawer`, `side-panel`, `menu`, `mobile`
**Tier:** Component

Side drawer (left/right).

**Key Parameters:**
- `child` (Widget, required)
- `open` (bool, required)
- `width` (double, default: 280)
- `onClose` (VoidCallback?)

**Use When:** Mobile navigation menu.
**Avoid When:** Desktop sidebar — use `OiSidebar`. Slide-in panels — use `OiPanel` or `OiSheet`.

---

#### OiEmojiPicker
**Tags:** `picker`, `emoji`, `reaction`, `smiley`
**Tier:** Component

Emoji selector with search and category tabs.

---

#### OiTabs
**Tags:** `navigation`, `tabs`, `tab-bar`, `switch`, `view`
**Tier:** Component

Horizontal tab navigation.

**Key Parameters:**
- `tabs` (List<OiTabItem>, required) — Each has `label`, `icon`, `badge`
- `selectedIndex` (int, required)
- `onSelected` (ValueChanged<int>, required)
- `indicatorStyle` (OiTabIndicatorStyle, default: underline) — underline/filled/pill
- `scrollable` (bool, default: false)
- `content` (Widget?) — Auto-switch content per tab
- Persistence params: `settingsDriver`, `settingsKey`, `settingsNamespace`

**Theme:** `context.components.tabs` -> `OiTabsThemeData`

**Use When:** Switching between views/sections on the same page.
**Combine With:** `OiPage`, `OiSection`, `OiTabView`

---

#### OiTabView
**Tags:** `tabs`, `tab-view`, `content`, `switching`, `swipe`
**Tier:** Component

A tab bar with integrated content switching, lazy loading, and swipe support. Combines `OiTabs` (the tab bar) with a content area that displays the widget built by the selected `OiTabViewItem.builder`. Supports uncontrolled (manages own state) and controlled (parent manages state) modes.

**Key Parameters:**
- `tabs` (List\<OiTabViewItem\>, required) — Tab definitions with builders
- `initialIndex` (int, default: 0) — Initial tab for uncontrolled mode
- `onTabChanged` (ValueChanged\<int\>?) — Tab selection callback
- `indicatorStyle` (OiTabIndicatorStyle, default: underline) — underline/filled/pill
- `scrollable` (bool, default: false) — Scrollable tab bar
- `tabBarPadding` (EdgeInsetsGeometry?) — Padding around the tab bar
- `keepAlive` (bool, default: false) — Retain all tab content via IndexedStack
- `swipeable` (bool, default: true) — Horizontal swipe to switch tabs
- `animationDuration` (Duration?) — Content transition duration
- `semanticLabel` (String?) — Accessibility label

**Named Constructors:**
- `.controlled(tabs:, selectedIndex:, onTabChanged:, ...)` — Parent manages selection state

**Companion Model:**
- `OiTabViewItem` — `label` (String), `builder` (WidgetBuilder), `icon` (IconData?), `badge` (String?), `enabled` (bool)

**Use When:** Tabbed content pages where you want tab bar + content switching in one widget. Replaces manual `OiTabs` + content switching boilerplate.
**Avoid When:** Tab bar without content area -- use `OiTabs` directly. Complex page-level navigation -- use `OiBottomBar` or `OiSidebar`.
**Combine With:** `OiPage`, `OiSection`, `OiTabs`

---

#### OiNavigationRail
**Tags:** `navigation`, `rail`, `vertical`, `desktop`, `sidebar-lite`
**Tier:** Component

Compact vertical navigation rail. Lighter alternative to `OiSidebar` for apps with fewer navigation items.

**Key Parameters:**
- `items` (List<OiNavigationItem>, required) — Navigation destinations
- `currentIndex` (int, required)
- `onTap` (ValueChanged<int>, required)
- `leading` (Widget?) — Widget above items (e.g., logo)
- `trailing` (Widget?) — Widget below items (e.g., settings)
- `width` (double, default: 72)
- `labelBehavior` (OiRailLabelBehavior, default: all) — all/selected/none
- `groupAlignment` (double, default: -1.0) — Vertical alignment of items
- `backgroundColor` (Color?)
- `indicatorColor` (Color?)
- `indicatorShape` (ShapeBorder?)
- `elevation` (double?)
- `semanticLabel` (String?)

**Theme:** `context.components.navigationRail` -> `OiNavigationRailThemeData`

**Use When:** Desktop/tablet vertical navigation with 3-7 items.
**Avoid When:** Mobile — use `OiBottomBar`. Full sidebar with sections — use `OiSidebar`.
**Combine With:** `OiNavigationItem`, `OiResponsiveShell`, `OiPage`

---

#### OiSliverHeader
**Tags:** `header`, `sliver`, `sticky`, `appbar`, `scroll`, `toolbar`
**Tier:** Component

Sticky scroll header using `SliverPersistentHeaderDelegate`. Collapses/expands on scroll within `CustomScrollView`.

**Key Parameters:**
- `leading` (Widget?) — Back button or icon
- `title` (Widget?)
- `subtitle` (Widget?)
- `trailing` (Widget?)
- `actions` (List<Widget>, default: [])
- `pinned` (bool, default: true)
- `floating` (bool, default: false)
- `snap` (bool, default: false)
- `expandedHeight` (double?)
- `collapsedHeight` (double?)
- `backgroundColor` (Color?)
- `foregroundColor` (Color?)
- `elevation` (double?)
- `border` (OiBorderStyle?)
- `flexibleSpace` (Widget?) — Content shown when expanded
- `centerTitle` (bool, default: false)
- `titleSpacing` (double?)
- `toolbarHeight` (double, default: 56)
- `semanticLabel` (String?)

**Named Constructors:**
- `.simple(title:, onBack:)` — Basic header with back button
- `.large(title:, subtitle:, expandedHeight:)` — Large expanding title
- `.hero(flexibleSpace:, expandedHeight:)` — Hero image/content header

**Theme:** `context.components.sliverHeader` -> `OiSliverHeaderThemeData`

**Use When:** Scroll-aware headers in `CustomScrollView`. Detail pages with collapsing headers.
**Avoid When:** Static page headers — use `OiSection` with `OiLabel.h1()`.
**Combine With:** `OiSliverList`, `OiSliverGrid`, `OiBackButton`, `CustomScrollView`

---

#### OiBackButton
**Tags:** `back`, `navigation`, `button`, `header`
**Tier:** Component

RTL-aware back navigation button. Automatically mirrors arrow direction for right-to-left locales.

**Key Parameters:**
- `onPressed` (VoidCallback?) — Back action (defaults to Navigator.pop)
- `color` (Color?)
- `size` (double, default: 24)
- `semanticLabel` (String, default: 'Back')

**Use When:** Back navigation in headers, detail pages.
**Combine With:** `OiSliverHeader`, `OiPage`

---

#### OiPageIndicator
**Tags:** `indicator`, `dots`, `page`, `carousel`, `pagination`
**Tier:** Component

Dot indicators for paged content (carousels, onboarding, image galleries).

**Key Parameters:**
- `count` (int, required) — Total pages
- `current` (int, required) — Active page index
- `color` (Color?) — Inactive dot color
- `activeColor` (Color?) — Active dot color
- `size` (double, default: 8)
- `activeSize` (double?) — Active dot size (for asymmetric indicators)
- `spacing` (double, default: 8)
- `semanticLabel` (String?)

**Named Constructors:**
- `.pill()` — Pill-shaped active indicator instead of dot

**Use When:** Page indicators for carousels, onboarding flows, image galleries.
**Combine With:** `PageView`, `OiProductGallery`, `OiWizard`

---

#### OiScrollToTop
**Tags:** `scroll`, `fab`, `floating`, `scroll-to-top`
**Tier:** Component

Floating scroll-to-top button that appears after scrolling past a threshold.

**Key Parameters:**
- `controller` (ScrollController, required) — Scroll controller to monitor
- `child` (Widget, required) — Scrollable content
- `threshold` (double, default: 200) — Scroll offset before button appears
- `button` (Widget?) — Custom button widget
- `alignment` (Alignment, default: bottomRight)
- `padding` (EdgeInsetsGeometry?)
- `semanticLabel` (String, default: 'Scroll to top')

**Use When:** Long scrollable pages where users need quick access to the top.
**Combine With:** `OiVirtualList`, `OiPage`, `OiListView`

---

#### OiRefreshIndicator
**Tags:** `refresh`, `pull-to-refresh`, `scroll`, `loading`, `gesture`
**Tier:** Component

Pull-to-refresh wrapper using `OiProgress.circular`. Non-Material replacement for Flutter's `RefreshIndicator`.

**Key Parameters:**
- `child` (Widget, required) — Scrollable content
- `onRefresh` (Future<void> Function(), required) — Refresh callback
- `color` (Color?)
- `backgroundColor` (Color?)
- `displacement` (double, default: 40)
- `edgeOffset` (double, default: 0)
- `triggerDistance` (double, default: 100)
- `indicatorSize` (double, default: 40)
- `strokeWidth` (double?)
- `semanticLabel` (String?)
- `notificationPredicate` (bool Function(ScrollNotification)?)

**Theme:** `context.components.refreshIndicator` -> `OiRefreshIndicatorThemeData`

**Use When:** Pull-to-refresh on scrollable content.
**Avoid When:** Desktop-only apps — use a refresh button instead.
**Combine With:** `OiVirtualList`, `OiListView`, `OiPage`

---

### COMPONENTS — Navigation (Admin)

---

#### [ADMIN] OiPagination
**Tags:** `pagination`, `page`, `navigation`, `list`, `data`
**Tier:** Component

Standalone pagination control — page numbers, prev/next, per-page selector, total count. Extracted from OiTable for use outside tables.

**Key Parameters:**
- `totalItems` (int, required)
- `currentPage` (int, required)
- `label` (String, required)
- `perPage` (int, default: 25)
- `perPageOptions` (List<int>, default: [10, 25, 50, 100])
- `onPageChange` (ValueChanged<int>?)
- `onPerPageChange` (ValueChanged<int>?)
- `showPerPage` (bool, default: true)
- `showTotal` (bool, default: true)
- `showFirstLast` (bool, default: true)
- `siblingCount` (int, default: 1)
- `variant` (OiPaginationVariant, default: pages) — pages/compact

**Factory Constructors:**
- `.loadMore(loadedCount:, totalItems:, label:, onLoadMore:, loading:)` — "Load more" button variant

**Use When:** Paginated data outside OiTable (card grids, activity feeds).
**Combine With:** OiListView, OiResourcePage
**Avoid When:** Inside OiTable — use its built-in pagination.

---

#### [ADMIN] OiSortButton
**Tags:** `sort`, `order`, `ascending`, `descending`, `dropdown`
**Tier:** Component

Dropdown button for sorting non-table lists. Shows current sort field and direction.

**Key Parameters:**
- `options` (List<OiSortOption>, required) — Each has `field`, `label`, `direction`
- `currentSort` (OiSortOption, required)
- `label` (String, required)
- `onSortChange` (ValueChanged<OiSortOption>?)

**OiSortDirection enum:** asc, desc

**Use When:** Sorting card grids, activity feeds, any non-table list.
**Combine With:** OiListView, OiFilterBar
**Avoid When:** Inside OiTable — use column sort headers.

---

#### [ADMIN] OiExportButton
**Tags:** `export`, `download`, `csv`, `xlsx`, `json`, `pdf`
**Tier:** Component

Data export button. Single format = direct button. Multiple formats = split dropdown.

**Key Parameters:**
- `label` (String, required)
- `onExport` (Future<void> Function(OiExportFormat), required)
- `formats` (List<OiExportFormat>, default: [csv]) — csv/xlsx/json/pdf
- `loading` (bool, default: false)

**Use When:** Data export from tables, lists, reports.
**Combine With:** OiTable, OiListView, OiBulkBar

---

#### [ADMIN] OiThemeToggle
**Tags:** `theme`, `dark-mode`, `light-mode`, `toggle`, `switch`
**Tier:** Component

Toggle between light/dark/system theme modes. Shows sun/moon/monitor icon.

**Key Parameters:**
- `currentMode` (ThemeMode, required)
- `onModeChange` (ValueChanged<ThemeMode>, required)
- `label` (String, default: 'Toggle theme')
- `showSystemOption` (bool, default: true)

**Use When:** App header/toolbar for theme switching.
**Combine With:** OiAppShell, OiUserMenu

---

#### [ADMIN] OiUserMenu
**Tags:** `user`, `menu`, `account`, `profile`, `dropdown`, `avatar`
**Tier:** Component

Avatar-triggered dropdown with user info and actions (profile, settings, logout).

**Key Parameters:**
- `label` (String, required)
- `userName` (String, required)
- `userEmail` (String?)
- `avatarUrl` (String?)
- `avatarInitials` (String?)
- `items` (List<OiMenuItem>, required)
- `header` (Widget?)

**Use When:** Top-right user account menu in any app.
**Combine With:** OiAppShell, OiAvatar, OiMenuItem

---

#### [ADMIN] OiLocaleSwitcher
**Tags:** `locale`, `language`, `i18n`, `internationalization`, `dropdown`
**Tier:** Component

Locale dropdown with flag emoji, language name, and code.

**Key Parameters:**
- `currentLocale` (Locale, required)
- `locales` (List<OiLocaleOption>, required) — Each has `locale`, `name`, `flagEmoji`
- `onLocaleChange` (ValueChanged<Locale>, required)
- `label` (String, default: 'Language')
- `showFlag` / `showCode` / `showName` (bool)

**Use When:** Multi-language apps.
**Combine With:** OiAppShell

---

### COMPONENTS — Navigation (Shop)

---

#### [SHOP] OiProductCard
**Tags:** `product`, `card`, `shop`, `e-commerce`, `catalog`, `grid`
**Tier:** Component

Product display card with image, name, price, rating, and actions.

**Key Parameters:**
- `product` (OiProductData, required)
- `label` (String, required)
- `onTap` (VoidCallback?) — Navigate to detail
- `onAddToCart` (VoidCallback?)
- `onWishlist` (VoidCallback?)
- `showRating` / `showAddToCart` (bool, default: true)
- `showWishlist` (bool, default: false)
- `variant` (OiProductCardVariant, default: vertical) — vertical/horizontal/compact

**Factory Constructors:**
- `.horizontal()` — Image left, details right (for list views)

**Use When:** Product grids, product listings, related products.
**Combine With:** OiGrid, OiListView, OiShopProductDetail (related)

---

#### [SHOP] OiCartItemRow
**Tags:** `cart`, `item`, `line-item`, `shop`, `quantity`, `row`
**Tier:** Component

Shopping cart line item row. Thumbnail, name, variant, quantity, total, remove.

**Key Parameters:**
- `item` (OiCartItem, required)
- `label` (String, required)
- `onQuantityChange` (ValueChanged<int>?)
- `onRemove` (VoidCallback?)
- `onTap` (VoidCallback?)
- `editable` (bool, default: true)
- `compact` (bool, default: false)
- `currencyCode` (String, default: 'EUR')

**Use When:** Cart views, checkout review, order confirmation.
**Combine With:** OiCartPanel, OiMiniCart, OiCheckout

---

#### [SHOP] OiOrderSummaryLine
**Tags:** `order`, `summary`, `subtotal`, `tax`, `total`, `shop`
**Tier:** Component

Summary row with label left and amount right (subtotal, discount, shipping, tax, total).

**Key Parameters:**
- `label` (String, required)
- `amount` (double, required)
- `currencyCode` (String?)
- `bold` (bool, default: false) — For total row
- `negative` (bool, default: false) — For discounts
- `loading` (bool, default: false) — Shimmer
- `subtitle` (String?) — e.g., coupon code

**Use When:** Cart summary, order summary, checkout.
**Combine With:** OiCartPanel, OiOrderSummary, OiCheckout

---

#### [SHOP] OiWishlistButton
**Tags:** `wishlist`, `heart`, `favorite`, `toggle`, `shop`
**Tier:** Component

Heart toggle button for adding/removing products from a wishlist.

**Key Parameters:**
- `label` (String, required) — Accessibility label
- `active` (bool, default: false) — Whether product is wishlisted
- `onToggle` (VoidCallback?) — Callback when toggled
- `loading` (bool, default: false) — Disabled with reduced opacity

**Visual States:** Active = filled red heart, hover = outlined red, inactive = outlined gray.

**Use When:** Product cards, product detail pages, wishlist management.
**Combine With:** OiProductCard, OiShopProductDetail

---

#### [SHOP] OiStockBadge
**Tags:** `stock`, `inventory`, `availability`, `badge`, `shop`
**Tier:** Component

Colored badge indicating product stock availability.

**Key Parameters:**
- `status` (OiStockStatus, required) — inStock/lowStock/outOfStock
- `label` (String, required) — Accessibility label
- `count` (int?) — Optional remaining quantity

**Factory Constructor:**
- `OiStockBadge.fromCount(stockCount:, label:, lowStockThreshold: 5)` — Derives status from count

**Color Mapping:** Green = inStock, amber = lowStock, red = outOfStock.

**Use When:** Product detail, product cards, inventory management.
**Combine With:** OiProductCard, OiShopProductDetail, OiDataGrid

---

### COMPONENTS — Overlays

---

#### OiContextMenu
**Tags:** `overlay`, `context-menu`, `right-click`, `long-press`, `menu`
**Tier:** Component

Right-click/long-press context menu with screen-edge clamping, animated entrance,
keyboard navigation, and recursive sub-menu support.

**Key Parameters:**

- `label` (String, required) — Accessibility label
- `child` (Widget, required) — Trigger widget
- `items` (List\<OiMenuItem\>, required) — Menu items
- `enabled` (bool, default: true) — Disable the trigger

**Companion:** `OiMenuItem` with `label`, `icon`, `shortcut`, `onTap`, `enabled`,
`checked`, `children` (sub-menus), `semanticLabel`, `destructive`.
Use `OiMenuDivider()` for visual separators.

**Theme:** `OiContextMenuThemeData` — `borderRadius`, `minWidth`, `maxWidth`,
`maxHeight`, `backgroundColor`, `borderColor`, `shadow`.

**Use When:** Context-specific actions on items.
**Combine With:** `OiTable` (row context menu), `OiFileExplorer`, `OiListTile`

---

#### OiDialog
**Tags:** `overlay`, `dialog`, `modal`, `popup`, `confirm`, `alert`
**Tier:** Component

Modal dialog with variants.

**Named Constructors:**
- `OiDialog.standard(label:)` — General purpose
- `OiDialog.alert(label:)` — Alert/info
- `OiDialog.confirm(label:)` — Confirmation
- `OiDialog.form(label:)` — Form dialog
- `OiDialog.fullScreen(label:)` — Full screen

**Key Parameters (all constructors):**
- `label` (String, required) — Accessibility label
- `title` (String?)
- `content` (Widget?)
- `actions` (List<Widget>?) — Footer buttons
- `onClose` (VoidCallback?)
- `dismissible` (bool, default: true)

**Static Methods:**
```dart
// Fire-and-forget (returns OiOverlayHandle)
OiDialog.show(context, label: '...', dialog: OiDialog.confirm(...));

// Async — returns Future<T?> (recommended for getting a result back)
final result = await OiDialog.showAsync<T>(context, label: '...', title: '...', content: widget, actions: [...]);
```

**Top-level function (recommended replacement for Material's `showDialog()`):**
```dart
/// Shows a modal dialog returning Future<T?>.
Future<T?> showOiDialog<T>(
  BuildContext context, {
  required Widget Function(BuildContext, void Function([T?]) close) builder,
  bool dismissible = true,
  String? semanticLabel,
})
```

> **Note:** `showOiDialog<T>()` is the recommended replacement for Material's `showDialog()`. The builder receives a `close` callback — call `close(result)` to dismiss and return a value.

**fullScreen enhancements:** `onSave: VoidCallback?`, `unsavedChanges: bool` — when `unsavedChanges` is true, scrim/Escape dismiss is suppressed

**Theme:** `context.components.dialog` -> `OiDialogThemeData`

**Use When:** User confirmation, forms, alerts, important info.
**Avoid When:** Non-blocking notifications — use `OiToast`. Side content — use `OiSheet`.

---

#### OiDialogShell
**Tags:** `dialog`, `modal`, `overlay`, `container`, `shell`
**Tier:** Component

Low-level dialog container for custom dialog layouts. Use when `OiDialog` variants are too opinionated and you need full control over dialog content.

**Key Parameters:**
- `child` (Widget, required) — Dialog content
- `width` (double?)
- `minWidth` (double?)
- `maxWidth` (double?)
- `maxHeight` (double?)
- `backgroundColor` (Color?)
- `borderRadius` (BorderRadius?)
- `elevation` (double?)
- `padding` (EdgeInsetsGeometry?)
- `semanticLabel` (String?)

**Static Methods:**
- `OiDialogShell.show<T>(context:, builder:)` — Shows dialog, returns `Future<T?>`

**Theme:** `context.components.dialogShell` -> `OiDialogShellThemeData`

**Use When:** Building fully custom dialog layouts that don't fit `OiDialog` variants.
**Avoid When:** Standard dialogs — use `OiDialog.standard()`, `.confirm()`, `.form()`, etc.
**Combine With:** Custom dialog content widgets

---

#### OiSnackBar
**Tags:** `snackbar`, `feedback`, `action`, `notification`, `overlay`
**Tier:** Component

Brief action feedback shown at bottom or top of screen. Lighter weight than `OiToast` for inline action feedback.

**Key Parameters:**
- `message` (String, required) — Feedback text
- `action` (Widget?)
- `actionLabel` (String?)
- `onAction` (VoidCallback?)
- `duration` (Duration, default: 4s)
- `onDismissed` (VoidCallback?)
- `leading` (Widget?)
- `backgroundColor` (Color?)
- `dismissible` (bool, default: true)
- `position` (OiSnackBarPosition, default: bottom) — bottom/top

**Static Methods:**
- `OiSnackBar.show(context, message:, actionLabel:, onAction:)` — Shows via overlay

**Use When:** Brief action feedback ("Item deleted", "Undo available").
**Avoid When:** Rich notifications — use `OiToast`. Critical alerts — use `OiDialog`.
**Combine With:** `OiButton`, `OiListView`

---

#### OiSheet
**Tags:** `overlay`, `sheet`, `bottom-sheet`, `side-sheet`, `panel`, `drawer`
**Tier:** Component

Bottom sheet / side sheet.

**Key Parameters:**
- `label` (String, required)
- `child` (Widget, required)
- `open` (bool, required)
- `onClose` (VoidCallback?)
- `side` (OiPanelSide, default: bottom) — top/bottom/left/right
- `size` (double?) — Height (for top/bottom) or width (for left/right)
- `dismissible` (bool, default: true)
- `dragHandle` (bool, default: false)
- `snapPoints` (List<double>?) — Snap heights for drag

**Static Methods:**

- `OiSheet.show(context, ...)` — Fire-and-forget, returns `OiOverlayHandle`
- `OiSheet.showAsync<T>(context, ...)` — Returns `Future<T?>` (new)

```dart
/// Shows sheet returning Future<T?>.
static Future<T?> OiSheet.showAsync<T>(
  BuildContext context, {
  required String label,
  required Widget Function(void Function([T?]) close) builder,
  OiPanelSide side,
  double? size,
  bool dismissible,
  bool dragHandle,
  List<double>? snapPoints,
})
```

> **Note:** Existing `OiSheet.show()` returns `OiOverlayHandle` (still available). `showAsync` is the new method for `Future<T?>` semantics.

**Theme:** `context.components.sheet` -> `OiSheetThemeData`

**Use When:** Detail panels, filters, forms on mobile.
**Avoid When:** Critical actions requiring attention — use `OiDialog`.

---

#### OiToast
**Tags:** `overlay`, `toast`, `notification`, `snackbar`, `message`, `feedback`
**Tier:** Component

Auto-dismissing notification.

**Key Parameters:**
- `message` (String, required)
- `level` (OiToastLevel, default: info) — info/success/warning/error
- `position` (OiToastPosition, default: bottomRight) — 6 positions
- `duration` (Duration?, default: 4s) — Null leaves expiry to the owner
- `pauseOnHover` (bool, default: true)
- `onPauseRequested` / `onResumeRequested` (VoidCallback?) — Pause/resume an owner's timer
- `dismissible` (bool, default: true) — Render a close button at the trailing edge
- `dismissLabel` (String?) — Localized dismiss button label; falls back to `labels.dismiss`
- `labels` (OiToastLabels) — Localized level icon names, dismiss button and container label, English by default
- `action` (Widget?) — Action button
- `onDismiss` (VoidCallback?)

**Static Method:** `OiToast.show(context, message: '...', level: OiToastLevel.success)`

**Queue/Handle:** Entries stack in insertion order within each requested position. Concurrent requests keep their own six-position anchors; adding/removing another group preserves surviving timer, hover and scroll state. Overflowing stacks scroll without dropping entries. Top stacks start at the oldest entry; bottom stacks start at the newest. This is not adaptive collision/overflow partitioning for groups sharing a horizontal anchor. The returned handle reflects close/expiry removal. `handle.dismiss()` removes immediately without animation or `onDismiss`; close/expiry callbacks run once, and queue cleanup still occurs if the callback throws (the exception propagates).

**Service Dismissal:** `OiOverlays.of(context).dismissAll()` immediately invalidates the handles belonging to that toast overlay and suppresses pending close/expiry callbacks. The next `show` drops the old generation instead of reviving it. The toast queue is shared, not isolated per `OiApp` host; this does not establish automatic cleanup merely from host disposal.

**Native Fallback:** Without an `OiOverlays` service, `show` inserts into the nearest Flutter `Overlay`. Outside `OiApp`, still provide the usual theme, density, platform, media-query and text-direction scopes. `OiToastThemeData` controls background/radius/physical padding/icon size/gap/shadow; message foreground comes from `context.colors.text`.

**Theme:** `context.components.toast` -> `OiToastThemeData`

**Use When:** Non-blocking feedback (save success, copy confirmation, errors).
**Avoid When:** Critical info — use `OiDialog`.

---

### COMPONENTS — Panels

---

#### OiPanel
**Tags:** `panel`, `side-panel`, `slide`, `drawer`, `content`
**Tier:** Component

Slide-in panel from any side.

**Key Parameters:**
- `label` (String, required)
- `child` (Widget, required)
- `open` (bool, required)
- `onClose` (VoidCallback?)
- `side` (OiPanelSide, default: left) — top/bottom/left/right
- `size` (double?)
- `dismissible` (bool, default: true)
- `showScrim` (bool, default: false)

**Use When:** Side panels for detail views, chat, notifications.
**Avoid When:** Page navigation — use `OiSidebar`.

---

#### OiResizable
**Tags:** `panel`, `resize`, `drag`, `handle`, `adjustable`
**Tier:** Component

Resizable container with drag handles.

**Key Parameters:**
- `child` (Widget, required)
- `resizeEdges` (Set<OiResizeEdge>, default: {right, bottom, bottomRight})
- `minWidth` / `maxWidth` / `minHeight` / `maxHeight` (double?)
- `initialWidth` / `initialHeight` (double?)
- `onResized` (void Function(double, double)?)
- `handleSize` (double, default: 8)

**Use When:** User-resizable panels, editors, sidebars.

---

#### OiSplitPane
**Tags:** `panel`, `split`, `two-pane`, `divider`, `resize`
**Tier:** Component

Two-pane split layout with draggable divider.

**Key Parameters:**
- `leading` (Widget, required)
- `trailing` (Widget, required)
- `direction` (Axis, default: horizontal)
- `initialRatio` (double, default: 0.5)
- `minRatio` / `maxRatio` (double, defaults: 0.1/0.9)
- `dividerSize` (double, default: 4)
- `onRatioChanged` (void Function(double)?)
- Persistence: `settingsDriver`, `settingsKey`

**Use When:** Two-panel layouts (sidebar + content, master-detail).
**Combine With:** `OiSidebar`, `OiTable`, `OiDetailView`

---

#### OiPanelHeader
**Tags:** `panel`, `header`, `title`, `bar`, `section-header`
**Tier:** Component

Titled header bar for panels, with leading/trailing slots, optional subtitle, three sizes, and configurable borders.

**Key Parameters:**

- `label` (String, required) — Primary title text
- `leading` (Widget?) — Widget before title (e.g. icon, toggle)
- `trailing` (Widget?) — Widget after title (e.g. action icons)
- `subtitle` (String?) — Subtitle shown below label
- `size` (OiPanelHeaderSize, default: medium) — compact(32px)/medium(48px)/large(64px)
- `border` (OiPanelHeaderBorder, default: bottom) — none/bottom/all
- `backgroundColor` (Color?) — Overrides default surface background
- `onTap` (VoidCallback?) — When set, wraps content in OiTappable with hover/focus states
- `semanticLabel` (String?) — Falls back to `label`

**Enums:**

- `OiPanelHeaderSize` — compact, medium, large
- `OiPanelHeaderBorder` — none, bottom, all

**Usage:**
```dart
OiPanelHeader(
  label: 'Properties',
  subtitle: '12 items',
  trailing: OiIconButton(icon: OiIcons.settings, semanticLabel: 'Settings'),
  size: OiPanelHeaderSize.compact,
  border: OiPanelHeaderBorder.bottom,
)
```

**Use When:** Panel/split-pane headers, section titles inside `OiSplitPane`, `OiPanel`, `OiResizable`.
**Avoid When:** Page-level headers — use `OiPageHeader`. App-level headers — use `OiSliverHeader`.
**Combine With:** `OiSplitPane`, `OiPanel`, `OiResizable`, `OiPropertyGrid`

---

### COMPONENTS — Toolbars (Admin)

---

#### [ADMIN] OiBulkBar
**Tags:** `bulk`, `selection`, `toolbar`, `actions`, `batch`
**Tier:** Component

Floating toolbar that appears when items are selected. Shows count and action buttons. Animates in from bottom.

**Key Parameters:**
- `selectedCount` (int, required)
- `totalCount` (int, required)
- `label` (String, required)
- `actions` (List<OiBulkAction>, required) — Each has `label`, `icon`, `onTap`, `variant`, `loading`, `confirm`
- `onSelectAll` (VoidCallback?)
- `onDeselectAll` (VoidCallback?)
- `allSelected` (bool, default: false)

**Use When:** Bulk operations on selected items (delete, export, assign).
**Combine With:** OiTable (via bulkActions prop), OiListView
**Avoid When:** Single-item actions — use OiContextMenu.

---

### COMPOSITES — Data

---

#### OiDataGrid
**Tags:** `data-grid`, `table`, `rows`, `columns`, `sort`, `select`, `lightweight`
**Tier:** Composite

Lightweight data grid — simpler alternative to `OiTable` for read-only tabular display with optional sorting and selection.

**Key Parameters:**
- `rows` (List\<T\>, required) — Data items
- `columns` (List\<OiDataGridColumn\<T\>\>, required) — Column definitions
- `sortColumnId` (String?) — Currently sorted column
- `sortAscending` (bool, default: true)
- `onSort` (void Function(String, {required bool ascending})?)
- `selectable` / `multiSelect` (bool)
- `selectedRows` (Set\<int\>?)
- `onSelectionChanged` (ValueChanged\<Set\<int\>\>?)
- `onRowTap` (void Function(T, int)?)
- `headerStyle` (OiDataGridHeaderStyle) — filled/plain/none
- `striped` / `dense` / `showBorder` (bool)
- `emptyState` (Widget?)
- `loading` (bool) — Shimmer skeleton
- `semanticLabel` (String?)

**Column Definition:** `OiDataGridColumn<T>`
- `OiDataGridColumn(id:, header:, cellBuilder:, width:, minWidth:, flex:, sortable:, textAlign:, numeric:)`
- `OiDataGridColumn.text(id:, header:, valueOf:, sortable:, style:)` — Text-only shorthand

**Use When:** Simple tabular display, admin lists, read-only data tables.
**Avoid When:** Need column resize, inline editing, grouping — use `OiTable`.
**Combine With:** `OiFilterBar`, `OiPagination`, `OiBulkBar`

---

#### OiGroupedList
**Tags:** `list`, `grouped`, `sectioned`, `headers`, `collapsible`, `alphabetical`, `categorized`
**Tier:** Composite

Generic data list with automatic grouping, sticky headers, and collapsible sections.

**Key Parameters:**
- `items` (List\<T\>, required) — Flat item list
- `itemBuilder` (Widget Function(BuildContext, T, int), required)
- `groupBy` (String Function(T), required) — Group key extractor
- `label` (String, required) — Accessibility
- `headerBuilder` — Custom section header widget
- `groupOrder` (int Function(String, String)?) — Group sort
- `collapsible` (bool, default: false) — Tap headers to collapse
- `initiallyCollapsed` (Set\<String\>?) — Groups starting collapsed
- `emptyState` (Widget?) — Shown when items is empty
- `separator` (Widget?) — Between items within a group
- `loading` (bool) — Loading indicator at bottom
- `groupedListController` (OiGroupedListController?) — Programmatic expand/collapse

**Companion:** `OiGroupedListController` — expandGroup, collapseGroup, toggleGroup, expandAll, collapseAll
**Companion:** `OiEmptyGroupBehavior` — hide/showHeader/showEmpty

**Theme:** `context.components.groupedList` -> `OiGroupedListThemeData`

**Use When:** Contacts by letter, events by date, products by category, settings by section.
**Avoid When:** Flat lists — use `OiVirtualList`. Tabular data — use `OiTable`.
**Combine With:** `OiIndexBar`, `OiTextInput.search()`, `OiEmptyState`

---

#### OiTable
**Tags:** `table`, `data-grid`, `datagrid`, `spreadsheet`, `rows`, `columns`, `sort`, `filter`, `pagination`
**Tier:** Composite

Advanced data table with virtual scroll, column operations, inline editing, bulk selection.

Wide headers and populated rows scroll horizontally together. Empty and loading
bodies fill the visible viewport so their feedback stays on screen.

**Key Parameters:**
- `label` (String, required)
- `rows` (List<T>, required)
- `columns` (List<OiTableColumn<T>>, required)
- `controller` (OiTableController?)
- `selectable` (bool, default: false)
- `multiSelect` (bool, default: false)
- `rowKey` (String Function(T)?)
- `onSelectionChanged` (ValueChanged<Set<String>>?)
- `onRowTap` / `onRowDoubleTap` (void Function(T)?)
- `serverSideSort` (bool, default: false) + `onSort` callback
- `serverSideFilter` (bool, default: false) + `onFilter` callback
- `paginationMode` (OiTablePaginationMode, default: none) — none/pages/infinite/virtual
- `totalRows` (int?)
- `onLoadMore` (Future<void> Function()?)
- `pageSizeOptions` (List<int>, default: [10, 25, 50, 100])
- `showColumnManager` (bool, default: false)
- `onCellChanged` (void Function(T, String, dynamic)?) — Inline editing
- `reorderable` (bool, default: false)
- `copyable` (bool, default: false)
- `groupBy` (String Function(T)?)
- `emptyState` (Widget?)
- `loading` (bool, default: false)
- `striped` (bool, default: false)
- `dense` (bool, default: false)
- `showStatusBar` (bool, default: true)
- Persistence: `settingsDriver`, `settingsKey`, `settingsNamespace`

**OiTableColumn<T> Parameters:**
- `id` (String, required)
- `header` (String, required)
- `width` / `minWidth` / `maxWidth` (double?)
- `sortable` / `filterable` / `resizable` / `reorderable` / `hidden` / `frozen` (bool)
- `cellBuilder` (Widget Function(context, row, index)?)
- `valueGetter` (String Function(T)?)
- `comparator` (int Function(T, T)?)
- `textAlign` (TextAlign, default: start)

**OiTableController:** Manages sort state, selection, column visibility/order/widths, filters, pagination.

**Theme:** `context.components.table` -> `OiTableThemeData`

**Use When:** Tabular data display with sort/filter/pagination needs.
**Combine With:** `OiFilterBar`, `OiDetailView` (for row detail), `OiEditableText` (for inline edit)
**Avoid When:** Simple lists — use `OiListView` module.

> **Note:** Planned addition of `bulkActions` prop for integrated OiBulkBar support within the table.

---

#### OiDetailView
**Tags:** `detail`, `view`, `record`, `read-only`, `fields`, `data`, `show`, `display`
**Tier:** Composite

Read-only record detail layout using `OiFieldDisplay.pair()` in sections.

**Key Parameters:**
- `sections` (List<OiDetailSection>, required)
- `columns` (int, default: 1) — Multi-column grid
- `columnGap` (double, default: 16)
- `rowGap` (double, default: 12)
- `fieldDirection` (Axis, default: horizontal) — Label-value layout
- `labelWidth` (double?)
- `emptyText` (String, default: '---')
- `showDividers` (bool, default: true)
- `wrapInCard` (bool, default: true)
- `padding` (EdgeInsetsGeometry?)

**OiDetailSection:** `title` (String?), `description` (String?), `fields` (List<OiDetailField>)
**OiDetailField:** `label`, `value`, `type` (OiFieldType), `columnSpan`, `copyable`, formatting params (same as OiFieldDisplay)

**Use When:** Displaying object details (user profile, order info, product specs).
**Combine With:** `OiCard`, `OiButton` (for edit action), `OiBreadcrumbs`
**Avoid When:** Editing — use `OiForm`.

---

#### OiTree
**Tags:** `tree`, `hierarchy`, `expand`, `collapse`, `treeview`, `nested`
**Tier:** Composite

Hierarchical tree view with expand/collapse.

**Companion Classes:**
- `OiTreeNode<T>` — `id`, `label`, `data`, `children`, `leaf`, `icon`
- `OiTreeController` — Manages state, `multiSelect` option

**Use When:** File trees, category hierarchies, org charts.
**Combine With:** `OiSidebar`, `OiFileExplorer`

---

#### OiPaginationController
**Tags:** `pagination`, `page`, `controller`, `state`
**Tier:** Composite

State management for paginated data.

---

#### OiTableController
**Tags:** `table`, `controller`, `state`, `sort`, `filter`
**Tier:** Composite

State management for OiTable. Manages sort, selection, column state, pagination.

---

#### OiReorderableList
**Tags:** `reorder`, `drag`, `list`, `sortable`
**Tier:** Composite

A drag-to-reorder list that supports drag handles, long-press drag, keyboard reordering, and animated gap insertion. Each item is built by `itemBuilder` which receives the item, its index, and an optional drag handle widget.

**Key Parameters:**
- `items` (List\<T\>, required) — Data items to display
- `itemBuilder` (Widget Function(BuildContext, T, int, Widget?), required) — Item builder; fourth param is drag handle widget (or null)
- `onReorder` (void Function(int oldIndex, int newIndex), required) — Reorder callback
- `itemKey` (ValueKey\<Object\> Function(T)?) — Unique key extractor (defaults to index)
- `dragHandle` (bool, default: true) — Show grip icon on each item
- `longPressDrag` (bool, default: false) — Long-press to drag (when dragHandle is false)
- `axis` (Axis, default: vertical) — Scroll axis
- `padding` (EdgeInsetsGeometry?) — Padding around the list
- `separator` (Widget?) — Separator between items
- `shrinkWrap` (bool, default: false) — Use inside unbounded containers
- `onDragStart` (void Function(int)?) — Drag start callback
- `onDragEnd` (void Function(int)?) — Drag end callback
- `canReorder` (bool Function(int)?) — Per-item reorder predicate
- `semanticLabel` (String?) — Accessibility label

**Drag Modes:**
- `dragHandle: true` (default) — Grip icon initiates drag
- `dragHandle: false, longPressDrag: true` — Long-press entire item to drag
- `dragHandle: false, longPressDrag: false` — Immediate drag on entire item

**Keyboard:** Focus an item, press Space to pick up, arrow keys to move, Enter to drop, Escape to cancel.

**Use When:** User-sortable lists (task priority, playlist order, form field order).
**Avoid When:** Simple display lists -- use `OiVirtualList`. Grid reorder -- use `OiReorderable` primitive.
**Combine With:** `OiListTile`, `OiCard`, `OiDivider` (as separator)

---

#### OiPropertyGrid
**Tags:** `property`, `grid`, `settings`, `two-column`, `divider`, `inspector`
**Tier:** Composite

Dense two-column settings grid with a draggable divider between label and editor columns.

**Key Parameters:**

- `properties` (List\<OiPropertyRow\>, required) — The property rows to display
- `dividerPosition` (double, default: 0.4) — Initial split ratio (0.0-1.0), 40% labels / 60% editors
- `onDividerDragged` (ValueChanged\<double\>?) — Called when the user drags the divider

**Companion Class — OiPropertyRow:**

- `label` (String, required) — Property name shown in label column
- `editor` (Widget, required) — Inline editor widget (e.g. `OiSwitch`, `OiEditableText`)
- `tooltip` (String?) — Optional tooltip on hover over label

**Usage:**
```dart
OiPropertyGrid(
  properties: [
    OiPropertyRow(label: 'Visible', editor: OiSwitch(value: true, onChanged: (_) {})),
    OiPropertyRow(label: 'Opacity', editor: OiSlider(value: 0.8, onChanged: (_) {}), tooltip: 'Layer opacity'),
    OiPropertyRow(label: 'Name', editor: OiEditableText(value: 'Layer 1', onChanged: (_) {})),
  ],
)
```

**Use When:** Property inspectors, settings panels, attribute editors (like IDE/design tool side panels).
**Avoid When:** Forms with validation — use `OiForm`. Read-only display — use `OiKeyValue.group`.
**Combine With:** `OiPanelHeader`, `OiSplitPane`, `OiResizable`, `OiAccordion`

---

### COMPOSITES — Data (Admin)

---

#### [ADMIN] OiErrorPage
**Tags:** `error`, `404`, `403`, `500`, `not-found`, `forbidden`
**Tier:** Composite

Full-page error display for HTTP error states.

**Key Parameters:**
- `title` (String, required)
- `label` (String, required)
- `description` (String?)
- `errorCode` (String?) — "404", "403", "500" shown large
- `illustration` (Widget?)
- `actionLabel` (String?)
- `onAction` (VoidCallback?)

**Factory Constructors:**
- `.notFound()` — 404 page
- `.forbidden()` — 403 page
- `.serverError()` — 500 page

**Use When:** Error routes, unauthorized access, server errors.

---

### COMPOSITES — Data (Shop)

---

#### [SHOP] OiCartPanel
**Tags:** `cart`, `shopping-cart`, `panel`, `checkout`, `shop`
**Tier:** Composite

Full cart view — item list, coupon input, order summary, checkout button.

**Key Parameters:**
- `items` (List<OiCartItem>, required)
- `summary` (OiCartSummary, required)
- `label` (String, required)
- `onQuantityChange` (void Function(OiCartItem, int)?)
- `onRemove` (ValueChanged<OiCartItem>?)
- `onApplyCoupon` (Future<OiCouponResult> Function(String)?)
- `onRemoveCoupon` / `appliedCouponCode`
- `onCheckout` / `onContinueShopping` (VoidCallback?)
- `checkoutLabel` (String, default: 'Proceed to Checkout')
- `currencyCode` (String, default: 'EUR')
- `loading` (bool, default: false)

**Use When:** Cart page or cart side panel.
**Combine With:** OiSheet (side cart), OiPage (cart page)
**Avoid When:** Compact cart preview — use OiMiniCart.

---

#### [SHOP] OiMiniCart
**Tags:** `cart`, `mini`, `preview`, `popover`, `icon`, `shop`
**Tier:** Composite

Compact cart icon with badge + popover/sheet preview.

**Key Parameters:**
- `items` (List<OiCartItem>, required)
- `summary` (OiCartSummary, required)
- `label` (String, required)
- `onViewCart` / `onCheckout` (VoidCallback?)
- `onRemove` (ValueChanged<OiCartItem>?)
- `maxVisibleItems` (int, default: 3)
- `display` (OiMiniCartDisplay, default: popover) — popover/sheet
- `currencyCode` (String, default: 'EUR')

**Use When:** Header cart icon with quick preview.
**Combine With:** OiAppShell header, OiBottomBar

---

#### [SHOP] OiOrderSummary
**Tags:** `order`, `summary`, `total`, `card`, `shop`
**Tier:** Composite

Order summary card with all line items (subtotal, discount, shipping, tax, total).

**Key Parameters:**
- `summary` (OiCartSummary, required)
- `label` (String, required)
- `items` (List<OiCartItem>?) — Expandable item list
- `showItems` (bool, default: true)
- `expandedByDefault` (bool, default: false)
- `currencyCode` (String, default: 'EUR')

**Use When:** Checkout sidebar, order confirmation.
**Combine With:** OiCheckout, OiCartPanel

---

#### [SHOP] OiProductGallery
**Tags:** `gallery`, `product`, `images`, `zoom`, `lightbox`, `shop`
**Tier:** Composite

Product image gallery with main image, thumbnails, zoom, and lightbox.

**Key Parameters:**
- `imageUrls` (List<String>, required)
- `label` (String, required)
- `initialIndex` (int, default: 0)
- `showThumbnails` (bool, default: true)
- `zoomOnHover` (bool, default: true)
- `lightboxOnTap` (bool, default: true)
- `thumbnailDirection` (Axis, default: horizontal)

**Use When:** Product detail pages.
**Combine With:** OiShopProductDetail

---

#### [SHOP] OiOrderTracker
**Tags:** `order`, `tracking`, `status`, `stepper`, `timeline`, `shop`
**Tier:** Composite

Visual order status progression tracker (pending -> confirmed -> shipped -> delivered).

**Key Parameters:**
- `currentStatus` (OiOrderStatus, required)
- `label` (String, required)
- `timeline` (List<OiOrderEvent>?) — Detailed event history
- `showTimeline` (bool, default: false)
- `statusLabels` (Map<OiOrderStatus, String>?)

**Use When:** Order detail pages, order tracking.
**Combine With:** OiDetailView, OiTimeline

---

#### [SHOP] OiProductFilters
**Tags:** `filter`, `product`, `price`, `category`, `rating`, `shop`
**Tier:** Composite

Product filter panel with price range slider, category checkboxes, rating filter, and in-stock toggle.

**Key Parameters:**
- `label` (String, required)
- `value` (OiProductFilterData?) — Current filter state
- `onChanged` (ValueChanged\<OiProductFilterData\>?)
- `availableCategories` (List\<String\>, default: [])
- `currencyCode` (String, default: 'EUR')
- `priceRangeMin` / `priceRangeMax` (double, default: 0 / 1000)

**Data Model:** `OiProductFilterData` — `minPrice`, `maxPrice`, `categories`, `minRating`, `inStockOnly`

**Use When:** Shop catalog pages, product listing sidebars.
**Combine With:** OiSidebar, OiListView, OiProductCard

---

### COMPOSITES — Dialogs

---

#### OiNameDialog
**Tags:** `dialog`, `name`, `input`, `prompt`
**Tier:** Composite

Name input dialog for creating/renaming items.

---

### COMPOSITES — Editors

---

#### OiRichEditor
**Tags:** `editor`, `rich-text`, `wysiwyg`, `formatting`, `content`
**Tier:** Composite

Rich text editor with formatting toolbar, undo/redo, keyboard shortcuts.

**Use When:** Content editing (comments, descriptions, articles).
**Combine With:** `OiMarkdown` (for display)

---

#### OiSmartInput
**Tags:** `editor`, `smart`, `syntax`, `code`, `structured`
**Tier:** Composite

Input with syntax highlighting for code/structured data.

---

### COMPOSITES — Files

---

#### OiFileDropTarget
**Tags:** `file`, `drop`, `upload`, `drag-and-drop`
**Tier:** Composite

Native OS file drop zone with visual feedback.

---

#### OiFileGridView
**Tags:** `file`, `grid`, `thumbnails`, `gallery`
**Tier:** Composite

Grid display of files with preview cards.

---

#### OiFileListView
**Tags:** `file`, `list`, `table`, `rows`
**Tier:** Composite

List display of files with sortable columns.

---

#### OiFileSidebar
**Tags:** `file`, `sidebar`, `tree`, `navigation`, `folders`
**Tier:** Composite

File explorer sidebar with folder tree and storage indicator.

---

### COMPOSITES — Forms

---

#### OiForm
**Tags:** `form`, `input`, `validation`, `submit`, `fields`, `edit`, `create`, `data-entry`
**Tier:** Composite

Dynamic form builder with validation, auto-layout, and field binding.

**Key Parameters:**
- `sections` (List<OiFormSection>, required)
- `controller` (OiFormController, required)
- `onSubmit` (ValueChanged<Map<String, dynamic>>?)
- `onCancel` (VoidCallback?)
- `autoValidate` (bool, default: false)
- `conditions` (Map<String, bool Function(Map)>?) — Conditional field visibility
- `dependencies` (Map<String, void Function(Map)>?) — Field dependencies
- `autosave` (Duration?) — Auto-save interval
- `dirtyDetection` (bool, default: true)
- `undoRedo` (bool, default: false)
- `layout` (OiFormLayout, default: vertical) — vertical/horizontal/inline

**OiFormSection:** `title`, `description`, `fields` (List<OiFormField>)

**OiFormField:**
- `key` (String, required) — Unique field identifier
- `label` (String, required)
- `type` (OiFieldType, required) — Maps to input widget
- `defaultValue` (dynamic?)
- `required` (bool, default: false)
- `validate` (String? Function(dynamic)?) — Custom validator
- `config` (Map<String, dynamic>?) — Field-specific config
- `customBuilder` (Widget Function(value, onChanged)?) — Custom widget

**OiFormController:**
- `OiFormController({initialValues})` — Constructor
- `.values` — All current values
- `.getValue<T>(key)` / `.setValue(key, value)`
- `.getError(key)` / `.setError(key, error)`
- `.isValid` / `.isDirty`
- `.reset()` / `.validate(validators)`

**Use When:** Any data entry form (create, edit, settings).
**Combine With:** `OiCard`, `OiWizard` (multi-step), `OiDialog.form()`
**Avoid When:** Read-only display — use `OiDetailView`.

> **Note:** Planned additions include `onSubmitAsync`, `onCancel`, `showCancelButton`, and `warnOnUnsavedChanges` props for enhanced form workflow.

---

#### OiWizard
**Tags:** `wizard`, `multi-step`, `workflow`, `onboarding`, `setup`
**Tier:** Composite

Multi-step form/workflow with step indicator.

**Key Parameters:**
- `steps` (List<OiWizardStep>, required)
- `labels` (OiWizardLabels) — Button texts, summary heading and the step indicator's "Step N of M" (`stepOf`), English by default

**OiWizardStep:**
- `title` (String, required)
- `builder` (Widget Function(OiWizardContext), required)
- `subtitle` (String?)
- `icon` (IconData?)
- `validate` (bool Function(Map)?) — Step validation
- `onNext` (Future<bool> Function(Map)?) — Async work that must succeed before advancing (e.g. a server check); Next shows busy meanwhile, stays on `false`
- `nextLabel` (String?) — This step's Next label, e.g. "Connect"
- `nextEnabled` (bool, default: true) — `false` disables Next (shown up front, unlike `validate`) and ignores `goNext()`; rebuild with `true` once the step can go on
- `optional` (bool, default: false)

**OiWizardContext:** Provides `values`, `currentStep`, `totalSteps`, `busy` (while `onNext` runs), `goNext()`, `goPrevious()`, `goToStep()`, `setValue()`.

**Use When:** Multi-step forms, setup flows, checkout processes.
**Combine With:** `OiStepper` (visual step indicator)

---

#### OiStepper
**Tags:** `stepper`, `steps`, `progress`, `indicator`, `wizard`
**Tier:** Composite

Visual step indicator (horizontal/vertical/compact).

**Key Parameters:**
- `totalSteps` (int, required)
- `currentStep` (int, required)
- `stepLabels` (List<String>?)
- `stepIcons` (List<IconData>?)
- `style` (OiStepperStyle, default: horizontal) — horizontal/vertical/compact
- `onStepTap` (ValueChanged<int>?)
- `completedSteps` (Set<int>, default: {})
- `errorSteps` (Set<int>, default: {})

**Use When:** Showing progress through a multi-step process.
**Combine With:** `OiWizard`, `OiForm`

---

#### OiWorkflowStepper
**Tags:** `workflow`, `stepper`, `phases`, `steps`, `navigation`, `progress`
**Tier:** Composite

Two-row horizontal stepper: phase pills (top) + step pills within current phase (bottom). Supports completed, current, enabled, disabled, and skipped states.

**Props:** `phases: List<OiWorkflowPhase>`, `currentPhaseId`, `currentStepId`, `label` (a11y), `onStepTap`, `completedStepIds`, `enabledStepIds`, `skippedStepIds`

**Use When:** Multi-phase workflows, wizard navigation with prerequisite gating.
**Combine With:** `OiStepper`, `OiProgress`

---

#### OiFormDialog
**Tags:** `dialog`, `form`, `modal`, `validation`
**Tier:** Composite

A static-only utility for showing form dialogs with a managed lifecycle. Presents a modal dialog containing a title, custom form content, an optional error area, and cancel/submit action buttons. The dialog's state (loading, error, submit-enabled) is managed through an `OiFormDialogController` provided to the builder.

**Static Methods:**
- `OiFormDialog.showCustom<T>(context, title:, builder:, ...)` — Shows dialog, returns `Future<T?>`

**Key Parameters (showCustom):**
- `title` (String, required) — Dialog heading
- `builder` (Widget Function(OiFormDialogController\<T\>), required) — Form content builder
- `submitLabel` (String, default: 'Save') — Primary action button label
- `cancelLabel` (String, default: 'Cancel') — Cancel button label
- `dismissible` (bool, default: true) — Barrier tap to close (blocked while loading)
- `maxWidth` (double?) — Maximum dialog width
- `semanticLabel` (String?) — Accessibility label

**OiFormDialogController\<T\>:**
- `.submit(T result)` — Sets loading, then closes with result
- `.cancel()` — Closes without result
- `.setLoading(loading:)` — Toggle loading state (shows spinner on submit button)
- `.setError(String?)` — Show/clear error message
- `.setSubmitEnabled(enabled:)` — Enable/disable submit button

**Use When:** Quick create/edit dialogs with loading/error state management. CRUD forms that don't need a full page.
**Avoid When:** Complex multi-step forms -- use `OiWizard`. Full-page forms -- use `OiForm`.
**Combine With:** `OiTextInput`, `OiSelect`, `OiForm`, `OiDialogShell`

---

### COMPOSITES — Media

---

#### OiGallery
**Tags:** `gallery`, `images`, `photos`, `grid`, `lightbox`
**Tier:** Composite

Image gallery grid with thumbnails, lightbox on tap.

**Use When:** Image collections, photo albums, product images.
**Combine With:** `OiLightbox`, `OiImage`

---

#### OiImageAnnotator
**Tags:** `image`, `annotate`, `draw`, `markup`, `screenshot`
**Tier:** Composite

Image drawing tool with brush, shapes, color picker, undo/redo.

---

#### OiImageCropper
**Tags:** `image`, `crop`, `resize`, `aspect-ratio`
**Tier:** Composite

Image crop tool with aspect ratio presets.

---

#### OiLightbox
**Tags:** `lightbox`, `image`, `fullscreen`, `zoom`, `gallery`
**Tier:** Composite

Full-screen image viewer with navigation, zoom, download.

---

#### OiVideoPlayer
**Tags:** `video`, `player`, `media`, `playback`
**Tier:** Composite

Video player with play/pause, seek, volume, fullscreen.

---

### COMPOSITES — Navigation

---

#### OiSidebar
**Tags:** `sidebar`, `navigation`, `menu`, `rail`, `desktop`, `admin`
**Tier:** Composite

Application sidebar with collapsible sections, badges, icons.

**Key Parameters:**
- `sections` (List<OiSidebarSection>, required) — Each has `items`, `title`, `collapsible`
- `selectedId` (String?, required)
- `onSelect` (ValueChanged<String>, required)
- `label` (String, required)
- `mode` (OiSidebarMode, default: full) — full(260px)/compact(64px)/hidden
- `width` / `compactWidth` (double)
- `resizable` (bool, default: false)
- `header` / `footer` (Widget?)
- Persistence params

**OiSidebarItem:** `id`, `label`, `icon`, `badgeCount`, `children`, `disabled`

**Theme:** `context.components.sidebar` -> `OiSidebarThemeData`

**Use When:** Desktop app navigation, admin panels.
**Combine With:** `OiSplitPane`, `OiPage`, `OiBreadcrumbs`
**Avoid When:** Mobile — use `OiBottomBar` or `OiDrawer`.

---

#### OiThreeColumnLayout
**Tags:** `layout`, `three-column`, `ide`, `sidebar`, `resizable`, `editor`
**Tier:** Composite

Configurable three-column layout with resizable dividers. Left navigation, middle content, optional right detail panel.

**Props:** `leftColumn`, `middleColumn`, `rightColumn`, `leftColumnWidth/Min/Max`, `rightColumnWidth/Min/Max`, `showRightColumn`, `resizable`, `label` (a11y)

**Use When:** IDE-style interfaces, editor layouts, dashboards with side panels.
**Combine With:** `OiSidebar`, `OiStatusBar`, `OiMenuBar`

---

#### OiFilterableNavList<T>
**Tags:** `navigation`, `filter`, `search`, `grouped-list`, `sidebar`, `chips`
**Tier:** Composite

Generic typed navigation list with pinned search input, toggleable chip filters, collapsible grouped items, and loading states. Auto-expands groups on search match.

**Props:** `items`, `groups`, `idOf`, `groupIdOf`, `titleOf`, `label` (a11y), `subtitleOf`, `iconOf`, `chipFilters`, `chipFilterOf`, `selectedItemId`, `onItemSelected`, `headerAction`, `itemLoadingIds`

**Use When:** Filterable sidebar navigation, requirement lists, screen inventories.
**Combine With:** `OiSidebar`, `OiThreeColumnLayout`

---

#### OiFilterBar
**Tags:** `filter`, `search`, `query`, `criteria`, `faceted`
**Tier:** Composite

Advanced filter control with multiple filter types.

**Key Parameters:**
- `filters` (List<OiFilterDefinition>, required) — Each has `key`, `label`, `type`, `options`
- `activeFilters` (Map<String, OiColumnFilter>, required)
- `onFilterChange` (ValueChanged<Map<String, OiColumnFilter>>, required)
- `trailing` (Widget?)
- Persistence params

**OiFilterType:** text, select, date, dateRange, number, numberRange, custom
**OiFilterOperator:** equals, contains, greaterThan, lessThan, between

**Use When:** Data list filtering, search refinement.
**Combine With:** `OiTable`, `OiListView`

---

#### OiNavMenu
**Tags:** `navigation`, `menu`, `list`, `items`
**Tier:** Composite

Navigation menu with items, badges, reorder.

**Key Parameters:**
- `items` (List<OiNavMenuItem>, required)
- `selectedId` (String?, required)
- `onSelect` (ValueChanged<String>, required)
- `label` (String, required)
- `reorderable` (bool, default: false)
- `contextMenu` (List<OiMenuItem> Function(item)?)
- `header` / `footer` (Widget?)

---

#### OiArrowNav
**Tags:** `navigation`, `previous`, `next`, `arrow`
**Tier:** Composite

Previous/next arrow navigation for stepping through items.

---

#### OiFileToolbar
**Tags:** `toolbar`, `file`, `actions`, `breadcrumb`
**Tier:** Composite

Top toolbar for file explorer.

---

#### OiShortcuts
**Tags:** `keyboard`, `shortcuts`, `help`, `hotkeys`
**Tier:** Composite

Keyboard shortcut display and help dialog.

---

#### OiResponsiveShell
**Tags:** `responsive`, `shell`, `navigation`, `layout`, `adaptive`
**Tier:** Composite

Responsive navigation shell that auto-switches between `OiBottomBar` (mobile) and `OiNavigationRail` (tablet/desktop) based on breakpoints.

**Key Parameters:**
- `items` (List<OiNavigationItem>, required) — Navigation destinations
- `currentIndex` (int, required)
- `onTap` (ValueChanged<int>, required)
- `body` (Widget, required) — Main content
- `railLeading` (Widget?) — Leading widget for rail mode (e.g., logo)
- `railTrailing` (Widget?) — Trailing widget for rail mode (e.g., settings)
- `floatingAction` (Widget?) — FAB passed to bottom bar
- `breakpoints` (OiResponsiveShellBreakpoints?) — Custom breakpoints (default: rail at 600, expanded at 1200)

**Use When:** Apps that need adaptive navigation across mobile, tablet, and desktop.
**Avoid When:** Mobile-only apps — use `OiBottomBar`. Desktop-only — use `OiSidebar`. Admin apps — use `OiAppShell`.
**Combine With:** `OiNavigationItem`, `OiPage`, `GoRouter` shell routes

---

#### OiPageHeader
**Tags:** `page`, `header`, `breadcrumbs`, `title`, `actions`, `navigation`
**Tier:** Composite

Standardised page header combining breadcrumbs, title, status badge, action buttons, and an optional bottom slot (e.g. tabs). All slots except `title` are optional — degrades cleanly to a standalone title row.

**Key Parameters:**

- `title` (String, required) — The page title
- `breadcrumbs` (List\<OiBreadcrumbItem\>?) — Breadcrumb trail rendered above the title row
- `statusBadge` (Widget?) — Status badge displayed next to the title (e.g. `OiBadge`)
- `actions` (List\<Widget\>?) — Action widgets at the trailing end of the title row (e.g. `OiButton`)
- `bottom` (Widget?) — Widget below the title row (e.g. `OiTabs`)

**Usage:**
```dart
OiPageHeader(
  title: 'Users',
  breadcrumbs: [
    OiBreadcrumbItem(label: 'Home', onTap: () => go('/')),
    OiBreadcrumbItem(label: 'Users'),
  ],
  statusBadge: OiBadge.soft(label: '142 active', color: OiBadgeColor.success),
  actions: [
    OiButton.primary(label: 'Add User', onTap: () {}),
  ],
  bottom: OiTabs(items: [OiTabItem(label: 'All'), OiTabItem(label: 'Active')]),
)
```

**Use When:** Page-level headers in admin/dashboard apps, CRUD pages, detail pages.
**Avoid When:** Panel-level headers — use `OiPanelHeader`. App-level sticky headers — use `OiSliverHeader`.
**Combine With:** `OiPage`, `OiBreadcrumbs`, `OiBadge`, `OiTabs`, `OiButton`, `OiResourcePage`

---

### COMPOSITES — Onboarding

---

#### OiTour
**Tags:** `tour`, `onboarding`, `guide`, `tutorial`, `walkthrough`
**Tier:** Composite

Interactive guided tour with spotlight highlights and tooltips.

**Use When:** First-time user onboarding, feature discovery.
**Combine With:** `OiSpotlight`

---

#### OiSpotlight
**Tags:** `spotlight`, `highlight`, `focus`, `onboarding`
**Tier:** Composite

Spotlight effect highlighting a single element.

---

#### OiWhatsNew
**Tags:** `changelog`, `updates`, `new-features`, `announcement`
**Tier:** Composite

"What's new" panel showing new features/changes.

---

### COMPOSITES — Scheduling

---

#### OiDateRangePicker
**Tags:** `date`, `range`, `picker`, `calendar`, `filter`, `analytics`, `report`, `period`
**Tier:** Composite

Dual-calendar date range selector with quick-select presets. Two side-by-side calendars (desktop) or single (mobile).

**Key Parameters:**
- `label` (String, required) — Accessibility
- `startDate`/`endDate` (DateTime?) — Current selection
- `onApply` (void Function(DateTime, DateTime)?) — Apply callback
- `onCancel` (VoidCallback?) — Cancel callback
- `presets` (List\<OiDateRangePreset\>?) — Quick-select presets (defaults to standard set)
- `firstDate`/`lastDate` (DateTime?) — Date constraints
- `singleCalendar` (bool, default: false) — Force single calendar
- `showPresets` (bool, default: true) — Show/hide presets panel

**Companion:** `OiDateRangePreset` — today, last7Days, last30Days, thisWeek, lastWeek, thisMonth, lastMonth, thisQuarter, lastQuarter, thisYear, lastYear

**Use When:** Analytics date filters, report periods, booking windows, billing cycles.
**Avoid When:** Single date — use `OiDatePicker`. Time-only — use `OiTimePicker`.
**Combine With:** `OiFilterBar`, `OiPopover`, `OiForm`, `OiTable`

---

#### OiDateRangeInput
**Tags:** `date`, `range`, `input`, `field`, `presets`
**Tier:** Composite

A form field that opens an `OiDateRangePicker` and shows the chosen range as text. Use this in a form; use `OiDateRangePicker` when you want the calendar directly.

**Key Parameters:**
- `label` (String, required) — Accessibility and field label
- `startDate`/`endDate` (DateTime?) — Current range
- `onChanged` (void Function(DateTime?, DateTime?)?) — Fires when the range changes
- `presets` (List<OiDateRangePreset>?) — Quick-select presets
- `firstDate`/`lastDate` (DateTime?) — Constraints
- `hint` (String?) / `error` (String?) — Field hint and error text
- `enabled` (bool, default: true) / `required` (bool, default: false) / `clearable` (bool, default: true)
- `displayFormat` (DateFormat?) — Custom display format

**Use When:** Date range as a field in a form or filter bar.

---

#### OiCalendar
**Tags:** `calendar`, `events`, `schedule`, `day`, `week`, `month`
**Tier:** Composite

Day/week/month event calendar with drag-to-create and drag-to-move.

**Key Parameters:**
- `events` (List\<OiCalendarEvent\>, required) — Timed events show in every hour cell their time range overlaps; `allDay` events show in the row above the view, for the dates the view covers
- `mode` (OiCalendarMode, default: month), `initialDate` (DateTime?) — Starting view and date; a new value from the parent is applied
- `showWeekNumbers` (bool, default: false) — ISO 8601 week of each month row's first day (with a Sunday `firstDayOfWeek` that is the week the Sunday ends)
- `labels` (OiCalendarLabels) — Mode names (`day`, `week`, `month`) and the week column header (`weekNumberHeader`), English by default
- `weekdayLabels`, `monthLabels` (List\<String\>) — Day and month names

**Use When:** Event scheduling, appointment booking, content calendar.
**Avoid When:** Project timelines — use `OiGantt`. Time tracking — use `OiTimeline`.

---

#### OiGantt
**Tags:** `gantt`, `timeline`, `project`, `tasks`, `planning`, `schedule`
**Tier:** Composite

Gantt chart with horizontal task bars, dependencies, zoom levels.

**Key Parameters:**
- `tasks` (List\<OiGanttTask\>, required) — `start` is inclusive and `end` exclusive, both with their time of day: 5 Jan 00:00 to 6 Jan 00:00 is one day wide, 09:00 to 17:00 a third of a day. For a task that fills the 5th and the 6th, end on 7 Jan 00:00
- `viewStart`, `viewEnd` (DateTime?) — Visible range in whole days (default: earliest start to latest end)
- `zoom` (OiGanttZoom, default: week) — Width of a day column

**Use When:** Project planning, task timelines, resource allocation.

---

#### OiScheduler
**Tags:** `scheduler`, `booking`, `time-slots`, `availability`
**Tier:** Composite

Scheduling interface with time grid and event blocks.

---

#### OiTimeline
**Tags:** `timeline`, `chronological`, `history`, `events`, `log`
**Tier:** Composite

Vertical chronological event timeline.

**Use When:** Activity logs, history views, process flows.
**Combine With:** `OiActivityFeed`, `OiRelativeTime`

---

### COMPOSITES — Search

---

#### OiCommandBar
**Tags:** `command`, `palette`, `search`, `cmd-k`, `spotlight`, `launcher`
**Tier:** Composite

Command palette (Cmd+K / Ctrl+K). Fuzzy search, keyboard shortcuts display.

**Key Parameters:**
- `commands` (List<OiCommand>, required) — Each has `id`, `label`, `description`, `icon`, `category`, `shortcut`, `onExecute`, `children`, `keywords`, `priority`
- `label` (String, required)
- `showRecent` (bool, default: true)
- `fuzzySearch` (bool, default: true)
- `previewBuilder` (Widget Function(OiCommand)?)

**Use When:** Global app search/navigation, power-user commands.

---

#### OiSearch
**Tags:** `search`, `full-page`, `results`, `query`
**Tier:** Composite

Full-page search interface with filters and results.

---

### COMPOSITES — Social

---

#### OiAvatarStack
**Tags:** `avatar`, `stack`, `group`, `team`, `users`
**Tier:** Composite

Multiple avatars stacked/overlapping with overflow count.

**Use When:** Showing team members, participants, assignees.

---

#### OiCursorPresence
**Tags:** `presence`, `cursor`, `collaboration`, `live`, `real-time`
**Tier:** Composite

Shows who is viewing/editing with colored cursors.

---

#### OiLiveRing
**Tags:** `live`, `indicator`, `pulse`, `online`, `streaming`
**Tier:** Composite

Pulsing live indicator ring (red dot + glow).

---

#### OiSelectionPresence
**Tags:** `presence`, `selection`, `collaboration`, `multi-user`
**Tier:** Composite

Shows user text selections color-coded.

---

#### OiTypingIndicator
**Tags:** `typing`, `indicator`, `chat`, `dots`, `composing`
**Tier:** Composite

"User is typing..." animated dots indicator.

**Combine With:** `OiChat`

---

### COMPOSITES — Workflow

---

#### OiFlowGraph
**Tags:** `workflow`, `flow`, `graph`, `nodes`, `edges`, `diagram`
**Tier:** Composite

Interactive node-edge graph editor with drag, ports, pan/zoom.

**Use When:** Workflow builders, integration pipelines, data flow diagrams.

---

#### OiPipeline
**Tags:** `workflow`, `pipeline`, `stages`, `ci-cd`, `status`
**Tier:** Composite

Linear pipeline stage visualization with status indicators.

**Use When:** CI/CD pipelines, data processing stages.

---

#### OiStateDiagram
**Tags:** `workflow`, `state-machine`, `diagram`, `states`, `transitions`
**Tier:** Composite

State machine visualization extending OiFlowGraph.

---

#### OiWorkflowTree\<T\>
**Tags:** `workflow`, `tree`, `expand`, `progress`, `group`, `pipeline`, `status`
**Tier:** Composite

Expandable group-to-item tree with inline progress indicators. Bridges the gap between `OiPipeline` (flat stage list) and `OiTree` (generic hierarchy) by adding workflow-specific semantics: aggregate status, progress counts, role badges, and auto-expansion of active groups.

**Key Parameters:**

- `label` (String, required) — Semantic label for the entire tree
- `groups` (List\<OiWorkflowGroup\<T\>\>, required) — The groups displayed in the tree
- `controller` (OiWorkflowTreeController?) — External controller; internal one created when null
- `showProgress` (bool, default: true) — Show inline progress counts (e.g. "3 / 7") in group headers
- `autoExpandActive` (bool, default: true) — Auto-expand groups containing a running item on first build
- `onItemTap` (void Function(OiWorkflowItem\<T\>)?) — Called when an item row is tapped
- `onGroupTap` (void Function(OiWorkflowGroup\<T\>)?) — Called when a group header is tapped

**Companion Classes:**

- `OiWorkflowGroup<T>` — `id`, `label`, `items` (List\<OiWorkflowItem\<T\>\>), `icon`
- `OiWorkflowItem<T>` — `id`, `label`, `status` (OiPipelineStatus), `data`, `role`, `duration`, `trailingWidget`, `highlighted`
- `OiWorkflowTreeController` — `isExpanded()`, `expandGroup()`, `collapseGroup()`, `toggleGroup()`, `expandAll()`, `collapseAll()`

**Usage:**
```dart
OiWorkflowTree<void>(
  label: 'Build pipeline',
  groups: [
    OiWorkflowGroup(id: 'build', label: 'Build', items: [
      OiWorkflowItem(id: 'lint', label: 'Lint', status: OiPipelineStatus.completed),
      OiWorkflowItem(id: 'test', label: 'Test', status: OiPipelineStatus.running),
      OiWorkflowItem(id: 'deploy', label: 'Deploy', status: OiPipelineStatus.pending),
    ]),
  ],
  onItemTap: (item) => showDetails(item.id),
)
```

**Use When:** Multi-group workflow tracking, build pipelines with stages, onboarding checklists, approval workflows.
**Avoid When:** Simple flat pipelines — use `OiPipeline`. Generic tree — use `OiTree`.
**Combine With:** `OiStatusDot`, `OiBadge`, `OiPipeline`, `OiSplitPane`

---

### MODULES — Full Features

---

#### OiListView
**Tags:** `list`, `data`, `search`, `filter`, `sort`, `pagination`, `grid`, `table`, `module`, `crud`, `admin`
**Tier:** Module

Full-featured data list with search, filters, sort, pagination, bulk actions, layout toggle.

**Key Parameters:**
- `items` (List<T>, required)
- `itemBuilder` (Widget Function(T), required)
- `itemKey` (Object Function(T), required)
- `label` (String, required)
- `searchQuery` (String?) + `onSearch` (ValueChanged<String>?)
- `filters` (List<OiFilterDefinition>?)
- `activeFilters` (Map<String, OiColumnFilter>) + `onFilterChange`
- `sortOptions` (List<OiSortOption>?) + `activeSort` + `onSort`
- `selectionMode` (OiSelectionMode, default: none) — none/single/multi
- `selectedKeys` (Set<Object>) + `onSelectionChange`
- `selectionActions` (List<Widget>?) — Bulk action buttons
- `onLoadMore` (VoidCallback?) + `moreAvailable` (bool)
- `loading` (bool, default: false)
- `emptyState` (Widget?)
- `layout` (OiListViewLayout, default: list) — list/grid/table
- `headerActions` (List<Widget>?)
- `onRefresh` (Future<void> Function()?)
- Persistence params

**Use When:** Any data list page (users, orders, products, articles).
**Combine With:** `OiFilterBar`, `OiCard`, `OiListTile`
**Avoid When:** Tabular data with column operations — use `OiTable`. Kanban-style — use `OiKanban`.

---

#### OiKanban
**Tags:** `kanban`, `board`, `columns`, `cards`, `drag-and-drop`, `project`, `status`, `workflow`, `trello`
**Tier:** Module

Kanban board with draggable cards between columns.

**Key Parameters:**
- `columns` (List<OiKanbanColumn<T>>, required) — Each has `key`, `title`, `items`, `color`
- `label` (String, required)
- `onCardMove` (void Function(T, fromCol, toCol, newIndex)?)
- `onColumnReorder` (void Function(oldIndex, newIndex)?)
- `cardBuilder` (Widget Function(T)?)
- `columnHeader` (Widget Function(OiKanbanColumn<T>)?)
- `reorderColumns` (bool, default: true)
- `wipLimits` (Map<Object, int>?) — Work-in-progress limits
- `quickEdit` (bool, default: true)
- `collapsibleColumns` (bool, default: true)
- `addColumn` (bool, default: false) + `onAddColumn`
- `cardKey` (Object Function(T)?)
- Persistence params

**Use When:** Task management, project boards, pipeline views.
**Avoid When:** Simple lists — use `OiListView`. Tabular data — use `OiTable`.

---

#### OiChat
**Tags:** `chat`, `messaging`, `real-time`, `conversation`, `im`, `inbox`, `messages`
**Tier:** Module

Real-time messaging interface.

**Key Parameters:**
- `messages` (List<OiChatMessage>, required)
- `currentUserId` (String, required)
- `label` (String, required)
- `onSend` (ValueChanged<String>?) — Send message callback
- `onAttach` (VoidCallback?) — File attachment
- `onReact` (void Function(OiChatMessage, String)?) — Emoji reaction
- `onLoadOlder` (VoidCallback?) — Load older messages
- `olderMessagesAvailable` (bool, default: false)
- `typingUsers` (List<String>?)
- `showAvatars` / `showTimestamps` (bool, default: true)
- `enableReactions` / `enableAttachments` / `enableRichText` (bool)
- `groupConsecutive` (bool, default: true)
- `consecutiveThreshold` (Duration, default: 2min)

**OiChatMessage:** `key`, `senderId`, `senderName`, `content`, `timestamp`, `senderAvatar`, `reactions`, `attachments`, `pending`

**Use When:** Messaging, customer support chat, team chat.
**Combine With:** `OiAvatar`, `OiReactionBar`, `OiTypingIndicator`

---

#### OiChatWindow
**Tags:** `chat`, `llm`, `ai`, `streaming`, `suggestions`, `message`, `conversation`
**Tier:** Module

LLM-focused chat interface with message list, streaming support, suggestion chips, and provider selector. Different from `OiChat` (social messaging).

**Props:** `messages: List<OiChatWindowMessage>`, `label` (a11y), `onSendMessage`, `streamingContent`, `streaming`, `inputPlaceholder`, `inputActions`, `providerSelector`, `onNewSession`, `autoScrollToBottom`, `onScrollToTop`, `onMessageReaction`, `onMessageEdit`, `submitOnEnter`

**Sub-types:** `OiChatWindowMessage`, `OiChatSuggestion`, `OiSuggestionType`

**Use When:** AI chat interfaces, LLM assistants, code generation UIs.
**Combine With:** `OiMarkdown`, `OiThreeColumnLayout`, `OiFilterableNavList`

---

#### OiComments
**Tags:** `comments`, `discussion`, `thread`, `reply`, `forum`, `feedback`
**Tier:** Module

Threaded discussion with replies, reactions, edit/delete.

**Key Parameters:**
- `comments` (List<OiComment>, required) — Supports nested `replies`
- `currentUserId` (String, required)
- `label` (String, required)
- `onComment` / `onReply` / `onEdit` / `onDelete` / `onReact` callbacks
- `maxDepth` (int, default: 5)
- `showAvatars` / `showTimestamps` (bool)
- `emptyTitle` / `emptyDescription` (String)

**Use When:** Comment sections, discussions, reviews.
**Avoid When:** Real-time chat — use `OiChat`. Comments flow top-to-bottom; chat flows bottom-to-top.

---

#### OiDashboard
**Tags:** `dashboard`, `widgets`, `grid`, `kpi`, `analytics`, `overview`, `admin`
**Tier:** Module

Dashboard builder with grid layout and resizable cards.

**Key Parameters:**
- `cards` (List<OiDashboardCard>, required) — Each has `key`, `title`, `child`, `columnSpan`, `rowSpan`
- `label` (String, required)
- `columns` (int, default: 4)
- `gap` (double, default: 16)
- `editable` (bool, default: false) — Allow drag/resize
- `onLayoutChange` (ValueChanged<List<OiDashboardCard>>?)
- Persistence params

**Use When:** Admin dashboards, analytics pages, overview screens.
**Combine With:** `OiMetric`, `OiCard`, `OiProgress`, charts

---

#### OiFileExplorer
**Tags:** `file`, `explorer`, `manager`, `upload`, `download`, `folder`, `browser`, `storage`
**Tier:** Module

Complete file manager with sidebar, list/grid views, drag-drop, upload.

**Key Parameters:**
- `controller` (OiFileExplorerController, required)
- `label` (String, required)
- `loadFolder` (Future<List<OiFileNodeData>> Function(String), required)
- `loadFolderTree` (Future<List<OiTreeNode<OiFileNodeData>>> Function(String), required)
- `onCreateFolder` / `onRename` / `onDelete` / `onMove` / `onUpload` (required callbacks)
- `onCopy` / `onDownload` / `onOpen` / `onPreview` / `onShare` (optional)
- `defaultViewMode` (OiFileViewMode, default: list)
- `defaultSortField` / `defaultSortDirection`
- `quickAccess` (List<OiQuickAccessItem>?)
- `storage` (OiStorageData?)
- Feature flags: `showSidebar`, `enableUpload`, `enableDelete`, `enableRename`, `enableMove`, `enableCopy`, `enableSearch`, `enableDragDrop`, `enableMultiSelect`, `enableFavorites`, `enableKeyboardShortcuts`
- `allowedUploadExtensions` (List<String>?)
- `maxUploadFileSize` (int?)

**Theme:** `context.components.fileExplorer` -> `OiFileExplorerThemeData`

**Use When:** File management, document libraries, media libraries.

---

#### OiFileManager
**Tags:** `file`, `manager`, `operations`, `advanced`
**Tier:** Module

Advanced file operations module.

---

#### OiActivityFeed
**Tags:** `activity`, `feed`, `log`, `events`, `stream`, `history`
**Tier:** Module

Activity log display with categories.

**Key Parameters:**
- `events` (List<OiActivityEvent>, required) — Each has `key`, `title`, `description`, `timestamp`, `icon`, `category`
- `label` (String, required)
- `onEventTap` (ValueChanged<OiActivityEvent>?)
- `onLoadMore` + `moreAvailable` + `loading`
- `emptyState` (Widget?)
- `showTimestamps` (bool, default: true)
- `categories` / `activeCategory` / `onCategoryChange`

**Use When:** Activity logs, audit trails, event streams.

---

#### OiNotificationCenter
**Tags:** `notification`, `inbox`, `bell`, `alerts`, `unread`
**Tier:** Module

Notification inbox with categories, read/unread, bulk actions.

**Key Parameters:**
- `notifications` (List<OiNotification>, required) — Each has `key`, `title`, `timestamp`, `body`, `read`, `icon`, `category`
- `label` (String, required)
- `onNotificationTap` / `onMarkRead` / `onMarkAllRead` / `onSnooze` / `onDismiss` callbacks
- `groupBy` (String Function(OiNotification)?)
- `unreadCount` (int)
- `showBadge` / `realTime` (bool)

**Use When:** App notification systems.

---

#### OiMetadataEditor
**Tags:** `metadata`, `key-value`, `properties`, `tags`, `attributes`, `editor`
**Tier:** Module

Edit structured metadata (key-value pairs, tags).

---

#### OiPermissions
**Tags:** `permissions`, `roles`, `access`, `matrix`, `security`, `admin`
**Tier:** Module

Permission matrix editor (roles vs resources).

---

#### OiChangelogView
**Tags:** `changelog`, `release-notes`, `versions`, `history`, `updates`
**Tier:** Module

Version-grouped changelog/release notes viewer with color-coded change type badges, optional search, and type filtering.

**Props:** `versions: List<OiVersionEntry>` (required), `label` (a11y, required), `onVersionTap`, `initiallyExpandedCount`, `showSearch`, `showTypeFilters`, `maxWidth`

**Sub-types:** `OiVersionEntry`, `OiChangeEntry`, `OiChangeType` (added/changed/fixed/removed/security/deprecated)

**Use When:** Product changelog pages, release notes modals, update history screens.
**Combine With:** `OiDialog`, `OiSheet`, `OiMarkdown`

---

#### OiConsentBanner
**Tags:** `consent`, `gdpr`, `cookie`, `privacy`, `compliance`, `legal`, `banner`
**Tier:** Module

GDPR/cookie consent banner with accept-all, reject-all, and manage-preferences actions. The preferences dialog lists each category with a toggle. Required categories are locked on.

**Props:** `categories: List<OiConsentCategory>` (required), `label` (a11y, required), `title`, `description`, `privacyPolicyLabel`, `onAcceptAll`, `onRejectAll`, `onSavePreferences`, `onPrivacyPolicyTap`, `visible`, `position` (OiConsentPosition: top/bottom), `maxWidth`

**Sub-types:** `OiConsentCategory` (key, name, description, required, defaultValue), `OiConsentPosition`

**Named constructors:** `.minimal()` — simplified two-button variant without manage-preferences

**Use When:** GDPR compliance, cookie consent, privacy preferences.
**Avoid When:** Simple notification banners — use `OiBanner`.

---

#### OiDevMenu
**Tags:** `debug`, `developer`, `dev-tools`, `feature-flags`, `environment`, `logs`, `internal`
**Tier:** Module

Developer/debug menu with environment switcher, feature flags panel, custom action buttons, and log viewer. Only render in debug/staging builds.

**Props:** `label` (a11y, required), `environments: List<OiDevEnvironment>?`, `currentEnvironment`, `onEnvironmentChange`, `featureFlags: List<OiFeatureFlag>?`, `featureFlagValues: Map<String, bool>`, `onFeatureFlagChange`, `actions: List<OiDevAction>?`, `logs: List<OiLogEntry>?`, `onCopyLogs`

**Sub-types:** `OiDevEnvironment`, `OiFeatureFlag`, `OiDevAction`, `OiLogEntry`, `OiLogLevel`

**Named constructors:** `.trigger()` — floating trigger button that opens the menu as a sheet

**Use When:** Debug builds, QA builds, internal tooling. Gate with `kDebugMode`.

---

#### OiDrawerNavigation
**Tags:** `drawer`, `navigation`, `sidebar`, `mobile`, `menu`, `hamburger`, `nested`
**Tier:** Module

Animated navigation drawer with user header, grouped sections, fast-toggle tiles, and nested submenus with slide animation.

**Props:** `sections: List<OiDrawerSection>` (required), `label` (a11y, required), `header: OiDrawerHeader?`, `footer: Widget?`, `selectedKey`, `onItemTap`, `width`, `showDividers`

**Sub-types:** `OiDrawerSection`, `OiDrawerHeader` (name, subtitle, avatarUrl, onTap), `OiDrawerItem` (key, label, icon, badge, children, onTap, disabled), `OiDrawerToggle`

**Use When:** Mobile-first navigation drawers, hamburger menus, side navigation panels.
**Combine With:** `OiPanel`, `OiAvatar`, `OiBadge`

---

#### OiFeedbackSheet
**Tags:** `feedback`, `rating`, `survey`, `nps`, `bug-report`, `sentiment`, `review`
**Tier:** Module

In-app feedback form with configurable rating input (stars or emoji sentiment), category selector, message input, and optional email field.

**Props:** `label` (a11y, required), `onSubmit: Function(OiFeedbackData)?`, `ratingType` (OiFeedbackRatingType: stars/sentiment), `categories: List<OiFeedbackCategory>?`, `showEmail`, `metadata: Map<String, String>?`, `thankYouTitle`, `thankYouDescription`

**Sub-types:** `OiFeedbackData` (category, rating, message, email, metadata), `OiFeedbackCategory` (bug/featureRequest/general/other), `OiFeedbackRatingType`

**Use When:** User satisfaction surveys, NPS collection, bug reporting forms.
**Combine With:** `OiSheet`, `OiDialog`

---

#### OiHelpCenter
**Tags:** `help`, `support`, `faq`, `knowledge-base`, `contact`, `documentation`, `search`
**Tier:** Module

Help center combining FAQ accordion, knowledge base articles, contact form, and feedback tab in a unified tabbed interface.

**Props:** `label` (a11y, required), `faq: List<OiFaqItem>?`, `articles: List<OiKnowledgeArticle>?`, `onContactSubmit`, `onFeedbackSubmit`, `showFaq`, `showContact`, `showKnowledgeBase`, `showFeedback`, `searchEnabled`

**Sub-types:** `OiFaqItem` (question, answer, category, keywords), `OiKnowledgeArticle` (key, title, content, category, tags, lastUpdated)

**Use When:** In-app help overlays, support pages, documentation hubs.
**Combine With:** `OiSheet`, `OiMarkdown`, `OiThreeColumnLayout`

---

#### OiMaintenancePage
**Tags:** `maintenance`, `downtime`, `error`, `404`, `503`, `offline`, `status`
**Tier:** Module

Full-page maintenance/downtime/error display with illustration, countdown timer, retry button, status page link, and social links.

**Props:** `title` (required), `label` (a11y, required), `description`, `illustration: Widget?`, `icon: IconData?`, `estimatedReturn: DateTime?`, `showCountdown`, `statusPageUrl`, `onRetry`, `retryLabel`, `socialLinks: List<OiSocialLink>?`, `maxWidth`

**Sub-types:** `OiSocialLink` (label, url, icon)

**Named constructors:**

- `.maintenance()` — pre-configured for scheduled maintenance
- `.notFound()` — 404 not found page
- `.serverError()` — 500 server error page
- `.offline()` — no internet connection page

**Use When:** Error pages (404/500), maintenance windows, offline detection screens.

---

#### OiMediaPicker
**Tags:** `media`, `picker`, `upload`, `gallery`, `image`, `file`, `camera`, `video`
**Tier:** Module

Media picker with gallery browsing, file selection, multi-select, upload progress indicators, and source selection (camera/gallery/file).

**Props:** `label` (a11y, required), `sources: List<OiMediaSource>?`, `allowedTypes: OiMediaType?`, `maxItems`, `maxFileSize`, `selected: List<OiMediaItem>?`, `onSelect`, `onRemove`, `uploadProgress: List<OiMediaUploadProgress>?`, `galleryItems: List<OiMediaItem>?`, `onLoadMoreGallery`, `moreGalleryAvailable`

**Sub-types:** `OiMediaItem` (key, url, name, size, type, thumbnailUrl), `OiMediaUploadProgress` (name, progress, error), `OiMediaSource`, `OiMediaType`

**Use When:** Profile photo upload, media attachments, file selection with preview.
**Combine With:** `OiSheet`, `OiImagePreviewCard`

---

#### OiOnboardingFlow
**Tags:** `onboarding`, `wizard`, `walkthrough`, `intro`, `tutorial`, `welcome`
**Tier:** Module

Multi-page onboarding flow with illustration/icon per page, progress dots indicator, and skip/next/done navigation.

**Props:** `pages: List<OiOnboardingPage>` (required), `label` (a11y, required), `onComplete`, `onSkip`, `onPageChange: ValueChanged<int>?`, `skipLabel`, `nextLabel`, `doneLabel`, `showSkip`, `showPageIndicator`, `maxWidth`

**Sub-types:** `OiOnboardingPage` (title, description, illustration, icon, backgroundColor)

**Use When:** New user flows, feature introductions, permission request walkthroughs.
**Combine With:** `OiDialog`, `OiSheet`

---

#### OiPricingTable
**Tags:** `pricing`, `plans`, `billing`, `subscription`, `comparison`, `features`, `saas`
**Tier:** Module

Pricing plan comparison table with feature matrix, billing cycle toggle (monthly/yearly), and recommended plan highlighting.

**Props:** `plans: List<OiPricingPlan>` (required), `label` (a11y, required), `features: List<OiPricingFeature>?`, `onPlanSelect: Function(OiPricingPlan, OiBillingCycle)?`, `onBillingCycleChange`, `billingCycle: OiBillingCycle?`, `showBillingToggle`, `yearlyDiscount`, `currencySymbol`, `showFeatureMatrix`, `maxWidth`, `mobileBreakpoint`

**Sub-types:** `OiPricingPlan` (key, name, description, monthlyPrice, yearlyPrice, features, recommended, billingCycle), `OiPricingFeature` (key, label, description), `OiBillingCycle` (monthly/yearly)

**Use When:** SaaS pricing pages, plan comparison, subscription upgrade prompts.
**Combine With:** `OiSubscriptionManager`, `OiBadge`

---

#### OiProfilePage
**Tags:** `profile`, `user`, `account`, `avatar`, `settings`, `linked-accounts`, `danger-zone`
**Tier:** Module

User profile page with avatar upload, editable fields, linked accounts (OAuth), and danger zone for account deletion.

**Props:** `profile: OiProfileData` (required), `label` (a11y, required), `onAvatarChange`, `onFieldSave: Function(String, dynamic)?`, `onPasswordChange`, `linkedAccounts: List<OiLinkedAccount>?`, `onAccountLink`, `onAccountUnlink`, `onDeleteAccount`, `sections: List<OiProfileSection>?`, `showDangerZone`

**Sub-types:** `OiProfileData` (name, email, avatarUrl, fields), `OiLinkedAccount` (provider, username, avatarUrl, connected), `OiProfileSection` (key, title, items)

**Use When:** User account pages, profile settings, account management.
**Combine With:** `OiSettingsPage`, `OiAvatar`

---

#### OiSearchOverlay
**Tags:** `search`, `overlay`, `spotlight`, `quick-find`, `autocomplete`, `keyboard`, `cmd-k`
**Tier:** Module

Full-screen search overlay with recent searches, async suggestions, category filters, and keyboard navigation. Cmd+K style.

**Props:** `label` (a11y, required), `onSearch: Function(String)?`, `onSuggestionTap: Function(OiSearchSuggestion)?`, `onRecentTap: Function(String)?`, `onClearRecents`, `categories: List<OiSearchCategory>?`, `recentSearches: List<String>?`, `placeholder`, `debounce: Duration?`, `maxRecents`, `emptyStateTitle`, `emptyStateDescription`, `errorStateTitle`, `errorStateDescription` (shown when `onSearch` throws), `maxWidth`

**Sub-types:** `OiSearchSuggestion` (key, title, subtitle, icon, category), `OiSearchCategory` (key, label, icon)

**Use When:** Global search overlays, command palettes, spotlight-style search.
**Combine With:** `OiThreeColumnLayout`, `OiPortal`

---

#### OiSettingsPage
**Tags:** `settings`, `preferences`, `configuration`, `toggles`, `sliders`, `options`
**Tier:** Module

Settings screen with grouped sections, searchable items, and multiple tile types: toggle, navigation, select (dropdown), and slider.

**Props:** `groups: List<OiSettingsGroup>` (required), `label` (a11y, required), `onSettingChanged: Function(String, String, dynamic)?` (groupKey, itemKey, value), `onNavigate: Function(String, String)?`, `onResetGroup: Function(String)?`, `onResetAll`, `searchEnabled`, `showResetButtons`

**Sub-types:** `OiSettingsGroup` (key, title, items), `OiSettingsItem` (key, title, subtitle, type, value, options, min, max, enabled, onTap), `OiSettingsItemType` (toggle/navigation/select/slider/info)

**Use When:** App settings screens, preferences pages, admin configuration panels.
**Combine With:** `OiProfilePage`, `OiSidebar`, `OiThreeColumnLayout`

---

#### OiSubscriptionManager
**Tags:** `subscription`, `billing`, `invoices`, `payment`, `plan`, `usage`, `saas`
**Tier:** Module

Subscription management page with current plan display, usage meters, billing history table, and payment method management.

**Props:** `currentPlan: OiSubscriptionPlan` (required), `label` (a11y, required), `usage: List<OiUsageQuota>?`, `invoices: List<OiInvoice>?`, `paymentMethod: OiPaymentMethodInfo?`, `onUpgrade`, `onDowngrade`, `onCancel: Future<bool> Function()?`, `onUpdatePayment`, `onInvoiceDownload: Function(OiInvoice)?`, `currencySymbol`

**Sub-types:** `OiSubscriptionPlan` (key, name, price, billingCycle, status, renewalDate, features), `OiUsageQuota` (label, used, limit, unit), `OiInvoice` (key, date, amount, status, downloadUrl), `OiPaymentMethodInfo` (brand, last4, expiry), `OiSubscriptionStatus`, `OiBillingCycle`

**Use When:** SaaS billing pages, subscription management, upgrade/downgrade flows.
**Combine With:** `OiPricingTable`, `OiTable`

---

### MODULES — Full Features (Admin)

---

#### [ADMIN] OiAppShell
**Tags:** `app`, `shell`, `layout`, `admin`, `sidebar`, `header`, `scaffold`
**Tier:** Module

Master layout scaffold for admin apps. Sidebar + top bar + breadcrumbs + content.

**Key Parameters:**
- `child` (Widget, required) — Main content
- `label` (String, required)
- `navigation` (List<OiNavItem>, required) — Each has `label`, `icon`, `route`, `children`, `badge`, `section`
- `leading` (Widget?) — Logo area
- `title` (Widget?) — Page title
- `actions` (List<Widget>?) — Top bar right side
- `userMenu` (Widget?) — OiUserMenu
- `sidebarCollapsible` (bool, default: true)
- `sidebarDefaultCollapsed` (bool, default: false)
- `sidebarWidth` / `sidebarCollapsedWidth` (double)
- `breadcrumbs` (List<OiBreadcrumbItem>?)
- `showBreadcrumbs` (bool, default: true)
- `mobileBreakpoint` (OiBreakpoint, default: medium)

**Behavior:**
- Desktop: sidebar + top bar + content
- Mobile: drawer + hamburger + content
- Sidebar collapse animates width

**Use When:** Any admin panel or dashboard app.
**Combine With:** OiUserMenu, OiThemeToggle, OiLocaleSwitcher, OiBreadcrumbs

---

#### [ADMIN] OiResourcePage
**Tags:** `resource`, `crud`, `admin`, `list`, `show`, `edit`, `create`, `scaffold`
**Tier:** Module

CRUD page scaffold. Title + action buttons + content area + optional filters/pagination.

**Key Parameters:**
- `title` (String, required)
- `label` (String, required)
- `child` (Widget, required)
- `variant` (OiResourcePageVariant, default: list) — list/show/edit/create
- `actions` (List<Widget>?)
- `filters` (Widget?) — Filter bar (list variant)
- `pagination` (Widget?) — Bottom pagination (list variant)
- `breadcrumbs` (List<OiBreadcrumbItem>?)
- `wrapInCard` (bool, default: true)

**Variant defaults:**
- list: CreateButton in actions, filters + pagination slots
- show: EditButton + DeleteButton in actions
- edit: SaveButton + CancelButton in actions
- create: SaveButton + CancelButton in actions

**Use When:** Admin CRUD pages.
**Combine With:** OiAppShell, OiTable, OiDetailView, OiForm

---

#### [ADMIN] OiAuthPage
**Tags:** `auth`, `login`, `register`, `signup`, `password`, `authentication`
**Tier:** Module

Pre-built authentication page layouts.

**Factory Constructors:**
- `.login(label:, onLogin:, logo:, title:, subtitle:, showRememberMe:, showForgotPassword:, onForgotPassword:, onRegister:, socialLogins:, footer:)`
- `.register(label:, onRegister:, logo:, title:, onLogin:, socialLogins:, extraFields:, terms:)`
- `.forgotPassword(label:, onSubmit:, logo:, onBackToLogin:)`
- `.resetPassword(label:, onSubmit:, logo:, onBackToLogin:)`

**OiSocialLogin:** `label`, `icon`, `onTap`

**Use When:** Any app with authentication.

---

### MODULES — Full Features (Shop)

---

#### [SHOP] OiCheckout
**Tags:** `checkout`, `payment`, `order`, `wizard`, `shop`, `e-commerce`
**Tier:** Module

Complete multi-step checkout flow (address -> shipping -> payment -> review).

**Key Parameters:**
- `items` (List<OiCartItem>, required)
- `summary` (OiCartSummary, required)
- `label` (String, required)
- `steps` (List<OiCheckoutStep>, default: [address, shipping, payment, review])
- `onShippingAddressChange` / `onBillingAddressChange` (ValueChanged<OiAddressData>?)
- `onShippingMethodChange` (ValueChanged<OiShippingMethod>?)
- `onPaymentMethodChange` (ValueChanged<OiPaymentMethod>?)
- `onPlaceOrder` (Future<OiOrderData> Function(OiCheckoutData)?)
- `onCancel` (VoidCallback?)
- `initialShippingAddress` / `initialBillingAddress` (OiAddressData?)
- `shippingMethods` (List<OiShippingMethod>?)
- `paymentMethods` (List<OiPaymentMethod>?)
- `countries` (List<OiCountryOption>?)
- `showSummary` (bool, default: true) — Persistent right column on desktop
- `sameBillingDefault` (bool, default: true)
- `currencyCode` (String, default: 'EUR')
- `placeOrderLabel` (String, default: 'Place Order')

**Layout:**
- Desktop: two columns — wizard left, summary right
- Mobile: single column — collapsible summary + wizard

**Use When:** E-commerce checkout.
**Combine With:** OiCartPanel (before), OiOrderTracker (after)

---

#### [SHOP] OiShopProductDetail
**Tags:** `product`, `detail`, `shop`, `e-commerce`, `gallery`, `variants`
**Tier:** Module

Complete product detail page.

**Key Parameters:**
- `product` (OiProductData, required)
- `label` (String, required)
- `onAddToCart` (VoidCallback?)
- `onVariantChange` (ValueChanged<OiProductVariant>?)
- `onQuantityChange` (ValueChanged<int>?)
- `onWishlist` (VoidCallback?)
- `selectedVariant` (OiProductVariant?)
- `quantity` (int, default: 1)
- `description` (Widget?) — Rich description
- `reviews` (Widget?) — Reviews tab content
- `specifications` (Widget?) — Specs tab content
- `related` (List<OiProductData>?) — Related products grid

**Use When:** Product detail pages in e-commerce.
**Combine With:** OiProductGallery, OiPriceTag, OiQuantitySelector

---

## Models

### OiNavigationItem
**Tags:** `navigation`, `item`, `destination`, `model`, `rail`, `bottom-bar`

Shared navigation destination model for `OiNavigationRail`, `OiBottomBar`, and `OiResponsiveShell`.

**Fields:** `icon` (IconData, required), `label` (String, required), `activeIcon` (IconData?), `badge` (Widget?), `tooltip` (String?), `semanticLabel` (String?)

**Factory Constructors:**
- `.fromLegacy(icon:, label:, badgeCount:, showBadge:)` — Converts from old `OiBottomBarItem`

---

### OiRailLabelBehavior (Enum)
**Tags:** `navigation`, `rail`, `label`, `enum`

Controls label visibility on `OiNavigationRail`.

**Values:** `all`, `selected`, `none`

---

### OiSnackBarPosition (Enum)
**Tags:** `snackbar`, `position`, `enum`

Position for `OiSnackBar` display.

**Values:** `bottom`, `top`

---

### OiResponsiveShellBreakpoints
**Tags:** `responsive`, `breakpoint`, `shell`, `config`

Breakpoint configuration for `OiResponsiveShell`.

**Fields:** `rail` (double, default: 600) — Width at which to switch from bottom bar to rail, `expanded` (double, default: 1200) — Width at which to show expanded rail

---

### OiFieldType (Enum)
**Tags:** `field`, `type`, `form`, `display`, `enum`

Controls how forms render inputs and how `OiFieldDisplay` formats values.

**Values:** `text`, `number`, `currency`, `date`, `dateTime`, `boolean`, `email`, `url`, `phone`, `time`, `select`, `checkbox`, `switchField`, `radio`, `slider`, `color`, `file`, `image`, `tag`, `tags`, `json`, `custom`

### OiProductData
**Tags:** `product`, `shop`, `e-commerce`, `catalog`, `item`

**Fields:** `key` (Object), `name` (String), `price` (double), `description` (String?), `compareAtPrice` (double?), `currencyCode` (String, default: 'USD'), `imageUrl` (String?), `imageUrls` (List<String>), `variants` (List<OiProductVariant>), `attributes` (Map<String, String>), `inStock` (bool), `stockCount` (int?), `rating` (double?), `reviewCount` (int?), `tags` (List<String>), `sku` (String?)

### OiProductVariant
**Tags:** `variant`, `option`, `sku`, `shop`

**Fields:** `key` (Object), `label` (String), `price` (double?), `imageUrl` (String?), `inStock` (bool), `stockCount` (int?), `attributes` (Map<String, String>)

### OiCartItem
**Tags:** `cart`, `shopping`, `line-item`, `order`

**Fields:** `productKey` (Object), `variantKey` (Object?), `name` (String), `variantLabel` (String?), `unitPrice` (double), `quantity` (int, default: 1), `imageUrl` (String?), `maxQuantity` (int?), `attributes` (Map<String, String>)
**Computed:** `lineTotal` (double) — `unitPrice * quantity`

### OiCartSummary
**Tags:** `cart`, `total`, `summary`, `checkout`

**Fields:** `subtotal` (double, default: 0), `discount` (double, default: 0), `discountLabel` (String?, e.g. "SUMMER20 (-20%)"), `shipping` (double, default: 0), `shippingLabel` (String?, e.g. "Express Shipping"), `tax` (double, default: 0), `taxLabel` (String?, e.g. "VAT 20%"), `total` (double, required), `currencyCode` (String, default: 'USD')

### OiFileNodeData
**Tags:** `file`, `node`, `path`, `metadata`

Represents a file/folder node with path, name, size, dates, permissions.

### OiFileExplorerController
**Tags:** `file`, `controller`, `state`

State management for OiFileExplorer.

### Settings Models
**Tags:** `settings`, `persistence`, `state`

All settings classes extend `OiSettingsData`, are `@immutable` with `const` constructors, and include `fromJson()`, `toJson()`, `copyWith()`. They persist widget state via `OiSettingsDriver`.

| Class | Widget | Key Fields |
|---|---|---|
| `OiAccordionSettings` | OiAccordion | `expandedIndices` (Set\<int\>) |
| `OiAppShellSettings` | OiAppShell | `sidebarCollapsed` (bool) |
| `OiCalendarSettings` | OiCalendar | `viewType` (month/week/day), `collapsedCategories` |
| `OiConsentBannerSettings` | OiConsentBanner | `consented` (bool), `preferences` (Map), `consentedAt` |
| `OiDashboardSettings` | OiDashboard | `cardPositions` (Map\<String, OiDashboardCardPosition\>) |
| `OiFileExplorerSettings` | OiFileExplorer | `viewMode`, `sortField`, `sortDirection`, `sidebarWidth`, `favoriteFolderIds`, `recentPaths` |
| `OiFilterBarSettings` | OiFilterBar | `activeFilters` (Map), `filterOrder` (List) |
| `OiGanttSettings` | OiGantt | `zoomLevel`, `scrollPosition`, `collapsedGroups` |
| `OiGroupedListSettings` | OiGroupedList | `collapsedGroups` (Set\<String\>) |
| `OiKanbanSettings` | OiKanban | `columnOrder` (List), `collapsedColumnKeys` (Set) |
| `OiListViewSettings` | OiListView | `layout` (list/grid/table), `activeSortId`, `activeFilters`, `pageSize` |
| `OiSidebarSettings` | OiSidebar | `mode` (full/compact/hidden), `width`, `collapsedSectionIds` |
| `OiSplitPaneSettings` | OiSplitPane | `dividerPosition` (double), `paneCollapsed` (bool) |
| `OiTableSettings` | OiTable | `columnOrder`, `columnVisibility`, `columnWidths`, `sortColumnId`, `sortAscending`, `activeFilters`, `pageSize`, `pageIndex`, `groupByColumnId`, `frozenColumns` |
| `OiTabsSettings` | OiTabs | `selectedIndex`, `tabOrder` (List\<int\>) |

All include `schemaVersion` (int, default: 1) for migration support.

---

### Models — Shop

---

#### [SHOP] OiShippingMethod
**Tags:** `shipping`, `delivery`, `model`, `shop`

**Fields:** `key` (Object), `label` (String), `description` (String?), `price` (double), `estimatedDelivery` (String?), `icon` (IconData?)

---

#### [SHOP] OiPaymentMethod
**Tags:** `payment`, `credit-card`, `model`, `shop`

**Fields:** `key` (Object), `label` (String), `icon` (IconData?), `lastFour` (String?), `expiryDate` (String?), `logo` (Widget?)

---

#### [SHOP] OiAddressData
**Tags:** `address`, `location`, `model`, `shop`

**Fields:** `firstName` (String?), `lastName` (String?), `company` (String?), `line1` (String), `line2` (String?), `city` (String), `state` (String?), `postalCode` (String), `country` (String), `phone` (String?)

---

#### [SHOP] OiOrderData
**Tags:** `order`, `model`, `shop`

**Fields:** `key` (Object), `orderNumber` (String), `createdAt` (DateTime), `status` (OiOrderStatus), `items` (List<OiCartItem>), `summary` (OiCartSummary), `shippingAddress` (OiAddressData?), `billingAddress` (OiAddressData?), `paymentMethod` (OiPaymentMethod?), `shippingMethod` (OiShippingMethod?), `timeline` (List<OiOrderEvent>?)

---

#### [SHOP] OiOrderEvent
**Tags:** `order`, `event`, `timeline`, `model`, `shop`

**Fields:** `timestamp` (DateTime), `title` (String), `description` (String?), `status` (OiOrderStatus)

---

#### [SHOP] OiOrderStatus (Enum)
**Tags:** `order`, `status`, `enum`, `shop`

**Values:** pending, confirmed, processing, shipped, delivered, cancelled, refunded

---

#### [SHOP] OiCouponResult
**Tags:** `coupon`, `discount`, `result`, `shop`

**Fields:** `valid` (bool), `message` (String?), `discountAmount` (double?)

---

#### [SHOP] OiCheckoutData
**Tags:** `checkout`, `data`, `model`, `shop`

**Fields:** `shippingAddress` (OiAddressData), `billingAddress` (OiAddressData), `shippingMethod` (OiShippingMethod), `paymentMethod` (OiPaymentMethod)

---

### Models — Admin

---

#### [ADMIN] OiSocialLogin
**Tags:** `auth`, `social`, `login`, `model`

**Fields:** `label` (String), `icon` (IconData), `onTap` (VoidCallback)

---

#### [ADMIN] OiCountryOption
**Tags:** `country`, `locale`, `model`

**Fields:** `code` (String), `name` (String), `states` (List<String>?)

---

#### [ADMIN] OiLocaleOption
**Tags:** `locale`, `language`, `model`

**Fields:** `locale` (Locale), `name` (String), `flagEmoji` (String?)

---

## Tools

### OiDynamicTheme
**Tags:** `theme`, `dynamic`, `runtime`, `switch`

Runtime theme modification (hot-swap themes).

### OiPlayground
**Tags:** `playground`, `sandbox`, `demo`, `testing`

Component showcase/sandbox for testing.

### OiThemeExporter
**Tags:** `theme`, `export`, `json`, `code`

Export theme as JSON or Dart code.

### OiThemePreview
**Tags:** `theme`, `preview`, `visual`

Visual theme preview interface.

---

## Utilities

### Formatters (`formatters.dart`)
**Tags:** `format`, `number`, `date`, `text`, `currency`

Number, date, and text formatting helpers.

### Color Utils (`color_utils.dart`)
**Tags:** `color`, `convert`, `hsl`, `lighten`, `darken`

Color manipulation (lighten, darken, HSL conversion).

### Calendar Utils (`calendar_utils.dart`)
**Tags:** `date`, `calendar`, `month`, `week`

Date/calendar calculation helpers. For day arithmetic use `OiCalendarUtils.addDays`, `daysBetween` and `fractionalDaysBetween`: they count calendar dates, where `Duration(days:)` and `difference().inDays` are off by a day around daylight-saving changes.

### File Utils (`file_utils.dart`)
**Tags:** `file`, `size`, `extension`, `mime`

File system utilities (size formatting, extension detection).

### Fuzzy Search (`fuzzy_search.dart`)
**Tags:** `search`, `fuzzy`, `match`, `filter`

Fuzzy string matching for search.

### Spring Physics (`spring_physics.dart`)
**Tags:** `animation`, `spring`, `physics`

Spring physics calculations.

---

## Icons — OiIcons

Static class with 1,950+ `IconData` constants backed by [Lucide](https://lucide.dev) v0.577.0, organized by category:

- **Arrows & Navigation:** `chevronLeft`, `chevronRight`, `chevronUp`, `chevronDown`, `chevronsLeft`, `chevronsRight`, `arrowLeft`, `arrowRight`, `arrowUp`, `arrowDown`, `undo2`, `redo2`, `trendingUp`, `externalLink`
- **Actions:** `plus`, `minus`, `x`, `check`, `search`, `download`, `upload`, `copy`, `send`, `share2`, `trash2`, `squarePen`
- **Files & Folders:** `file`, `fileText`, `filePlus`, `fileCheck`, `fileSearch`, `folder`, `folderOpen`, `folderPlus`, `archive`, `clipboardList`
- **Media & Communication:** `image`, `video`, `music`, `play`, `circlePlay`, `volume2`, `mail`, `messageSquare`, `messagesSquare`, `phone`, `bell`
- **Users & People:** `user`, `users`, `userPlus`, `circleUser`
- **Status & Feedback:** `circleCheck`, `circleAlert`, `triangleAlert`, `info`, `circleHelp`, `ban`
- **Layout:** `menu`, `layoutGrid`, `columns3`, `table`, `list`, `alignJustify`, `slidersHorizontal`
- **Data & Charts:** `barChart3`, `pieChart`, `trendingUp`, `presentation`
- **Devices & Hardware:** `monitor`, `server`, `database`, `cpu`, `lock`
- **Tools & Utilities:** `settings`, `search`, `clock`, `calendar`, `calendarDays`, `paperclip`, `link`, `scissors`
- **Appearance:** `sun`, `moon`, `eye`, `eyeOff`, `sparkles`, `paintbrush`, `palette`
- **Shapes:** `star`, `heart`, `flag`, `house`, `mapPin`, `shoppingCart`, `creditCard`, `tag`, `rocket`, `zap`
- **And 1,500+ more...** — browse all at [lucide.dev](https://lucide.dev)

Always use `OiIcons.xxx` instead of `Icons.xxx` from Material.

---

## Decision Matrix

Use this table to pick the right widget for your use case.

| I need... | Use this | Not this |
|---|---|---|
| **App root** | `OiApp` / `OiApp.router` | `MaterialApp` |
| **Any text** | `OiLabel.body()` / `.h1()` / etc. | `Text()` |
| **Any icon** | `OiIcon(icon:, label:)` | `Icon()` |
| **Any layout row** | `OiRow` | `Row` |
| **Any layout column** | `OiColumn` | `Column` |
| **Any grid** | `OiGrid` | `GridView` |
| **Page wrapper** | `OiPage` | `Scaffold` |
| **Content section** | `OiSection` | `Container` with padding |
| **Button** | `OiButton.primary()` / `.secondary()` / etc. | `ElevatedButton` / `TextButton` |
| **Text input** | `OiTextInput` | `TextField` |
| **Number input** | `OiNumberInput` | `TextField` with formatter |
| **Date input** | `OiDateInput` | `showDatePicker` |
| **Date+time input** | `OiDateTimeInput` | OiDateInput + OiTimeInput separately |
| **Dropdown** | `OiSelect` (small lists) / `OiComboBox` (large/async) | `DropdownButton` |
| **Checkbox** | `OiCheckbox` | `Checkbox` |
| **Switch** | `OiSwitch` | `Switch` |
| **Radio** | `OiRadio` | `Radio` |
| **Slider** | `OiSlider` | `Slider` |
| **Repeatable fields** | `OiArrayInput` | Custom dynamic form rows |
| **Card** | `OiCard` | `Card` |
| **List item** | `OiListTile` | `ListTile` |
| **Dialog** | `OiDialog.show()` | `showDialog()` |
| **Dialog that returns a value** | `showOiDialog<T>()` or `OiDialog.showAsync<T>()` | `showDialog()` |
| **Toast** | `OiToast.show()` | `ScaffoldMessenger` / `SnackBar` |
| **Bottom sheet** | `OiSheet.show()` | `showModalBottomSheet()` |
| **Sheet that returns a value** | `OiSheet.showAsync<T>()` | `showModalBottomSheet()` |
| **Pick a date via dialog** | `OiDatePicker.show()` | `showDatePicker()` |
| **Pick a time via dialog** | `OiTimePicker.show()` | `showTimePicker()` |
| **Navigation bar** | `OiBottomBar` (mobile) / `OiNavigationRail` (tablet) / `OiSidebar` (desktop) | `BottomNavigationBar` |
| **Responsive nav shell** | `OiResponsiveShell` | Custom adaptive layout |
| **Vertical nav rail** | `OiNavigationRail` | Custom icon column |
| **Tabs** | `OiTabs` | `TabBar` |
| **Drawer** | `OiDrawer` | `Drawer` |
| **Progress** | `OiProgress` | `CircularProgressIndicator` |
| **Tooltip** | `OiTooltip` | `Tooltip` |
| **Divider** | `OiDivider` | `Divider` |
| **Image** | `OiImage` | `Image` |
| **Data table** | `OiTable` | `DataTable` |
| **Data list page** | `OiListView` (module) | Custom list + filter + sort |
| **Detail page** | `OiDetailView` + `OiFieldDisplay` | Custom layout |
| **Form** | `OiForm` | Custom form widgets |
| **Multi-step form** | `OiWizard` | Custom stepper |
| **File manager** | `OiFileExplorer` | Custom file UI |
| **Chat** | `OiChat` | Custom chat UI |
| **Comments** | `OiComments` | Custom comment thread |
| **Kanban board** | `OiKanban` | Custom drag-drop board |
| **Dashboard** | `OiDashboard` | Custom grid layout |
| **Activity log** | `OiActivityFeed` | Custom timeline |
| **Notifications** | `OiNotificationCenter` | Custom notification list |
| **Sidebar nav** | `OiSidebar` | Custom navigation |
| **Filters** | `OiFilterBar` | Custom filter widgets |
| **Command palette** | `OiCommandBar` | Custom search dialog |
| **Star rating** | `OiStarRating` | Custom star row |
| **Gantt chart** | `OiGantt` | Third-party chart lib |
| **Calendar** | `OiCalendar` | Third-party calendar |
| **Timeline** | `OiTimeline` | Custom timeline |
| **Flow diagram** | `OiFlowGraph` | Third-party graph |
| **Pipeline view** | `OiPipeline` | Custom stage display |
| **Rich text editor** | `OiRichEditor` | flutter_quill directly |
| **Code display** | `OiCodeBlock` | Custom code widget |
| **Markdown** | `OiMarkdown` | flutter_markdown directly |
| **User avatar** | `OiAvatar` | `CircleAvatar` |
| **Status badge** | `OiBadge` | `Chip` |
| **Empty state** | `OiEmptyState` | Custom empty placeholder |
| **Loading** | `OiShimmer` / `OiSkeletonGroup` / `OiProgress` | Custom loading |
| **Copy text** | `OiCopyable` / `OiCopyButton` | Custom clipboard code |
| **Inline edit** | `OiEditableText` / `OiEditableSelect` / etc. | Custom inline edit |
| **Large list** | `OiVirtualList` (>100 items) | `ListView.builder` |
| **Form dropdown with validation** | `OiFormSelect` | `OiSelect` + manual `FormField` |
| **Switch with label tile** | `OiSwitchTile` | `OiListTile` + `OiSwitch` manually |
| **Checkbox with label tile** | `OiCheckboxTile` | `OiListTile` + `OiCheckbox` manually |
| **Radio with label tile** | `OiRadioTile` | `OiListTile` + `OiRadio` manually |
| **Segmented toggle (2-5)** | `OiSegmentedControl` | `OiButtonGroup(exclusive)` |
| **Date field with dialog** | `OiDatePickerField` | `OiDateInput` + manual dialog |
| **Date range field** | `OiDateRangePickerField` | Two `OiDateInput` + custom dialog |
| **Time field with dialog** | `OiTimePickerField` | `OiTimeInput` + manual dialog |
| **Tabs with content** | `OiTabView` | `OiTabs` + manual content switching |
| **Reorderable list** | `OiReorderableList` | `OiReorderable` (primitive) |
| **Form dialog with lifecycle** | `OiFormDialog.showCustom()` | `showOiDialog` + manual state |
| **Drag to reorder** | `OiReorderable` | `ReorderableListView` |
| **Pull-to-refresh** | `OiRefreshIndicator` | `RefreshIndicator` |
| **Scroll-to-top button** | `OiScrollToTop` | Custom FAB |
| **Page dots** | `OiPageIndicator` | Custom dot row |
| **Back button** | `OiBackButton` | Custom back icon |
| **Snackbar feedback** | `OiSnackBar.show()` | `ScaffoldMessenger` |
| **Sliver list** | `OiSliverList` | `SliverList` |
| **Sliver grid** | `OiSliverGrid` | `SliverGrid` |
| **Sticky scroll header** | `OiSliverHeader` | `SliverAppBar` |
| **Custom dialog shell** | `OiDialogShell` | Custom overlay |
| **Page transitions** | `OiPageRoute` / `OiTransitionPage` | `MaterialPageRoute` |
| **OTP input** | `OiTextInput.otp()` | Custom pin boxes |
| **Password input** | `OiTextInput.password()` | `TextField(obscure)` |
| **Swipe actions** | `OiSwipeable` | `Dismissible` |
| **Onboarding tour** | `OiTour` + `OiSpotlight` | Custom spotlight |
| **Metrics/KPI** | `OiMetric` | Custom number display |
| **User menu** | `OiUserMenu` | Custom avatar menu |
| **Admin app layout** | `OiAppShell` | Custom sidebar + header |
| **CRUD list page** | `OiResourcePage(variant: list)` | Custom page layout |
| **CRUD detail page** | `OiResourcePage(variant: show)` + `OiDetailView` | Custom detail layout |
| **CRUD edit page** | `OiResourcePage(variant: edit)` + `OiForm` | Custom form page |
| **Login page** | `OiAuthPage.login()` | Custom login form |
| **Register page** | `OiAuthPage.register()` | Custom register form |
| **Error page** | `OiErrorPage.notFound()` / `.forbidden()` | Custom error layout |
| **Standalone pagination** | `OiPagination` | Custom page buttons |
| **Bulk actions** | `OiBulkBar` | Custom selection toolbar |
| **Sort dropdown** | `OiSortButton` | Custom sort UI |
| **Data export** | `OiExportButton` | Custom export logic |
| **Theme toggle** | `OiThemeToggle` | Custom theme switch |
| **User account menu** | `OiUserMenu` | Custom avatar menu |
| **Language switcher** | `OiLocaleSwitcher` | Custom locale picker |
| **Product card** | `OiProductCard` | Custom product display |
| **Product detail page** | `OiShopProductDetail` | Custom product page |
| **Shopping cart** | `OiCartPanel` | Custom cart UI |
| **Mini cart preview** | `OiMiniCart` | Custom cart popover |
| **Checkout flow** | `OiCheckout` | Custom checkout wizard |
| **Price display** | `OiPriceTag` | OiLabel + manual formatting |
| **Quantity selector** | `OiQuantitySelector` | OiNumberInput |
| **Cart line item** | `OiCartItemRow` | Custom cart row |
| **Order summary** | `OiOrderSummary` | Custom summary layout |
| **Coupon input** | `OiCouponInput` | Custom code input |
| **Address form** | `OiAddressForm` | Custom address fields |
| **Shipping picker** | `OiShippingMethodPicker` | Custom radio list |
| **Payment picker** | `OiPaymentMethodPicker` | Custom payment selector |
| **Order status** | `OiOrderStatusBadge` | OiBadge with manual colors |
| **Order tracking** | `OiOrderTracker` | OiStepper manually |
| **Product gallery** | `OiProductGallery` | Custom image carousel |

---

## Best Practices

1. **Always wrap your app in `OiApp`** — it provides theme, overlays, undo, accessibility, and platform detection.
2. **Use `OiThemeData.fromBrand(color:)` for quick branding** — generates a complete color palette.
3. **Never hardcode colors** — always `context.colors.x`.
4. **Never use `Text()`** — always `OiLabel.variant()`.
5. **Never use `Row`/`Column`/`GridView`** — use `OiRow`/`OiColumn`/`OiGrid` with breakpoint.
6. **Provide `label`/`semanticLabel` on all interactive elements** — it's an accessibility requirement.
7. **Use modules when available** — `OiListView`, `OiKanban`, `OiChat` etc. save hundreds of lines.
8. **Use `OiFieldDisplay` for read-only data** — it handles formatting (dates, currencies, booleans).
9. **Use `OiForm` for data entry** — it handles validation, layout, and field rendering.
10. **Use `OiDetailView` for record details** — it formats and lays out fields in sections.
11. **Persist user preferences** — pass `settingsDriver` to widgets that support it.
12. **Use `OiVirtualList`/`OiVirtualGrid` for lists > 100 items** — prevents performance issues.
13. **Respect density** — use `OiDensityScope.of(context)` when sizing custom components.
14. **Test at all 5 breakpoints** — compact, medium, expanded, large, extraLarge.
15. **Provide both light and dark themes** when customizing colors.

16. **Returning values from dialogs:**
Use `showOiDialog<T>()` or `OiDialogShell.show<T>()` instead of Material's `showDialog()`.
The builder receives a `close` callback — call `close(result)` to dismiss and return a value.

```dart
final confirmed = await showOiDialog<bool>(context, builder: (ctx, close) {
  return Column(children: [
    OiLabel.body('Are you sure?'),
    OiButton.primary(label: 'Yes', onTap: () => close(true)),
    OiButton.ghost(label: 'No', onTap: () => close(false)),
  ]);
});
```

## Anti-Patterns

1. **DO NOT import `material.dart`** — obers_ui replaces Material entirely.
2. **DO NOT use `Scaffold`, `AppBar`, `BottomNavigationBar`** — use `OiPage`, custom headers, `OiBottomBar`.
3. **DO NOT hardcode colors** (`Colors.blue`, `Color(0xFF...)`) — use `context.colors`.
4. **DO NOT use `Text()` widget** — use `OiLabel`.
5. **DO NOT use `Icon()` widget** — use `OiIcon`.
6. **DO NOT use `Row`/`Column` directly** — use `OiRow`/`OiColumn` for responsive gap/collapse.
7. **DO NOT wrap inputs in `OiSurface` manually** — styled inputs handle their own frame.
8. **DO NOT create custom hover/focus effects** — rely on `OiTappable` and `OiEffectsTheme`.
9. **DO NOT hardcode safe area padding** — use platform-aware layout primitives.
10. **DO NOT build custom list/filter/sort UI** when `OiListView` module exists.
11. **DO NOT build custom form validation** when `OiForm` handles it.
12. **DO NOT build custom file management UI** when `OiFileExplorer` exists.
13. **DO NOT ignore the widget's `enabled` parameter** — always pass it for disabled states.
14. **DO NOT use `Icons.x`** — use `OiIcons.x`.

---

## Tags Index

Searchable keyword -> widget mapping for quick lookup.

| Tag | Widgets |
|---|---|
| `accordion` | OiAccordion |
| `action` | OiButton, OiIconButton, OiContextMenu |
| `activity` | OiActivityFeed, OiTimeline |
| `address` | OiAddressForm, OiAddressData |
| `admin` | OiListView, OiDashboard, OiSidebar, OiFilterBar, OiAppShell, OiResourcePage, OiAuthPage |
| `ai` | OiChatWindow |
| `alert` | OiDialog.alert, OiToast |
| `adaptive` | OiResponsiveShell |
| `animation` | OiAnimatedList, OiMorph, OiPulse, OiShimmer, OiSpring, OiStagger, OiPageTransitionType, OiPiecewiseCurve |
| `app` | OiApp |
| `appbar` | OiSliverHeader |
| `auth` | OiAuthPage, OiSocialLogin |
| `avatar` | OiAvatar, OiAvatarStack |
| `back` | OiBackButton |
| `badge` | OiBadge, OiBottomBar |
| `billing` | OiAddressForm, OiCheckout, OiSubscriptionManager, OiPricingTable |
| `board` | OiKanban |
| `boolean` | OiCheckbox, OiSwitch, OiFieldDisplay(boolean) |
| `breadcrumb` | OiBreadcrumbs, OiPathBar |
| `bulk` | OiBulkBar, OiProgress.bulk |
| `button` | OiButton, OiButtonGroup, OiIconButton, OiToggleButton |
| `button-group` | OiButtonGroup, OiSegmentedControl |
| `calendar` | OiCalendar, OiDatePicker, OiDateInput, OiDatePickerField |
| `carousel` | OiPageIndicator |
| `card` | OiCard, OiDashboardCard, OiFileGridCard |
| `cart` | OiCartItem, OiCartSummary, OiCartPanel, OiMiniCart, OiCartItemRow, OiQuantitySelector |
| `chart` | *(see obers_ui_charts package)* |
| `chat` | OiChat, OiChatMessage, OiTypingIndicator, OiChatWindow |
| `checkbox` | OiCheckbox, OiCheckboxTile |
| `checkout` | OiCheckout, OiCheckoutData |
| `clipboard` | OiCopyButton, OiCopyable, OiPasteZone, OiLabel.copyable |
| `clock` | OiTimePickerField, OiTimePicker, OiClockDial |
| `code` | OiCodeBlock, OiLabel.code, OiDiffView |
| `collapse` | OiAccordion, OiCard(collapsible) |
| `color` | OiColorInput, OiColorScheme, OiColorSwatch, OiColorPalettePicker, OiOklab, OiOklch, OiColorMix, OiHueInterpolation, OiSemanticColors, OiBrandPalette, OiColorRamp |
| `column` | OiColumn, OiTableColumn |
| `conversation` | OiChatWindow |
| `counter` | OiProgress.bulk |
| `combobox` | OiComboBox |
| `command` | OiCommandBar |
| `comment` | OiComments |
| `confirm` | OiButton.confirm, OiDialog.confirm, OiDeleteDialog |
| `container` | OiContainer, OiSurface, OiSurface.transparent, OiCard, OiDialogShell |
| `content` | OiTabView |
| `changelog` | OiChangelogView |
| `consent` | OiConsentBanner |
| `context-menu` | OiContextMenu |
| `copy` | OiCopyButton, OiCopyable, OiFieldDisplay(copyable), OiLabel.copyable |
| `coupon` | OiCouponInput, OiCouponResult |
| `crud` | OiListView, OiForm, OiDetailView, OiResourcePage |
| `currency` | OiFieldDisplay(currency), OiNumberInput |
| `dashboard` | OiDashboard, OiMetric |
| `data` | OiTable, OiDataGrid, OiDetailView, OiListView, OiFieldDisplay |
| `data-grid` | OiDataGrid, OiTable |
| `date` | OiDateInput, OiDatePicker, OiDatePicker.show, OiDatePickerField, OiDateRangePickerField, OiFieldDisplay(date) |
| `date-picker` | OiDatePicker, OiDatePicker.show, OiDatePickerField |
| `date-range` | OiDateRangePickerField, OiDateRangePreset |
| `delete` | OiDeleteDialog, OiButton.destructive |
| `delivery` | OiShippingMethod, OiShippingMethodPicker |
| `design-system` | OiColorPalettePicker |
| `debug` | OiDevMenu |
| `desktop` | OiStatusBar, OiMenuBar |
| `detail` | OiDetailView, OiFieldDisplay |
| `destination` | OiNavigationItem |
| `dialog` | OiDialog, OiDialog.showAsync, showOiDialog, OiDialogShell, OiDeleteDialog, OiNameDialog, OiRenameDialog, OiFormDialog |
| `dot` | OiStatusDot, OiStatusBarItem |
| `dots` | OiPageIndicator |
| `diff` | OiDiffView |
| `divider` | OiDivider |
| `drag` | OiDraggable, OiReorderable, OiReorderableList, OiDragGhost |
| `drag-and-drop` | OiDraggable, OiDropZone, OiReorderable, OiDragGhost |
| `drawer` | OiDrawer, OiDrawerNavigation |
| `dropdown` | OiSelect, OiComboBox, OiButton.split, OiFormSelect |
| `e-commerce` | OiCheckout, OiShopProductDetail, OiProductCard, OiPriceTag |
| `editor` | OiRichEditor, OiSmartInput |
| `email` | OiFieldDisplay(email), OiTextInput |
| `emoji` | OiEmojiPicker, OiReactionBar |
| `empty` | OiEmptyState |
| `error-page` | OiErrorPage |
| `explorer` | OiFileExplorer |
| `export` | OiThemeExporter, OiExportButton |
| `feed` | OiActivityFeed |
| `feedback` | OiStarRating, OiScaleRating, OiThumbs, OiSentiment, OiReactionBar, OiFeedbackSheet |
| `elevated` | OiSurface.elevated |
| `exclusive` | OiSegmentedControl, OiButtonGroup(exclusive) |
| `field` | OiFieldDisplay, OiFormField, OiDetailField, OiDatePickerField, OiDateRangePickerField, OiTimePickerField |
| `file` | OiFileExplorer, OiFileInput, OiFileIcon, OiFileTile, OiFileGridCard |
| `filter` | OiFilterBar, OiProductFilters, OiListView, OiTable, OiDateRangePickerField |
| `flow` | OiFlowGraph, OiStateDiagram |
| `folder` | OiFolderIcon, OiFolderTreeItem, OiNewFolderDialog |
| `form` | OiForm, OiFormField, OiFormSection, OiWizard, OiFormSelect, OiFormDialog, OiDatePickerField, OiDateRangePickerField, OiTimePickerField |
| `future` | showOiDialog, OiDialog.showAsync, OiSheet.showAsync, OiDatePicker.show, OiTimePicker.show |
| `gallery` | OiGallery, OiLightbox, OiProductGallery |
| `gantt` | OiGantt |
| `floating` | OiScrollToTop |
| `gesture` | OiTappable, OiSwipeable, OiDoubleTap, OiLongPressMenu, OiPinchZoom, OiRefreshIndicator |
| `gdpr` | OiConsentBanner |
| `go-router` | OiTransitionPage |
| `graph` | OiFlowGraph |
| `grid` | OiGrid, OiMasonry, OiVirtualGrid, OiFileGridView, OiGridZoomControls |
| `group` | OiButtonGroup, OiAccordion, OiFormSection |
| `header` | OiSliverHeader, OiPanelHeader, OiPageHeader |
| `hatch` | OiHatch |
| `heading` | OiLabel.h1, .h2, .h3, .h4 |
| `help` | OiHelpCenter |
| `hierarchy` | OiTree, OiFolderTreeItem |
| `i18n` | OiLocaleSwitcher, OiLocaleOption |
| `icon` | OiIcon, OiIconButton, OiFileIcon, OiFolderIcon |
| `ide` | OiThreeColumnLayout |
| `image` | OiImage, OiAvatar, OiGallery, OiLightbox, OiImageCropper, OiImageAnnotator, OiImagePreviewCard |
| `indicator` | OiProgress, OiLiveRing, OiPulse, OiStorageIndicator, OiPageIndicator, OiStatusDot |
| `inline-edit` | OiEditable, OiEditableText, OiEditableSelect, OiEditableDate, OiEditableNumber |
| `input` | OiTextInput, OiNumberInput, OiDateInput, OiTimeInput, OiDateTimeInput, OiSelect, OiFormSelect, OiComboBox, OiCheckbox, OiSwitch, OiRadio, OiSlider, OiTagInput, OiColorInput, OiFileInput, OiArrayInput, OiDatePickerField, OiDateRangePickerField, OiTimePickerField |
| `lazy` | OiSliverList, OiSliverGrid, OiVirtualList |
| `kanban` | OiKanban |
| `keyboard` | OiShortcutScope, OiShortcuts, OiCommandBar, OiFocusTrap, OiKbd |
| `kpi` | OiMetric |
| `label` | OiLabel |
| `layout` | OiRow, OiColumn, OiGrid, OiPage, OiSection, OiMasonry, OiWrapLayout, OiSpacer, OiThreeColumnLayout |
| `lightbox` | OiLightbox |
| `list` | OiListView, OiListTile, OiVirtualList, OiAnimatedList |
| `live` | OiLiveRing, OiCursorPresence, OiSelectionPresence |
| `llm` | OiChatWindow |
| `loading` | OiProgress, OiShimmer, OiSkeletonGroup, OiButton(loading), OiRefreshIndicator |
| `log` | OiActivityFeed, OiTimeline |
| `login` | OiAuthPage.login |
| `markdown` | OiMarkdown |
| `menubar` | OiMenuBar |
| `mermaid` | OiMarkdown |
| `media` | OiVideoPlayer, OiGallery, OiLightbox, OiImageCropper, OiImageAnnotator, OiMediaPicker |
| `menu` | OiNavMenu, OiContextMenu, OiBottomBar, OiSidebar, OiMenuBar, OiMenuItem |
| `message` | OiChat, OiChatMessage, OiToast |
| `metadata` | OiMetadataEditor, OiFileInfoDialog |
| `metric` | OiMetric |
| `maintenance` | OiMaintenancePage |
| `modal` | OiDialog, OiDialogShell, OiFocusTrap |
| `navigation` | OiSidebar, OiBottomBar, OiNavigationRail, OiTabs, OiBreadcrumbs, OiDrawer, OiNavMenu, OiResponsiveShell, OiPageRoute, OiTransitionPage, OiBackButton, OiNavigationItem, OiFilterableNavList, OiWorkflowStepper |
| `notification` | OiNotificationCenter, OiToast |
| `number` | OiNumberInput, OiFieldDisplay(number) |
| `onboarding` | OiTour, OiSpotlight, OiWhatsNew, OiOnboardingFlow |
| `order` | OiCartItem, OiCartSummary, OiProductData, OiOrderData, OiOrderEvent, OiOrderStatus, OiOrderStatusBadge, OiOrderSummary, OiOrderSummaryLine, OiOrderTracker |
| `otp` | OiTextInput.otp |
| `overlay` | OiDialog, OiDialogShell, OiToast, OiSnackBar, OiSheet, OiContextMenu, OiPopover, OiPanel |
| `page` | OiPageRoute, OiTransitionPage, OiPageIndicator |
| `palette` | OiColorPalettePicker |
| `pagination` | OiPaginationController, OiTable, OiListView, OiPagination, OiPageIndicator |
| `password` | OiTextInput.password |
| `panel` | OiPanel, OiResizable, OiSplitPane, OiPanelHeader |
| `path` | OiPathBar, OiBreadcrumbs |
| `pattern` | OiHatch |
| `payment` | OiPaymentMethod, OiPaymentMethodPicker |
| `permission` | OiPermissions |
| `phone` | OiFieldDisplay(phone) |
| `picker` | OiDatePicker, OiDatePicker.show, OiTimePicker, OiTimePicker.show, OiEmojiPicker, OiColorInput, OiDatePickerField, OiDateRangePickerField, OiTimePickerField |
| `pipeline` | OiPipeline, OiPipelineProgress |
| `pinned` | OiSliverHeader |
| `popover` | OiPopover |
| `pull-to-refresh` | OiRefreshIndicator |
| `phases` | OiWorkflowStepper |
| `presence` | OiAvatar(presence), OiCursorPresence, OiLiveRing |
| `preset` | OiColorPalettePicker |
| `preview` | OiImagePreviewCard |
| `price` | OiPriceTag |
| `pricing` | OiPricingTable, OiSubscriptionManager |
| `privacy` | OiConsentBanner |
| `product` | OiProductData, OiProductVariant, OiProductCard, OiProductGallery, OiShopProductDetail |
| `profile` | OiProfilePage |
| `progress` | OiProgress, OiStepper |
| `quantity` | OiQuantitySelector |
| `rail` | OiNavigationRail, OiRailLabelBehavior |
| `radio` | OiRadio, OiRadioTile |
| `refresh` | OiRefreshIndicator |
| `rating` | OiStarRating, OiScaleRating |
| `reaction` | OiReactionBar |
| `register` | OiAuthPage.register |
| `reorder` | OiReorderable, OiReorderableList, OiKanban |
| `resize` | OiResizable, OiSplitPane |
| `resource` | OiResourcePage |
| `responsive` | OiResponsive, OiBreakpoint, OiGrid, OiPage, OiResponsiveShell, OiSliverGrid |
| `route` | OiPageRoute, OiTransitionPage, OiPageTransitionType |
| `rich-text` | OiRichEditor, OiMarkdown |
| `row` | OiRow, OiListTile |
| `schedule` | OiCalendar, OiGantt, OiScheduler |
| `scroll` | OiVirtualList, OiVirtualGrid, OiInfiniteScroll, OiScrollbar, OiSliverList, OiSliverGrid, OiSliverHeader, OiScrollToTop, OiRefreshIndicator, OiScrollBehavior |
| `scroll-to-top` | OiScrollToTop |
| `shell` | OiAppShell, OiResponsiveShell, OiDialogShell |
| `sidebar-lite` | OiNavigationRail |
| `search` | OiSearch, OiComboBox, OiCommandBar, OiFilterBar, OiTextInput.search, OiSearchOverlay |
| `segmented` | OiSegmentedControl |
| `select` | OiSelect, OiComboBox, OiRadio, OiFormSelect |
| `selection` | OiRadioTile, OiSegmentedControl |
| `settings` | OiSettingsDriver, OiAccordionSettings, OiSwitchTile, OiCheckboxTile, OiRadioTile, OiSettingsPage, etc. |
| `sheet` | OiSheet, OiSheet.showAsync |
| `show-dialog` | showOiDialog, OiDialog.showAsync, OiDialogShell.show |
| `shipping` | OiShippingMethod, OiShippingMethodPicker |
| `shop` | OiProductData, OiCartItem, OiCartSummary, OiPriceTag, OiQuantitySelector, OiProductCard, OiCartItemRow, OiOrderSummaryLine, OiCouponInput, OiAddressForm, OiShippingMethodPicker, OiPaymentMethodPicker, OiOrderStatusBadge, OiCartPanel, OiMiniCart, OiOrderSummary, OiProductGallery, OiOrderTracker, OiCheckout, OiShopProductDetail, OiWishlistButton, OiStockBadge, OiProductFilters |
| `sidebar` | OiSidebar, OiFileSidebar |
| `skeleton` | OiSkeletonGroup, OiShimmer |
| `sliver` | OiSliverList, OiSliverGrid, OiSliverHeader |
| `slider` | OiSlider |
| `snackbar` | OiSnackBar |
| `social` | OiChat, OiComments, OiReactionBar, OiAvatarStack |
| `sort` | OiTable, OiListView, OiFilterBar, OiSortButton |
| `split` | OiSplitPane, OiButton.split |
| `state-diagram` | OiStateDiagram |
| `status` | OiStatusBar, OiStatusBarItem, OiStatusDot |
| `status-dot` | OiStatusDot |
| `stepper` | OiStepper, OiWizard, OiWorkflowStepper |
| `streaming` | OiChatWindow |
| `subscription` | OiSubscriptionManager, OiPricingTable |
| `suggestions` | OiChatWindow |
| `support` | OiHelpCenter |
| `swatch` | OiColorPalettePicker |
| `sticky` | OiSliverHeader |
| `stock` | OiStockBadge |
| `storage` | OiStorageIndicator, OiSettingsDriver |
| `surface` | OiSurface, OiSurface.transparent, OiSurface.elevated |
| `switch` | OiSwitch, OiSwitchTile |
| `switching` | OiTabView |
| `swipe` | OiTabView, OiSwipeable |
| `tab` | OiTabs, OiTabView |
| `tab-view` | OiTabView |
| `table` | OiTable, OiTableColumn, OiTableController |
| `tag` | OiTagInput, OiBadge |
| `text` | OiLabel, OiLabel.copyable, OiTextInput |
| `three-column` | OiThreeColumnLayout |
| `theme` | OiThemeData, OiColorScheme, OiDynamicTheme, OiThemePreview, OiThemeToggle |
| `thumbs` | OiThumbs |
| `tile` | OiSwitchTile, OiCheckboxTile, OiRadioTile, OiListTile |
| `time` | OiTimeInput, OiTimePicker, OiTimePicker.show, OiTimePickerField, OiRelativeTime |
| `time-picker` | OiTimePicker, OiTimePicker.show, OiTimePickerField |
| `timeline` | OiTimeline, OiGantt |
| `toast` | OiToast |
| `toggle` | OiToggleButton, OiSwitch, OiCheckbox, OiSwitchTile, OiSegmentedControl |
| `transparent` | OiSurface.transparent |
| `toolbar` | OiButtonGroup, OiFileToolbar, OiSliverHeader |
| `transition` | OiPageRoute, OiTransitionPage, OiPageTransitionType |
| `tooltip` | OiTooltip |
| `tour` | OiTour, OiSpotlight |
| `tracking` | OiOrderTracker |
| `tree` | OiTree, OiFolderTreeItem |
| `typography` | OiLabel, OiTextTheme |
| `upload` | OiUploadDialog, OiFileInput, OiFileExplorer |
| `url` | OiFieldDisplay(url) |
| `user` | OiAvatar, OiAvatarStack, OiUserMenu |
| `validation` | OiForm, OiFormField, OiTextInput, OiFormSelect, OiFormDialog, OiDatePickerField, OiDateRangePickerField, OiTimePickerField |
| `version` | OiImagePreviewCard |
| `video` | OiVideoPlayer |
| `virtual-scroll` | OiVirtualList, OiVirtualGrid |
| `visibility` | OiVisibility |
| `visualization` | OiFlowGraph, OiPipeline, OiStateDiagram |
| `wishlist` | OiWishlistButton |
| `wizard` | OiWizard, OiStepper |
| `workflow` | OiFlowGraph, OiPipeline, OiStateDiagram, OiWorkflowStepper, OiWorkflowTree |
| `zoom` | OiGridZoomControls |

---

## Planned / Not Yet Available

> **WARNING:** The following widgets are defined in concept specifications but are NOT yet implemented in the codebase. Do NOT attempt to use them. They are listed here for awareness of future direction only.

### Planned Layout

- **OiFlex** — Flex layout with responsive direction and wrap
- **OiFieldset** — Semantic form field grouping with legend
- **OiShow / OiHide** — Responsive visibility per breakpoint

### Planned Social/Messaging

- **OiMessageBubble** — Full message display with avatar, timestamp, reactions, thread
- **OiThreadSummary** — "3 replies" indicator with last-reply preview
- **OiReactionPicker** — Emoji picker for message reactions
- **OiMessageActions** — Context menu for messages (edit, delete, react, reply)
- **OiComposeBar** — Message composition area with formatting and file attach
- **OiUnreadIndicator** — Unread message separator + count badge
- **OiTimestamp** — Interactive timestamp with hover tooltip
- **OiThread** — Thread/reply view within OiChat

---

## Maintenance

This document must be kept in sync with the codebase. When widgets are added, modified, or removed:
1. Update the relevant section in this file
2. Update the Tags Index
3. Update the Decision Matrix if applicable
4. Move items from "Planned" to the main catalog when implemented
5. Update the doc/ documentation folder as well

---

## obers_ui_charts — Charts Package

> **Package:** `packages/obers_ui_charts`
> **Import:** `import 'package:obers_ui_charts/obers_ui_charts.dart';`
> **Prefix:** `Oi` (same as core, e.g. `OiLineChart`, `OiBarChart`, `OiGauge`)
> **Depends on:** `obers_ui` (core theme, tokens, and layout)

30+ chart types plus the building blocks (axes, legends, tooltips), interaction behaviors, scales, and dashboards for data visualization. Charts read their colors from `context.colors.chart` and `OiChartThemeData`, so they match the app theme. Every chart takes a `label` for accessibility (except `OiBubbleChart`, where it is optional). Data models come in two styles: a simple pre-mapped model (for example `OiLineSeries` + `OiLinePoint`) and a generic mapper-first model (for example `OiAreaSeries<T>` or `OiLineSeriesData<T>` with `xMapper` / `yMapper`) that binds straight to your own objects.

### CHARTS — Cartesian (Line, Area, Bar)

#### OiLineChart
**Tags:** `chart`, `line`, `trend`, `timeseries`, `cartesian`
**Tier:** Composite (charts)

The everyday x/y trend chart. Draws one or more lines from a list of `OiLineSeries`, each holding `OiLinePoint(x, y)` values. Legend appears automatically with two or more series.

**Key Parameters:**
- `label` (String, required) — accessibility label for the chart
- `series` (List<OiLineSeries>, required) — the lines; each has a `label` and a list of `OiLinePoint`
- `mode` (OiLineChartMode, default: straight) — `straight`, `stepped`, or `smooth` (also exposed as named constructors `.straight` / `.stepped` / `.smooth`)
- `xAxis` / `yAxis` (OiChartAxis<num>?, default: null) — axis config (labels, min, max, divisions, format)
- `showGrid` (bool, default: true) — background grid lines
- `showLegend` (bool, default: true) — legend when 2+ series
- `showPoints` (bool, default: false) — dot at each data point
- `stacked` (bool, default: false) — stack series cumulatively
- `onPointTap` (void Function(int, int)?, default: null) — series and point index on tap

Each `OiLineSeries` also takes `color`, `strokeWidth`, `dashed`, `fill`, `fillOpacity`. For a single series bound to your model, use `OiLineChart.fromData<T>(label:, data:, x:, y:)`.

**Use When:** Showing trends over time or comparing a few lines.
**Avoid When:** Comparing values across named categories (use OiBarChart) or showing volume/part-to-whole (use OiAreaChart).

---

#### OiAreaChart
**Tags:** `chart`, `area`, `volume`, `stacked`, `cartesian`
**Tier:** Composite (charts)

A line chart with the area below filled, for volume or part-to-whole trends. Unlike OiLineChart, each `OiAreaSeries<T>` maps values straight from your own model via `xMapper` / `yMapper`.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `series` (List<OiAreaSeries<T>>, required) — each has `id`, `label`, `data`, `xMapper`, `yMapper`
- `xAxis` / `yAxis` (OiChartAxis<num>?, default: null) — axis config
- `showGrid` (bool, default: true) — background grid lines
- `showLegend` (bool, default: true) — legend when 2+ series
- `showPoints` (bool, default: false) — dot at each data point
- `stacked` (bool, default: false) — stack cumulatively (or set a shared `stackGroup` per series)
- `onPointTap` (void Function(int, int)?, default: null) — series and point index on tap

Each `OiAreaSeries` also takes `fillOpacity` (default 0.3), `showLine` (default true), `color`, and `stackGroup`.

**Use When:** Emphasizing magnitude/volume or stacked part-to-whole over a continuous x.
**Avoid When:** You only need line trends (use OiLineChart) or a low/high band (use OiRangeAreaChart).

---

#### OiBarChart
**Tags:** `chart`, `bar`, `category`, `grouped`, `stacked`
**Tier:** Composite (charts)

Compares values across named categories. Build a list of `OiBarCategory`, each with a `label` and a list of `values` (one per series); for a single series give each category a one-element list.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `categories` (List<OiBarCategory>, required) — each has `label` and one value per series
- `mode` (OiBarChartMode, default: grouped) — `grouped`, `stacked`, `horizontalGrouped`, `horizontalStacked` (also named constructors)
- `series` (List<OiBarSeries>?, default: null) — named series for legend and colors
- `showValues` (bool, default: false) — print each value on its bar
- `showGrid` (bool, default: true) — background grid lines
- `showLegend` (bool, default: true) — legend when 2+ series
- `barRadius` (double, default: 4.0) — bar corner radius
- `yAxis` (OiChartAxis<num>?, default: null) — value axis config
- `onBarTap` (void Function(int, int?)?, default: null) — category and series index on tap

**Use When:** Comparing discrete categories, grouped or stacked.
**Avoid When:** X is continuous/time-based (use OiLineChart or OiAreaChart) or bars span start-to-end (use OiRangeBarChart).

---

#### OiRangeBarChart
**Tags:** `chart`, `range`, `gantt`, `timeline`, `bar`
**Tier:** Composite (charts)

Draws each bar spanning from a start value to an end value instead of from zero. Good for timelines and Gantt-style views. Each `OiRangeBarSeries<T>` maps a category, start, and end from your model.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `series` (List<OiRangeBarSeries<T>>, required) — each has `id`, `label`, `data`, `categoryMapper`, `startMapper`, `endMapper`
- `horizontal` (bool, default: true) — categories run down the y-axis (Gantt-style); `false` for vertical floating bars
- `showGrid` (bool, default: true) — background grid lines
- `xAxis` / `yAxis` (OiChartAxis<num>?, default: null) — value axis vs. category axis depending on orientation

Each `OiRangeBarSeries` also takes `color`, a per-item `colorMapper`, `visible` (default true), and `semanticLabel`.

**Use When:** Rendering task timelines or floating start-to-end bars.
**Avoid When:** Bars start at zero (use OiBarChart) or you need a shaded low/high band (use OiRangeAreaChart).

---

#### OiRangeAreaChart
**Tags:** `chart`, `range`, `band`, `confidence`, `area`
**Tier:** Composite (charts)

Shades a band between a low and a high value across an x-domain, for min/max envelopes or confidence bands. Each `OiRangeAreaSeries<T>` maps an x, a `yMin`, and a `yMax`, with an optional mid-line.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `series` (List<OiRangeAreaSeries<T>>, required) — each has `id`, `label`, `data`, `xMapper`, `yMinMapper`, `yMaxMapper`, and optional `midLineMapper`
- `showMidLine` (bool, default: true) — draw a center line when a `midLineMapper` is provided
- `fillOpacity` (double, default: 0.2) — opacity of the shaded band (0.0–1.0)
- `showGrid` (bool, default: true) — background grid lines
- `xAxis` / `yAxis` (OiChartAxis<num>?, default: null) — axis config

**Use When:** Showing a value range, uncertainty band, or min/max envelope over x.
**Avoid When:** You have discrete start/end bars (use OiRangeBarChart) or a single filled line (use OiAreaChart).

---

#### OiScatterPlot
**Tags:** `chart`, `scatter`, `correlation`, `points`, `cartesian`
**Tier:** Composite (charts)

Plots dots to show correlation between two variables. Pass a list of `OiScatterSeries`, each with a list of `OiScatterPoint(x, y)` values.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `series` (List<OiScatterSeries>, required) — each has a `label` and a list of `OiScatterPoint`
- `xAxis` / `yAxis` (OiChartAxis<num>?, default: null) — axis config
- `showGrid` (bool, default: true) — background grid lines
- `showLegend` (bool, default: true) — legend when 2+ series
- `onPointTap` (void Function(int, int)?, default: null) — series and point index on tap

Each `OiScatterSeries` also takes `color`, `pointRadius` (default 4.0), and a `shape` (`circle`, `square`, `diamond`, `triangle`).

**Use When:** Visualizing correlation or distribution of individual (x, y) points.
**Avoid When:** X is ordered/continuous and you want connected trends (use OiLineChart).

---

#### OiComboChart
**Tags:** `chart`, `combo`, `mixed`, `line`, `bar`
**Tier:** Composite (charts)

Draws several series types on one shared grid — mix line, area, bar, and scatter series (for example revenue bars behind a target line). Each series maps `x` and `y` from your model via `xMapper` / `yMapper`.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `series` (List<OiCartesianSeries<T>>, required) — mixed-type series: `OiComboBarSeries` (bars), `OiComboScatterSeries` (dots), `OiAreaSeries` (filled area), or any other `OiCartesianSeries` such as `OiLineSeriesData` (line)
- `xAxis` (OiChartAxis<dynamic>?, default: null) — x-axis config
- `yAxis` (OiChartAxis<num>?, default: null) — y-axis config
- `showGrid` (bool, default: true) — background grid lines
- `showLegend` (bool, default: true) — legend when 2+ series
- `onPointTap` (void Function(int, int)?, default: null) — series and point index on tap
- `theme` (OiComboChartTheme?, default: null) — overrides for series colors, grid, and bar radius

**Use When:** One chart must combine different series types on a shared coordinate system.
**Avoid When:** All series are the same type (use the dedicated chart, e.g. OiBarChart or OiLineChart).

---

#### OiCartesianChart
**Tags:** `chart`, `cartesian`, `low-level`, `custom`, `advanced`
**Tier:** Composite (charts)

The low-level base the other cartesian charts are built on. Reach for it only when you need the full pipeline: composable `behaviors` (tooltip, crosshair, zoom), a `controller`, multiple y-axes, `annotations`, `thresholds`, decimation, and settings persistence. You supply a `seriesBuilder` that paints series inside the computed plot area.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `series` (List<OiCartesianSeries<T>>, required) — mapper-first series to render
- `xAxis` (OiChartAxis<dynamic>?, default: null) — x-axis config
- `yAxes` (List<OiChartAxis<num>>?, default: null) — one or more y-axes for multi-axis charts
- `seriesBuilder` (Widget Function(context, viewport, visibleSeries)?, default: null) — paints series in the plot area; only the frame renders without it
- `behaviors` (List<OiChartBehavior>, default: const []) — tooltip, crosshair, zoom, selection, etc.
- `controller` (OiChartController?, default: null) — programmatic state; internal one used if null
- `annotations` (List<OiChartAnnotation>, default: const []) — reference lines, regions, points, labels
- `thresholds` (List<OiChartThreshold>, default: const []) — threshold reference lines
- `performance` (OiChartPerformanceConfig?, default: null) — decimation / rendering mode for large datasets
- `syncGroup` (OiChartSyncGroup?, default: null) — links viewport across charts
- `settings` (OiChartSettings?, default: null) — persists chart state

**Use When:** Building a custom cartesian chart or needing behaviors/multi-axis/annotations the wrappers do not expose.
**Avoid When:** Any standard chart fits — use OiLineChart, OiAreaChart, OiBarChart, OiScatterPlot, or OiComboChart instead.

### CHARTS — Distribution & Financial

#### OiHistogram
**Tags:** `chart`, `distribution`, `histogram`, `bins`, `frequency`
**Tier:** Composite (charts)

Groups continuous numbers into equal-width bins and draws one bar per bin to reveal the shape of a distribution. Use `OiHistogram.fromValues` for a single list of numbers; use the generic `OiHistogram<T>` with `OiHistogramSeries` (id, label, data, valueMapper) to map bins out of your own objects or plot multiple series. Import from `package:obers_ui_charts/obers_ui_charts.dart`.

**Key Parameters (`OiHistogram.fromValues`):**
- `label` (String, required) — accessibility label and default series label
- `values` (List<double>, required) — the numbers to bin
- `binCount` (int?, default: null) — number of bins; when null, chosen with the Sturges formula
- `binWidth` (double?, default: null) — fixed bin width, overrides `binCount`
- `showGrid` (bool, default: true) — draw background grid lines
- `cumulative` (bool, default: false) — overlay a cumulative frequency line
- `normalized` (bool, default: false) — show relative frequency (0 to 1) instead of raw counts
- `semanticLabel` (String?, default: null) — overrides the auto-generated screen-reader label

**Use When:** You want to see how often values fall into ranges (distribution shape, clustering, spread).
**Avoid When:** You are plotting one value per named category — use OiBarChart instead.

---

#### OiBoxPlotChart
**Tags:** `chart`, `distribution`, `box-plot`, `quartiles`, `statistics`
**Tier:** Composite (charts)

Shows the five-number summary (min, Q1, median, Q3, max) per category so distributions can be compared side by side. Generic `OiBoxPlotChart<T>` takes `series` of `OiBoxPlotSeries` (id, label, data, categoryMapper); give it raw measurements via `valuesMapper` to let the chart compute stats, or pass the pre-computed mappers (`minMapper`, `q1Mapper`, `medianMapper`, `q3Mapper`, `maxMapper`). Supply one API or the other. Import from `package:obers_ui_charts/obers_ui_charts.dart`.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `series` (List<OiBoxPlotSeries<T>>, required) — the boxes to draw
- `showMean` (bool, default: false) — draw a dot at the mean inside each box
- `showNotch` (bool, default: false) — draw a confidence-interval notch at the median
- `whiskerMode` (OiWhiskerMode, default: minMax) — `minMax`, `iqr1_5`, or `percentile5_95`; the latter two also plot outlier dots
- `horizontal` (bool, default: false) — run categories along the y-axis
- `showGrid` (bool, default: true) — draw background grid lines
- `yAxis` (OiChartAxis<num>?, default: null) — value-axis configuration
- `semanticLabel` (String?, default: null) — overrides the auto-generated screen-reader label

**Use When:** Comparing spread, median, and outliers across categories.
**Avoid When:** You only have a single value per category — use OiBarChart; for a full binned distribution use OiHistogram.

---

#### OiCandlestickChart
**Tags:** `chart`, `financial`, `candlestick`, `ohlc`, `time-series`
**Tier:** Composite (charts)

Plots four prices per period (open, high, low, close): a wick from low to high and a body from open to close. Bullish candles (close ≥ open) use the theme positive color, bearish use the negative color. Generic `OiCandlestickChart<T>` takes `series` of `OiCandlestickSeries` (id, label, data, xMapper, and the four price mappers openMapper/highMapper/lowMapper/closeMapper, plus optional bullColor/bearColor). Import from `package:obers_ui_charts/obers_ui_charts.dart`.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `series` (List<OiCandlestickSeries<T>>, required) — the candle series to draw
- `xAxis` (OiChartAxis<dynamic>?, default: null) — time or numeric x-axis configuration
- `yAxis` (OiChartAxis<num>?, default: null) — price-axis configuration
- `showGrid` (bool, default: true) — draw background grid lines
- `showLegend` (bool, default: true) — show a legend when there are multiple series
- `onCandleTap` (void Function(int, int)?, default: null) — called with series and candle index on tap
- `theme` (OiCandlestickChartTheme?, default: null) — overrides for grid, axis, bull, and bear colors
- `semanticLabel` (String?, default: null) — overrides the auto-generated screen-reader label

**Use When:** Visualizing OHLC financial price movement over time.
**Avoid When:** You only track a single price line over time — use OiLineChart or OiAreaChart.

---

#### OiWaterfallChart
**Tags:** `chart`, `waterfall`, `running-total`, `financial`, `steps`
**Tier:** Composite (charts)

Shows how a starting value grows and shrinks through a sequence of steps, each bar floating where the previous ended so gains and losses stack into a running total. Mark summary bars with `isTotal` to reset them to the baseline. Generic `OiWaterfallChart<T>` takes `series` of `OiWaterfallSeries` (id, label, data, categoryMapper, valueMapper, optional isTotal); only the first visible series renders. Import from `package:obers_ui_charts/obers_ui_charts.dart`.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `series` (List<OiWaterfallSeries<T>>, required) — the steps to draw (only the first visible series renders)
- `showConnectors` (bool, default: true) — draw lines between consecutive bar tops
- `positiveColor` (Color?, default: null) — color for increases; defaults to theme positive color
- `negativeColor` (Color?, default: null) — color for decreases; defaults to theme negative color
- `totalColor` (Color?, default: null) — color for total bars; defaults to theme neutral color
- `showGrid` (bool, default: true) — draw background grid lines
- `yAxis` (OiChartAxis<num>?, default: null) — value-axis configuration
- `semanticLabel` (String?, default: null) — overrides the auto-generated screen-reader label

**Use When:** Explaining how sequential positive/negative contributions build to a total (e.g. revenue breakdown, budget bridge).
**Avoid When:** Steps are independent categories with no running total — use OiBarChart.

---

#### OiBubbleChart
**Tags:** `chart`, `bubble`, `scatter`, `three-dimensional`, `size`
**Tier:** Composite (charts)

Plots each point by three values — x position, y position, and a size mapped to bubble radius. Use it when a scatter plot needs a third dimension (e.g. revenue by price and market size). Pass an `OiBubbleChartData` holding `OiBubbleSeries` (name, points) of pre-mapped `OiBubblePoint(x, y, size, label)`, plus an optional `OiBubbleSizeConfig` (minRadius, maxRadius, sizeLabel). Import from `package:obers_ui_charts/obers_ui_charts.dart`.

**Key Parameters:**
- `data` (OiBubbleChartData, required) — series and optional size configuration
- `label` (String?, default: null) — accessibility label; when null, one is generated from the data (optional here, unlike other charts — always pass it or `semanticLabel`)
- `semanticLabel` (String?, default: null) — alias for `label`
- `theme` (OiBubbleChartTheme?, default: null) — color and opacity overrides
- `interactionMode` (OiChartInteractionMode?, default: null) — force touch or pointer interaction
- `compact` (bool?, default: null) — force compact layout; when null, based on width

**Use When:** A scatter relationship needs a third (size) dimension per point.
**Avoid When:** Only x and y matter — use a scatter/line chart; for one value per category use OiBarChart.

---

#### OiSparkline
**Tags:** `chart`, `sparkline`, `inline`, `trend`, `micro-chart`
**Tier:** Composite (charts)

A tiny axis-less, label-less line that fits inside a table cell, list tile, or metric card to show a trend at a glance. Give it a flat list of numbers. Import from `package:obers_ui_charts/obers_ui_charts.dart`.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `values` (List<double>, required) — the numbers to plot
- `color` (Color?, default: null) — line color; defaults to theme primary color
- `fill` (bool, default: false) — fill the area below the line
- `fillOpacity` (double, default: 0.15) — opacity of the area fill when `fill` is on
- `strokeWidth` (double, default: 1.5) — line thickness
- `showLastPoint` (bool, default: false) — draw a dot at the last value
- `showMinMax` (bool, default: false) — draw dots at the lowest and highest values
- `height` (double, default: 32) — height in logical pixels
- `width` (double?, default: null) — width; when null, fills the available width

**Use When:** Embedding a compact trend indicator inline with other content.
**Avoid When:** You need axes, labels, tooltips, or a full-size trend view — use OiLineChart.

---

### CHARTS — Part-to-Whole & Hierarchy

#### OiPieChart
**Tags:** `chart`, `pie`, `proportion`, `part-to-whole`, `share`
**Tier:** Composite (charts)

Splits a circle into segments sized by value; the first chart to reach for when showing shares of a whole. Import from `package:obers_ui_charts/obers_ui_charts.dart`. Set `donut: true` for a hollow center.

**Key Parameters:**
- `label` (String, required) — accessibility label for the chart
- `segments` (List\<OiPieSegment\>, required) — the slices; each `OiPieSegment` has `label`, `value`, optional `color`
- `donut` (bool, default: false) — render with a hollow center
- `donutWidth` (double, default: 0.4) — ring width as a ratio of the radius when `donut` is on
- `centerLabel` (String?, default: null) — text shown in the donut center
- `showLabels` (bool, default: true) — draw segment labels on the chart
- `showPercentages` (bool, default: true) — draw each segment's percentage
- `showValues` (bool, default: false) — draw each segment's raw value
- `showLegend` (bool, default: true) — show a legend below the chart
- `onSegmentTap` (ValueChanged\<int\>?, default: null) — fires with the tapped segment index

**Use When:** Showing how a few categories divide a whole (traffic sources, budget split).
**Avoid When:** Many small segments or comparing precise values; use OiBarChart. For a headline number in the hole, prefer OiDonutChart.

---

#### OiDonutChart
**Tags:** `chart`, `donut`, `proportion`, `part-to-whole`, `summary`
**Tier:** Composite (charts)

A pie with a hollow center, ideal for placing a total or headline number in the middle via `centerLabel`. Takes the same `OiPieSegment` list as OiPieChart.

**Key Parameters:**
- `label` (String, required) — accessibility label for the chart
- `segments` (List\<OiPieSegment\>, required) — the slices; each has `label`, `value`, optional `color`
- `innerRadiusFraction` (double, default: 0.4) — inner radius as a fraction of the outer radius; higher is thinner
- `centerLabel` (String?, default: null) — text shown in the hollow center
- `showLabels` (bool, default: true) — draw segment labels
- `showPercentages` (bool, default: true) — draw each segment's percentage
- `showValues` (bool, default: false) — draw each segment's raw value
- `showLegend` (bool, default: true) — show a legend below the chart
- `onSegmentTap` (void Function(int)?, default: null) — fires with the tapped segment index
- `semanticLabel` (String?, default: null) — overrides `label` for screen readers

**Use When:** Part-to-whole split that also needs a summary value in the center.
**Avoid When:** You don't need the center hole; use OiPieChart.

---

#### OiFunnelChart
**Tags:** `chart`, `funnel`, `conversion`, `stages`, `flow`
**Tier:** Composite (charts)

Stacked stages that narrow from top to bottom, showing how a count drops across an ordered flow (like a signup funnel). Build stages with `OiFunnelStage`, widest first; each shows its percentage relative to the first stage.

**Key Parameters:**
- `label` (String, required) — accessibility label for the chart
- `stages` (List\<OiFunnelStage\>, required) — ordered stages; each `OiFunnelStage` has `label`, `value`, optional `color`
- `showValues` (bool, default: true) — show the raw value on each stage
- `showPercentages` (bool, default: true) — show the percentage of the first stage
- `formatValue` (String Function(double)?, default: null) — custom formatter for stage values
- `onStageTap` (ValueChanged\<int\>?, default: null) — fires with the tapped stage index

**Use When:** Sequential drop-off across ordered stages (conversion, pipeline).
**Avoid When:** Stages aren't ordered or don't strictly decrease; use OiBarChart.

---

#### OiRadialBarChart
**Tags:** `chart`, `radial`, `progress`, `arc`, `gauge-like`
**Tier:** Composite (charts)

Draws each value as a concentric arc ring on a shared 0-to-`maxValue` scale; reads well for progress-style metrics side by side. Mapper-first: pass one `OiRadialBarSeries<T>` with `categoryMapper` and `valueMapper` (the simplest item type is a plain record). Only the first visible series renders, one ring per data item.

**Key Parameters:**
- `label` (String, required) — accessibility label for the chart
- `series` (List\<OiRadialBarSeries\<T\>\>, required) — ring data; each series needs `id`, `label`, `data`, `categoryMapper`, `valueMapper`, optional `maxValue` (default 100) and `color`
- `startAngle` (double, default: -90) — start angle in degrees; -90 starts at the top
- `innerRadius` (double, default: 0.3) — hollow center as a fraction of the radius
- `barSpacing` (double, default: 4) — gap in pixels between rings
- `showLabels` (bool, default: true) — draw a label beside each ring
- `showBackground` (bool, default: true) — draw a full-circle track behind each ring
- `compact` (bool?, default: null) — force compact layout; when null, derived from width
- `semanticLabel` (String?, default: null) — overrides `label` for screen readers

**Use When:** Comparing a handful of progress/percentage metrics on one shared scale.
**Avoid When:** Showing part-to-whole of one total; use OiPieChart or OiDonutChart.

---

#### OiTreemap
**Tags:** `chart`, `treemap`, `hierarchy`, `nested`, `space`
**Tier:** Composite (charts)

Fills a rectangle with smaller rectangles sized by value; good for seeing where space or spend goes at a glance. Build nodes with `OiTreemapNode`, which take an optional `children` list for nested data.

**Key Parameters:**
- `label` (String, required) — accessibility label for the treemap
- `nodes` (List\<OiTreemapNode\>, required) — top-level nodes; each has `key`, `label`, `value`, optional `color` and `children`
- `showLabels` (bool, default: true) — draw a label inside each rectangle
- `showValues` (bool, default: false) — draw the value inside each rectangle
- `onNodeTap` (ValueChanged\<OiTreemapNode\>?, default: null) — fires with the tapped node

**Use When:** Comparing sizes of many categories (or nested categories) by area.
**Avoid When:** Precise value comparison matters; use OiBarChart. For radial drill-down, use OiSunburstChart.

---

#### OiSunburstChart
**Tags:** `chart`, `sunburst`, `hierarchy`, `tree`, `drill-down`
**Tier:** Composite (charts)

Draws a tree as concentric rings (center is the root, first ring is depth 1, etc.). Mapper-first over a flat list: give every node an id and parent id and it builds the tree; roots are nodes whose `parentId` returns null. Branch values are summed from children, so `value` only matters on leaves.

**Key Parameters:**
- `label` (String, required) — accessibility label for the chart
- `data` (List\<TNode\>, required) — flat list of nodes, including the root
- `nodeId` (String Function(TNode), required) — reads the unique id of a node
- `parentId` (String? Function(TNode), required) — reads the parent id; return null for a root
- `value` (num Function(TNode), required) — reads a leaf node's value
- `nodeLabel` (String Function(TNode), required) — reads a node's display label
- `maxDepth` (int?, default: null) — limit the number of rings drawn
- `centerContent` (Widget?, default: null) — widget shown in the center circle
- `onNodeTap` (void Function(TNode)?, default: null) — fires with the tapped item
- `compact` (bool?, default: null) — suppress arc labels; when null, derived from width
- `semanticLabel` (String?, default: null) — overrides `label` for screen readers

**Use When:** Showing a multi-level hierarchy where depth and share both matter.
**Avoid When:** Flat single-level data; use OiPieChart. For rectangular area layout, use OiTreemap.

---

#### OiHierarchicalChart
**Tags:** `chart`, `hierarchy`, `tree`, `base`, `custom`
**Tier:** Composite (charts)

The base tree builder behind OiTreemap and OiSunburstChart. It takes a flat list, builds a tree via `OiHierarchicalSeries`, and hands the computed roots to your `seriesBuilder` to draw. Reach for it only when you need a custom tree rendering; otherwise use OiTreemap or OiSunburstChart.

**Key Parameters:**
- `label` (String, required) — accessibility label for the chart
- `series` (OiHierarchicalSeries\<TNode\>, required) — data plus its mappers: `id`, `label`, `data`, `nodeIdMapper`, `parentIdMapper`, `valueMapper`, `nodeLabelMapper` (roots are items whose `parentIdMapper` returns null)
- `seriesBuilder` (Widget Function(context, viewport, roots)?, default: null) — renders the computed roots; without it the tree is built but nothing is drawn
- `emptyState` (Widget?, default: null) — shown when there is no data
- `loadingState` (Widget?, default: null) — shown while the controller reports loading
- `errorState` (Widget?, default: null) — shown when the controller reports an error
- `semanticLabel` (String?, default: null) — overrides `label` for screen readers

**Use When:** Building a bespoke hierarchical visualization not covered by the standard tree charts.
**Avoid When:** A treemap or sunburst fits; use OiTreemap or OiSunburstChart directly.

### CHARTS — Specialized (Radar, Gauge, Heatmap, Flow)

#### OiRadarChart
**Tags:** `radar`, `spider`, `chart`, `comparison`, `multi-axis`
**Tier:** Composite (charts)

A radar / spider chart that renders one or more series as overlapping polygons across shared radial axes. Reach for it to compare a few series on the same set of dimensions, like skill ratings or product scores.

**Key Parameters:**
- `axes` (List<String>, required) — axis labels around the perimeter
- `series` (List<OiRadarSeries>, required) — the polygons to draw; each `OiRadarSeries` takes `label`, `values` (one per axis), optional `color`, `fillOpacity` (default 0.2)
- `label` (String, required) — accessibility label
- `showLegend` (bool, default: true) — legend below the chart
- `showValues` (bool, default: false) — draw the numeric value at each vertex
- `maxValue` (double?, default: null) — radial scale max; defaults to the largest value
- `size` (double?, default: null) — chart diameter

Note: a mapper-first `OiRadarSeriesData<T>` exists for extracting values from domain models.

**Use When:** Comparing 2-4 series across the same handful of labeled dimensions.
**Avoid When:** Order around a circle encodes a value or you have one series of categories — use OiPolarAreaChart.

---

#### OiPolarChart
**Tags:** `polar`, `radial`, `base`, `custom-paint`, `pie`, `donut`
**Tier:** Composite (charts)

Base composite for radial layouts (pie, donut, radar). It handles arc layout, angular hit testing, center content, and behaviors, but paints nothing by itself — you pass a `seriesBuilder`. Use only when building a custom radial chart.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `series` (List<OiPolarSeries<T>>, required) — mapper-first data; each `OiPolarSeries` takes `id`, `label`, `valueMapper`, `labelMapper` required, plus optional `data`, `color`, `visible`
- `seriesBuilder` (Widget Function(context, viewport, visibleSeries)?, default: null) — draws the arcs; without it the chart is blank
- `angleAxis` (OiPolarAngleAxis?, default: null) — angle axis config
- `radiusAxis` (OiPolarRadiusAxis?, default: null) — radius axis config
- `centerContent` (Widget?, default: null) — center widget, e.g. a donut label
- `controller` (OiChartController?, default: null) — external controller

**Use When:** Building a bespoke radial chart the ready-made widgets do not cover.
**Avoid When:** You want a working radar, pie, or donut out of the box — use OiRadarChart or OiPieChart/OiDonutChart.

---

#### OiPolarAreaChart
**Tags:** `polar-area`, `radial`, `wedge`, `chart`, `cyclic`
**Tier:** Composite (charts)

Equal-angle wedges whose radius encodes a value. Reach for it when the order around the circle matters, like months of the year. Unlike OiPolarChart, it paints itself.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `series` (List<OiPolarAreaSeries<T>>, required) — mapper-first; each `OiPolarAreaSeries` takes `id`, `label`, `data`, `categoryMapper`, `valueMapper` required, plus optional `color`, `visible`. All visible series must have the same item count.
- `startAngle` (double, default: -90) — start angle in degrees; -90 starts at the top
- `showLabels` (bool, default: true) — category labels around the perimeter
- `showLegend` (bool, default: true) — legend below the chart
- `fillOpacity` (double, default: 0.65) — wedge fill opacity
- `compact` (bool?, default: null) — hide labels and legend; auto below 120 px wide

**Use When:** Cyclic categorical data where angular position is meaningful.
**Avoid When:** Comparing several series on named axes — use OiRadarChart.

---

#### OiGauge
**Tags:** `gauge`, `speedometer`, `kpi`, `single-value`, `progress`
**Tier:** Composite (charts)

A speedometer arc showing one value within a range. Reach for it to show CPU load, a score, or progress toward a target. It renders a single measurement, so there is no series to build.

**Key Parameters:**
- `value` (double, required) — the value the needle points to (clamped to min/max)
- `label` (String, required) — accessibility label
- `min` (double, default: 0) — range minimum
- `max` (double, default: 100) — range maximum
- `segments` (List<OiGaugeSegment>?, default: null) — colored range bands; each `OiGaugeSegment` takes `from`, `to`, `color` required, optional `label`
- `target` (double?, default: null) — goal marker on the arc
- `showValue` (bool, default: true) — show the numeric value below the arc
- `formatValue` (String Function(double)?, default: null) — custom value formatter
- `size` (double?, default: null) — gauge diameter

**Use When:** Displaying one metric against a known range or target.
**Avoid When:** Showing a value over time or many categories — use OiLineChart or OiBarChart.

---

#### OiHeatmap
**Tags:** `heatmap`, `grid`, `matrix`, `chart`, `intensity`
**Tier:** Composite (charts)

A grid of cells each colored on a low-to-high gradient by its value. Reach for it to show a small matrix, like activity by day and hour. Cells are placed by zero-based row and column index; the value shows inside each cell by default so color is never the only cue.

**Key Parameters:**
- `cells` (List<OiHeatmapCell>, required) — the grid cells; each `OiHeatmapCell` takes `row`, `column`, `value`, all required
- `label` (String, required) — accessibility label
- `rowLabels` (List<String>?, default: null) — labels down the left edge
- `columnLabels` (List<String>?, default: null) — labels across the top edge
- `minValue` / `maxValue` (double?, default: null) — color scale bounds; default to the data range
- `lowColor` / `highColor` (Color?, default: null) — gradient endpoints
- `showValues` (bool, default: true) — draw the value inside each cell
- `onCellTap` (ValueChanged<OiHeatmapCell>?, default: null) — cell tap callback

**Use When:** A small, index-addressed matrix of values.
**Avoid When:** Showing daily activity across a calendar year — use OiCalendarHeatmap.

---

#### OiCalendarHeatmap
**Tags:** `calendar-heatmap`, `contribution-grid`, `github`, `activity`, `time-series`
**Tier:** Composite (charts)

A GitHub-style contribution grid where columns are weeks and rows are days. Reach for it to show daily activity over weeks or a year. You supply your own data type and mapper functions; items on the same date are summed.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `data` (List<T>, required) — your activity records
- `dateMapper` (DateTime Function(T), required) — extracts the date from a record
- `valueMapper` (num Function(T), required) — extracts the value from a record
- `startDate` (DateTime?, default: null) — first date shown; defaults to one year before endDate
- `endDate` (DateTime?, default: null) — last date shown; defaults to today
- `colorScale` (OiColorScale?, default: null) — value-to-color mapping; defaults to a green scale
- `weekStartsOn` (int, default: DateTime.monday) — first day of each week column
- `showMonthLabels` / `showDayLabels` (bool, default: true) — axis labels
- `cellSize` (double, default: 12) / `cellSpacing` (double, default: 2) — cell geometry in px

**Use When:** Visualizing per-day activity across weeks or a full year.
**Avoid When:** A small arbitrary row/column matrix — use OiHeatmap.

---

#### OiMatrixChart
**Tags:** `matrix`, `base`, `custom-paint`, `heatmap`, `correlation`
**Tier:** Composite (charts)

Base composite for cell-grid charts like heatmaps and correlation matrices. It handles grid layout, color scaling, and cell hit testing, but you supply a `seriesBuilder` to paint the cells. Use only when building a custom grid.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `series` (List<OiMatrixSeries<T>>, required) — mapper-first; each `OiMatrixSeries` takes `id`, `label`, `rowMapper`, `columnMapper`, `valueMapper` required, plus optional `data`, `color`, `visible`
- `seriesBuilder` (Widget Function(context, viewport, visibleSeries)?, default: null) — draws the cells; without it the chart is blank
- `xAxis` / `yAxis` (OiChartAxis?, default: null) — axis config
- `colorScale` (OiColorScale?, default: null) — value-to-color mapping
- `controller` (OiChartController?, default: null) — external controller

**Use When:** Building a bespoke cell-grid chart the ready-made widgets do not cover.
**Avoid When:** You want a working grid out of the box — use OiHeatmap.

---

#### OiSankey
**Tags:** `sankey`, `flow`, `diagram`, `funnel`, `part-to-whole`
**Tier:** Composite (charts)

A Sankey diagram showing how an amount splits and flows between stages, like a budget or a conversion funnel. Nodes sit in columns derived from the link graph, and link width is proportional to value.

**Key Parameters:**
- `nodes` (List<OiSankeyNode>, required) — the nodes; each `OiSankeyNode` takes `key`, `label` required, optional `color`
- `links` (List<OiSankeyLink>, required) — the flows; each `OiSankeyLink` takes `source`, `target`, `value` required, optional `color`
- `label` (String, required) — accessibility label
- `showLabels` (bool, default: true) — label next to each node
- `showValues` (bool, default: false) — each node's total value
- `onNodeTap` (ValueChanged<OiSankeyNode>?, default: null) — node tap callback
- `onLinkTap` (ValueChanged<OiSankeyLink>?, default: null) — link tap callback

**Use When:** Tracing how quantities move and split between stages.
**Avoid When:** You need a fully custom flow/network layout — use OiFlowChart.

---

#### OiFlowChart
**Tags:** `flow`, `network`, `base`, `custom-paint`, `sankey`
**Tier:** Composite (charts)

Base composite for flow and network layouts (Sankey, alluvial). It handles node and link layout and flow scaling, but you supply a `seriesBuilder` to draw the bands. Use only when building a custom flow diagram.

**Key Parameters:**
- `label` (String, required) — accessibility label
- `series` (OiFlowSeries<TNode, TLink>, required) — a single mapper-first series taking `id`, `label`, `data`, `links`, `nodeIdMapper`, `nodeLabelMapper`, `sourceIdMapper`, `targetIdMapper`, `linkValueMapper` required, plus optional `color`, `visible`
- `seriesBuilder` (Widget Function(context, viewport, series)?, default: null) — draws nodes and links; without it the chart is blank
- `controller` (OiChartController?, default: null) — external controller

**Use When:** Building a bespoke flow or network diagram the ready-made widgets do not cover.
**Avoid When:** You want a working flow diagram out of the box — use OiSankey.

### CHARTS — Infrastructure, Behaviors, Scales & Theming

#### OiKpiBoard
**Tags:** `kpi`, `metrics`, `dashboard`, `sparkline`, `charts`
**Tier:** Module (charts)

Responsive Wrap-based grid of `OiKpiCard` widgets for showing key metrics with deltas, sparklines, and target progress. Column count adapts to available width (drops columns below a 160px minimum card width). Import from `package:obers_ui_charts/obers_ui_charts.dart`.

**Key Parameters:**
- `label` (String, required) — accessibility label for the board container
- `metrics` (List\<OiKpiMetric>, required) — the metrics to render; each has `id`, `title`, `value`, optional `previousValue`, `format`, `sparklineData`, `target`, `status`. Empty list shows an empty state.
- `columns` (int, default: 3) — preferred max column count; actual count reduces on narrow screens
- `cardStyle` (OiKpiCardStyle, default: standard) — `standard`, `compact`, or `detailed`, applied to every card
- `showSparklines` (bool, default: true) — inline sparklines when data available (ignored for compact)
- `showDeltas` (bool, default: true) — delta arrow and percentage change
- `showTargets` (bool, default: true) — target progress bar when a target is set (ignored for compact)
- `spacing` (double, default: 12.0) — gap between cards
- `settings` (OiChartSettingsDriverBinding?, default: null) — optional persistence of board config
- `semanticLabel` (String?, default: null) — overrides `label` for screen readers

**Use When:** Showing a top-of-dashboard row/grid of headline metrics with trend and target context.
**Avoid When:** Displaying a single metric (use `OiKpiCard` directly) or plotting a full time series (use `OiLineChart`).

---

#### OiKpiCard
**Tags:** `kpi`, `metric`, `card`, `sparkline`, `charts`
**Tier:** Module (charts)

Single-metric display card driven by one `OiKpiMetric`. Renders title, value, delta badge, optional sparkline, and target progress bar. Color adapts to the metric's `status` (onTrack=success, needsAttention=warning, critical=error, neutral=primary). Usually placed inside `OiKpiBoard` but usable standalone.

**Key Parameters:**
- `metric` (OiKpiMetric, required) — the metric data (`id`, `title`, `value`, optional `previousValue`, `format`, `sparklineData`, `target`, `status`)
- `style` (OiKpiCardStyle, default: standard) — `standard` (title/value/delta/sparkline/target), `compact` (title/value/delta only), or `detailed` (standard plus min/max/avg stats)
- `showSparkline` (bool, default: true) — show inline sparkline when data present (standard/detailed only)
- `showDelta` (bool, default: true) — show delta arrow and percentage change
- `showTarget` (bool, default: true) — show target progress bar when a target is set (standard/detailed only)

Note: `OiKpiCard` takes no `label`; accessibility text is derived from the metric title and value.

**Use When:** Displaying one headline number with trend, delta, and target context.
**Avoid When:** Showing many metrics at once (use `OiKpiBoard`) or a large interactive trend chart (use `OiLineChart`/`OiSparkline`).

---

#### OiAnalyticsDashboard
**Tags:** `dashboard`, `charts`, `grid`, `sync`, `analytics`
**Tier:** Module (charts)

Multi-panel dashboard that lays several charts out in a grid and can synchronize their hover/crosshair/selection interactions. Each panel is an `OiDashboardPanel` naming its grid position and holding a chart. Set a `syncGroup` and hovering one panel highlights the matching spot on the others.

**Key Parameters:**
- `label` (String, required) — accessibility label for the dashboard
- `panels` (List\<OiDashboardPanel>, required) — the chart panels; each has `id`, `title`, `gridPosition` (`OiGridPosition` with row/col/colSpan/rowSpan), and `chart`. Empty shows an empty state.
- `syncGroup` (String?, default: null) — links panels so hover and crosshair sync across them
- `columns` (int, default: 3) — logical grid columns; reduced on narrow screens
- `rowHeight` (double, default: 250.0) — height of each grid row in pixels
- `spacing` (double, default: 16.0) — gap between panels
- `filters` (List\<OiDashboardFilter>, default: []) — optional filter bar above the grid
- `onFilterChange` (ValueChanged\<List\<OiDashboardFilter>>?, default: null) — fires when a filter changes
- `semanticLabel` (String?, default: null) — overrides `label` for screen readers

**Use When:** Building a synced multi-chart analytics view with a fixed grid layout.
**Avoid When:** You need user-driven pivoting of one dataset (use `OiChartExplorer`) or a simple metric grid (use `OiKpiBoard`).

---

#### OiChartSurface
**Tags:** `surface`, `container`, `card`, `charts`, `theming`
**Tier:** Component (charts)

Themed container to sit a chart inside, built on `OiSurface`, matching the card background, border, and shadow of `OiCard` and the rest of the library. Default constructor is a card; named constructors switch the look.

**Key Parameters:**
- `child` (Widget, required) — the chart to render inside
- `padding` (EdgeInsetsGeometry?, default: varies by preset) — inner padding (16 card, 8 compact, 0 atom)
- `border` (OiBorderStyle?, default: null) — border override
- `gradient` (OiGradientStyle?, default: null) — background gradient, replaces fill color
- `halo` (OiHaloStyle?, default: null) — optional glow around the surface
- `semanticLabel` (String?, default: null) — accessibility label

Constructors: `OiChartSurface(...)` (card with shadow), `.atom(...)` (bare, no chrome/padding), `.compact(...)` (reduced padding), `.soft(...)` (tinted background, no shadow), `.frosted(...)` (frosted-glass backdrop blur).

**Use When:** Wrapping a chart so it visually matches surrounding cards.
**Avoid When:** The chart already sits inside an `OiCard` or needs no chrome (use `.atom` or omit).

---

#### OiChartLegend
**Tags:** `legend`, `series`, `toggle`, `charts`, `accessibility`
**Tier:** Composite (charts)

Shows a color marker and label per series with tap-to-toggle visibility and double-tap to isolate one series. Keyboard operable and moves below the chart on compact screens. Most charts render a legend for you via `showLegend`; reach for this directly only in custom layouts.

**Key Parameters:**
- `items` (List\<OiChartLegendItem>, required) — one entry per series; each has `id`, `label`, `color`, `visible`
- `position` (OiChartLegendPosition, default: bottom) — `top`, `bottom`, `left`, `right`, or `floating` (forced to `bottom` on compact)
- `markerShape` (OiLegendMarkerShape, default: square) — `square`, `circle`, `line`, `diamond`, or `triangle`
- `onToggle` (ValueChanged\<String>?, default: null) — fires with the tapped series id
- `onExclusiveFocus` (ValueChanged\<String>?, default: null) — fires on double-tap to isolate one series
- `itemBuilder` (OiLegendItemBuilder?, default: null) — custom legend-item builder
- `legendTheme` (OiChartLegendTheme?, default: null) — per-legend theme override
- `semanticLabel` (String?, default: null) — accessibility label for the legend container

**Use When:** Placing a legend yourself in a custom chart layout, or reusing the toggle UI outside a chart.
**Avoid When:** You want the legend to manage visibility state for you (use `OiChartSeriesToggle`) or the chart's built-in `showLegend` suffices.

---

#### OiChartSeriesToggle
**Tags:** `legend`, `series`, `visibility`, `toggle`, `charts`
**Tier:** Composite (charts)

Wraps `OiChartLegend` and owns the visibility logic, adding "Show All" / "Hide All" bulk controls. You hold the hidden set in your state and update it in `onVisibilityChanged`.

**Key Parameters:**
- `series` (List\<OiSeriesInfo>, required) — all series, each with `id`, `label`, `color`
- `onVisibilityChanged` (ValueChanged\<Set\<String>>, required) — fires with the updated set of hidden ids
- `hiddenSeriesIds` (Set\<String>, default: {}) — the currently hidden series
- `legendPosition` (OiChartLegendPosition, default: bottom) — position of the embedded legend
- `markerShape` (OiLegendMarkerShape, default: square) — marker shape for legend items
- `showBulkControls` (bool, default: true) — show the "Show All" / "Hide All" row
- `semanticLabel` (String?, default: null) — accessibility label for the control area

**Use When:** You want ready-made series show/hide with bulk controls and managed state.
**Avoid When:** You need a bare legend and manage visibility yourself (use `OiChartLegend`).

---

#### OiChartAxis
**Tags:** `axis`, `scale`, `ticks`, `grid`, `charts`
**Tier:** Composite (charts)

Configures a single axis, passed to a Cartesian chart's `xAxis` or `yAxis`. Generic over its domain type; use `OiChartAxis<num>` for a numeric axis. Omit it and the chart infers a sensible axis from the data.

**Key Parameters:**
- `label` (String?, default: null) — axis title shown beside the axis
- `scaleType` (OiAxisScaleType?, default: null/inferred) — `linear`, `logarithmic`, `time`, `category`, `band`, `point`, `quantile`, or `threshold`
- `position` (OiAxisPosition?, default: null) — `top`, `bottom`, `left`, or `right`
- `min` / `max` (double?, default: null) — fixed numeric range; determined from data when null
- `divisions` (int?, default: null) — number of grid divisions
- `labels` (List\<String>?, default: null) — fixed tick labels instead of generated ones
- `format` (String Function(double)?, default: null) — formats numeric tick values
- `formatter` (OiAxisFormatter\<TDomain>?, default: null) — typed formatter with theme/locale context (preferred for new code)
- `tickStrategy` (OiTickStrategy, default: auto) — `auto`, `even`, `all`, or `minMax`
- `showGrid` (bool, default: true) — draw grid lines for this axis
- `showAxisLine` (bool, default: true) — draw the axis line
- `showTickMarks` (bool, default: true) — draw tick marks
- `labelOverflow` (OiChartLabelOverflow, default: skip) — how to handle overlapping labels

**Use When:** You need a fixed range, custom tick formatting, a specific scale type, or a category axis.
**Avoid When:** The inferred default axis is fine (omit the parameter).

---

#### OiChartZoomControls
**Tags:** `zoom`, `controls`, `viewport`, `charts`, `touch`
**Tier:** Component (charts)

Touch-friendly zoom-in / zoom-out / reset buttons for driving a chart viewport. A thin control widget; you wire the callbacks to your zoom state or a chart controller/`OiZoomPanBehavior`.

**Key Parameters:**
- `onZoomIn` (VoidCallback, required) — called when the zoom-in (+) button is pressed
- `onZoomOut` (VoidCallback, required) — called when the zoom-out (−) button is pressed
- `onReset` (VoidCallback?, default: null) — called on reset; when null, no reset button is shown

Note: This widget takes no `label`; its buttons carry their own semantic labels.

**Use When:** Exposing explicit zoom buttons on a touch device alongside gesture-based zoom.
**Avoid When:** Gesture-only zoom is enough (use `OiZoomPanBehavior` on the chart directly).

---

#### OiChartExplorer
**Tags:** `explorer`, `pivot`, `interactive`, `charts`, `data`
**Tier:** Module (charts)

Interactive data-exploration widget (generic over your row type `T`). Users assign columns to X, Y, and group-by by tapping column chips (cycles X → Y → groupBy → unassigned) and switch chart type among line, bar, scatter, pie, heatmap, and histogram. Renders a column picker beside a live chart area.

**Key Parameters:**
- `label` (String, required) — accessibility label for the explorer
- `data` (List\<T>, required) — the domain objects to explore
- `columns` (List\<OiExplorerColumn\<T>>, required) — column descriptors; each has `id`, `label`, `accessor`, and `type` (`OiColumnType.numeric`/`categorical`/`date`)
- `initialChart` (OiExplorerChartType, default: line) — chart type on first render (ignored when `controller` is given)
- `xColumn` / `yColumn` / `groupBy` (String?, default: null) — initial axis/group column ids (ignored when `controller` is given)
- `controller` (OiExplorerController?, default: null) — external controller; when set, the widget is fully controlled and the initial* params are ignored
- `semanticLabel` (String?, default: null) — overrides `label` for screen readers

**Use When:** Letting users pivot and re-chart a single dataset interactively.
**Avoid When:** The layout is fixed and predetermined (use `OiAnalyticsDashboard` or a single chart).

---

#### OiChartSyncProvider
**Tags:** `sync`, `crosshair`, `hover`, `charts`, `inherited-widget`
**Tier:** Foundation (charts)

`InheritedWidget` that shares an `OiChartSyncGroup` coordinator with descendant charts so hover/crosshair, selection, and keyboard focus sync across them. Charts read it via `OiChartSyncProvider.of(context)`. `OiAnalyticsDashboard` sets this up automatically for its panels; use it directly for custom multi-chart layouts.

**Key Parameters:**
- `syncGroup` (String, required) — group name; charts sharing it participate in synced interactions (looked up in `OiChartSyncGroupRegistry`)
- `child` (Widget, required) — subtree containing the charts to sync
- `options` (OiChartSyncOptions, default: const OiChartSyncOptions()) — which channels sync: `syncCrosshair` (true), `syncSelection` (true), `syncViewport` (false), `syncKeyboardFocus` (true)

Alternate: `OiChartSyncProvider.withCoordinator({coordinator, child})` to supply an explicit `OiChartSyncGroup`.

**Use When:** Wiring hover/crosshair sync across charts in a custom (non-dashboard) layout.
**Avoid When:** Using `OiAnalyticsDashboard` (pass its `syncGroup` instead).

---

#### Chart Interaction Behaviors

Small attachable interaction objects passed to a Cartesian chart's `behaviors:` list. Each takes callbacks that fire as the user interacts so you keep your own state in sync. All extend `OiChartBehavior`.

- `OiZoomPanBehavior` — scroll-wheel zoom, pinch zoom, and drag pan. Params: `config` (`OiZoomPanConfig` with `minZoom` 0.5, `maxZoom` 20.0, `wheelZoomFactor` 0.1, `enableWheelZoom`, `enablePinchZoom`, `enableDragPan`), `onZoomChanged(zoomLevel, panOffset)`.
- `OiHoverSyncBehavior` — broadcasts the hover domain position to charts in the same sync group. Param: `onHoverPositionChanged(double? domainPosition)`.
- `OiSelectionBehavior` — manages point/series/domain-group/brush selection. Params: `mode` (`OiSelectionMode`, default `point`), `multiSelect` (default false), `onChanged(Set<(seriesId, index)>)`.
- `OiSeriesToggleBehavior` — tracks per-series visibility, usually driven by a legend. Param: `onVisibilityChanged(Map<String, bool>)`.
- `OiKeyboardExploreBehavior` — arrow-key navigation across points and series, Enter to select. Params: `onPointFocused(seriesIndex, pointIndex)`, `onPointSelected(seriesIndex, pointIndex)`, `onSelectionCleared`.

---

#### Chart Scales

Scales map a data domain to a pixel (or color) range and back; they power axis placement and value positioning. They live in obers_ui core (`lib/src/foundation/`, re-exported by the charts package) and are used to build charts. All extend `OiChartScale<T>`. You rarely construct them directly — set `scaleType` on an `OiChartAxis` instead — but they are available for custom rendering.

- `OiLinearScale` — continuous numeric domain mapped linearly to pixels.
- `OiLogarithmicScale` — continuous numeric domain mapped logarithmically.
- `OiTimeScale` — `DateTime` domain mapped linearly to pixels.
- `OiBandScale` — discrete string categories mapped to pixel bands with width (bar charts).
- `OiPointScale` — discrete string categories mapped to evenly-spaced points (no width).
- `OiCategoryScale` — discrete string categories mapped to pixel positions.
- `OiQuantileScale` — continuous numeric input bucketed into discrete output by quantiles.
- `OiThresholdScale` — continuous numeric input bucketed into discrete output by explicit thresholds.

---

#### Chart Theming

Charts read colors and visual tokens from the theme like everything else. Series colors come from `context.colors.chart`, an ordered categorical list. To customize charts globally, provide an `OiChartThemeData`, reachable at `context.components.chart`.

- `OiChartThemeData` — groups every visual token into optional sub-themes: `palette`, `axis`, `grid`, `legend`, `tooltip`, `crosshair`, `annotation`, `selection`, `state`, `motion`, and `density`. Override only what you need, e.g. `const OiChartThemeData(grid: OiChartGridTheme(dashPattern: [4, 2]), density: OiChartDensityTheme(lineWidth: 3))`. Accessed via `context.components.chart`.
- `OiChartPalette` — the color side of the theme. Fields: `categorical` (List\<Color>, series colors assigned by index and cycled), `positive`, `negative`, `neutral`, `highlight` (semantic colors), and optional `sequential` / `diverging` (List\<Color>? gradients for continuous scales like heatmaps). Build one with the `OiChartPalette.colors(scheme)` factory from a color scheme, or `OiChartPalette.atom(color:)` for a single-color chart.

#### Chart Internals (advanced)

The package also exports the low-level render widgets that the charts above compose. You rarely build these by hand; use the chart widgets and `OiChartSurface` instead. They exist for building a custom chart type: `OiChartCanvas`, `OiChartAxisWidget`, `OiChartCrosshairWidget`, `OiChartTooltipWidget`, `OiChartBrushWidget`, `OiChartAnnotationLayer`, and the per-chart legend widgets (`OiLineChartLegend`, `OiBarChartLegend`, `OiAreaChartLegend`, `OiBubbleChartLegend`, `OiBubbleChartSizeLegend`). For a normal legend, use `OiChartLegend`.

---

## obers_ui_autoforms — Auto-Form Package

> **Package:** `packages/obers_ui_autoforms`
> **Import:** `import 'package:obers_ui_autoforms/obers_ui_autoforms.dart';`
> **Prefix:** `OiAf` (e.g., `OiAfForm`, `OiAfTextInput`, `OiAfSelect`)
> **Depends on:** `obers_ui` (core), `collection` (deep equality)

### Overview

Controller-first, enum-keyed, context-bound stateful form handling for obers_ui. Controller defines data behavior (validation, visibility, derived fields); widgets define visual behavior (labels, hints, icons, layout).

### Quick Start

```dart
import 'package:obers_ui_autoforms/obers_ui_autoforms.dart';

// 1. Define field enum
enum MyField { name, email }

// 2. Define controller
class MyController extends OiAfController<MyField, Map<String, dynamic>> {
  @override
  void defineFields() {
    addTextField(MyField.name, required: true);
    addTextField(MyField.email, required: true, validators: [OiAfValidators.email()]);
  }

  @override
  Map<String, dynamic> buildData() => json();
}

// 3. Build UI
OiAfForm<MyField, Map<String, dynamic>>(
  controller: MyController(),
  onSubmit: (data, ctrl) async { /* save */ },
  child: OiColumn(children: [
    OiAfTextInput<MyField>(field: MyField.name, label: 'Name'),
    OiAfTextInput<MyField>(field: MyField.email, label: 'Email'),
    OiAfSubmitButton<MyField, Map<String, dynamic>>(label: 'Save'),
  ]),
)
```

### Key Types

| Type | Purpose |
|---|---|
| `OiAfController<TField, TData>` | Abstract form controller. Subclass to define fields. |
| `OiAfForm<TField, TData>` | Root widget providing scope to the subtree. |
| `OiAfFieldController<TField, TValue>` | Per-field runtime state (value, dirty, errors). |
| `OiAfFieldDefinition<TField, TValue>` | Immutable field specification. |
| `OiAfValidators` | 60+ built-in validators (Laravel-inspired). |
| `OiAfOption<T>` | Selectable option for select/radio/combo. |
| `OiAfSubmitResult<TData>` | Sealed: Success, Invalid, Failure. |

### Field Widget Catalog

| Widget | Wraps | Value Type |
|---|---|---|
| `OiAfTextInput<TField>` | `OiTextInput` | `String` |
| `OiAfNumberInput<TField>` | `OiNumberInput` | `num` |
| `OiAfCheckbox<TField>` | `OiCheckbox` | `bool?` |
| `OiAfSwitch<TField>` | `OiSwitch` | `bool` |
| `OiAfRadio<TField, TValue>` | `OiRadio<TValue>` | `TValue` |
| `OiAfSelect<TField, TValue>` | `OiSelect<TValue>` | `TValue` |
| `OiAfComboBox<TField, TValue>` | `OiComboBox<TValue>` | `TValue` |
| `OiAfDateInput<TField>` | `OiDateInput` | `DateTime` |
| `OiAfTimeInput<TField>` | `OiTimeInput` | `OiTimeOfDay` |
| `OiAfDateTimeInput<TField>` | `OiDateTimeInput` | `DateTime` |
| `OiAfDatePickerField<TField>` | `OiDatePickerField` | `DateTime` |
| `OiAfDateRangePickerField<TField>` | `OiDateRangePickerField` | `(DateTime, DateTime)` |
| `OiAfTimePickerField<TField>` | `OiTimePickerField` | `OiTimeOfDay` |
| `OiAfTagInput<TField>` | `OiTagInput` | `List<String>` |
| `OiAfSlider<TField>` | `OiSlider` | `double` |
| `OiAfColorInput<TField>` | `OiColorInput` | `Color` |
| `OiAfFileInput<TField>` | `OiFileInput` | `List<String>` |
| `OiAfSegmentedControl<TField, TValue>` | `OiSegmentedControl<TValue>` | `TValue` |
| `OiAfArrayInput<TField, TValue>` | `OiArrayInput` | `List<TValue>` |
| `OiAfRichEditor<TField>` | `OiRichEditor` | rich content |

### Aggregate Widgets

| Widget | Purpose |
|---|---|
| `OiAfErrorSummary<TField>` | Displays all form errors with focus-on-tap. |
| `OiAfSubmitButton<TField, TData>` | Submit button with loading state. |
| `OiAfResetButton<TField>` | Reset button with configurable mode. |

### Other Widgets

| Widget | Purpose |
|---|---|
| `OiAfScope<TField, TData>` | Provides the controller to a subtree. `OiAfForm` wraps this; use it directly when you do not want the form frame. |
| `OiAfDebugOverlay` | Development overlay showing each field's value, dirty state, and errors. |

### Controller Registration Helpers

```dart
addTextField(field, required: true, validators: [...])
addNumberField(field, min: 0, max: 100)
addBoolField(field, initialValue: false)
addSelectField<String>(field, options: [...])
addRadioField<String>(field, options: [...])
addDateField(field, minDate: ...)
addSliderField(field, min: 0, max: 100)
addFormValidator(validator)
```

### Validation Modes

| Mode | Behavior |
|---|---|
| `disabled` | Manual only |
| `onSubmit` | Validate on submit |
| `onBlur` | Validate on focus loss |
| `onChange` | Validate on every change |
| `onBlurThenChange` | **Default.** Validate on blur first, then on each change |
| `onInit` | Validate immediately |

### Controller Behavior

- `controller.set(field, value)` and `controller.patch(values)` are programmatic changes: they mark fields dirty but **not** touched. Pass `markTouched: true` to treat them like user edits. `restore(values)` in its default `patchCurrent` mode goes through `patch`, so a restored draft is dirty but untouched.
- `isValid` only looks at visible + enabled fields; `isDirty` and `isTouched` look at every registered field, hidden and disabled ones included.
- `rebase(values)` / `restore(values, mode: rebaseInitial)` re-evaluate `visibleWhen` / `enabledWhen` and recompute derived fields, like `reset()`. Two derived values are kept: one given in `values`, and one the user typed over a `stopAfterUserEdit` field.
- `OiAfForm` applies changed props (`enabled`, `validateMode`, `onSubmit`, …) to the attached controller on rebuild. An unchanged `enabled` prop leaves `controller.disable()` / `enable()` alone; a changed one notifies the controller's listeners after the frame.
- `submit()` never calls `onSubmit` with a value that was not validated. Fields that change, are reset, rebased, or hidden and shown again while async validators run are validated again before the verdict; `fieldController(f).isValidationCurrent` tells whether a field has a verdict for its current value.
- Call `controller.dispose()` when the owner goes away. It disposes the field controllers; async validators and a pending submit that finish later are ignored.
- Async validators: a run overtaken by a newer one (or by the value changing) never applies its result and resolves to the newer outcome, so typing during a slow submit does not fail a valid form.
- A derived-field cycle or a `dependsOn` naming an unregistered field throws a `StateError` from the controller constructor.
- `defineFields()` runs inside the base constructor: fields initialised in the declaration or initialiser list are available, fields assigned in the subclass constructor **body** are not.

### Tags

| Tag | Widgets |
|---|---|
| `autoform` | OiAfForm, OiAfController, OiAfTextInput, OiAfSubmitButton, ... |
| `form` | OiAfForm, OiAfErrorSummary, OiAfSubmitButton, OiAfResetButton |
| `validation` | OiAfValidators, OiAfValidationContext |

### Controlled admin presentations

- `OiAppShell`: optional `primaryNavigation`, `currentPrimaryRoute`,
  `onPrimaryNavigate`, `primaryLeading`, `primaryTrailing`, `navigationHeader`,
  `navigationFooter`, and `search`; theme geometry uses `components.appShell`.
- `OiPageHeader`: existing header plus `subtitle`, `metadata`, `leading`,
  `trailing`, `padding`, `titleVariant`; actions wrap on narrow screens.
- `OiPageLayout`: bounded `header`, `navigation`, `child`, `aside`, `footer`;
  `scrollable` selects owned scrolling, compact asides use `OiSheet`.
- `OiWizardLayout`: controlled `steps`, `currentStep`, `completedSteps`,
  `enabledSteps`, `onStepTap`, `header`, `child`, `footer`, `aside`; no form state.
- `OiWizardStepPresentation`: `title`, optional `description` and `summary`.
- `OiRadioTile.card`: rich `details` and `badge` around the standard radio choice.
- `OiTable`: controlled `expandedRowKeys`, `expandedRowBuilder`,
  `onExpandedRowsChanged`, all keyed through the existing `rowKey`.
- `OiFilterPanel`/`OiFilterSection`/`OiFilterInput`: expanded typed filters sharing
  `OiFilterDefinition` with the compact filter bar.
- `OiSheet`: `inset`, `header`, `footer`, `scrollable` on constructor/show/showAsync.
- `OiIconSource`: SVG string/asset/font replacements mapped by existing IconData
  tokens in `OiIconThemeData.sources`; all component icons use the shared renderer.
- `OiTextTheme.headingScale`: explicit responsive heading scale; null preserves
  legacy scaling. Component typography preserves TextStyle font variations.
- Charts: `OiBarPattern`, category patterns/colors/group, rich donut center/legend,
  and `OiChartLegendItem.value`.
- `OiCapacityIndicator`: semantic value/max progress, optional warning threshold,
  striped remainder, and `horizontal` label/track/value alignment.
- `OiRadioTileIndicator.check`: compact selected-only check with radio semantics.
- `OiAvatar.foregroundColor`: explicit initials/icon color for tinted identities.


`OiHatchPlaceholder(label:, height:)` renders a themed, static empty-selection region without a loading implication. `OiLabel.body` and `.variant` accept an optional `style` merged over the theme; explicit label colors still win. `OiInputFrame` associates its visible label and hint with the actual editable control for browser and screen-reader semantics. Rich radio cards expose one named selectable control including their detail text.

The `OiSegmentedControlThemeData` `subtitleStyle` and `subtitleGap` tokens style optional duration subtitles independently of labels. They participate in `copyWith`, equality, and automatic minimum-height calculation.

### Attached focus traversal

`OiApp` supplies reading-order traversal that ignores focus nodes whose render
objects are detached or have not been laid out. This protects browser view-focus
events during asynchronous form handoffs while preserving reading order for
attached controls. Custom nested traversal policies remain caller-controlled.

### Segment elevation and label-free switches

`OiSegmentedControlThemeData.selectedShadow` optionally paints elevation behind
the selected segment. It participates in theme copying and value equality.
`OiSwitch.semanticLabel` names a switch independently of its optional visible
label; `OiSwitchThemeData.thumbInset` controls the thumb's track inset (default 2).


## Reusable minimal layouts and media (2026-10-05)

These APIs are exported from `package:obers_ui/obers_ui.dart` and contain no
application or rendering dependencies.

- `OiBalancedText(text, variant: OiLabelVariant.h1, style: ..., textAlign: ...,
  maxLines: ..., overflow: ..., semanticsLabel: ..., strutStyle: ...,
  textHeightBehavior: ...)`: balances up to six lines using the exact painted
  font, locale, direction and system text scaler. Original accessible text and
  explicit newlines are preserved. Long/unbounded paragraphs use ordinary label
  wrapping. `OiLabel.variant` accepts the same strut/leading options;
  `OiLabel.resolveStyle(context)` returns the actual style for measurement.
- `OiTextTheme.headingScale`: `OiResponsive<double>` multiplying heading sizes.
  Use `const OiResponsive<double>(1)` when the design supplies explicit sizes.
  `textHeightBehavior` supplies shared leading policy for all labels.
- `OiChoiceScale<T>(options: List<OiChoiceScaleOption<T>>, value: T, label: String,
  onChanged: ValueChanged<T>?)`: controlled discrete scale. Values must be unique.
  Options have `value`, `label`, `enabled`. Radio group semantics, roving Tab focus,
  reading-direction arrows, Home/End, disabled-choice skipping, and reflow for
  narrow/large-text layouts are included. Theme: `components.choiceScale` /
  `OiChoiceScaleThemeData` (label styles, marker/line colors and geometry).
- `OiMediaTile(child: Widget, label: String, selected: bool, onChanged:
  ValueChanged<bool>?, enabled: bool, aspectRatio: double, overlays: List<Widget>,
  style: OiMediaTileThemeData?)`: source-independent selection frame. Overlays
  remain opaque; selection borders do not move content. A null callback is
  read-only. Theme: `components.mediaTile` (radius, fill, outline, unselected
  opacity/desaturation, transition duration). Reduced motion disables animation.
- `OiDockedPage(child: Widget, header: Widget?, dock: Widget?, centered: bool,
  maxWidth: double?, scrollController: ScrollController?)`: bounded page composed
  with `OiPageLayout`; safe areas, keyboard insets, fixed chrome and independently
  scrolling body. Parent must provide bounded height and must not consume the
  same keyboard inset. Theme: `components.dockedPage` /
  `OiDockedPageThemeData` (responsive header/body/body-with-header/dock padding,
  maximum content width, background and dock decoration).
- `OiImage`, `.decorative`, `.provider`: `cacheWidth`, `cacheHeight` are optional
  physical decode pixel bounds; `filterQuality` defaults to medium. Multiply
  logical thumbnail bounds by device pixel ratio. Original media is untouched.
- `OiButtonThemeScope(theme: OiButtonThemeData(...), child: ...)` now resolves
  partial overrides over `components.button`, including nested size/variant
  styles. The nearest scope wins. Unspecified global tokens are retained.
  Theme/size/variant data also expose `merge` for partial overrides.
- `OiTappable.focusNode`: optional caller-owned focus node; its owner disposes it.

### Current text input tokens

`OiTextInputThemeData` supports `textStyle`, `labelStyle`, `labelGap`,
`supportingGap`, `height` (minimum surface height, grows with text),
`contentPadding`, `multilineContentPadding`, border/focus/background colors,
and `borderRadius`. `OiTextInput` and `OiFieldLabel` resolve these tokens;
use a scoped `OiThemeScope` only when the field presentation differs.

`OiRow.textBaseline` forwards an explicit `TextBaseline` when using
`CrossAxisAlignment.baseline`; collapsed columns use start alignment.

`OiMediaStrip(children: List<Widget>, itemExtent: double, itemAspectRatio: double = 1,
gap: double?, outlinePadding: double?, horizontalBleed: double?,
contentPadding: EdgeInsetsGeometry?, controller: ScrollController?)` lays out
uniform media in an outline-safe horizontal scroller. It requires bounded width. The first item
aligns with the surrounding gutter; outline padding bleeds outside the gutter
and increases the strip height. Gap/padding default to theme spacing.
`itemExtent` is width; height is width divided by `itemAspectRatio`.
`contentPadding` supports directional gutters and independent vertical space;
`horizontalBleed` defaults to outline padding. For a tappable edge-to-edge
carousel, use a full-width parent and content gutters inside the strip.
Overflow outside a narrow ancestor only provides paint space, not a larger hit area.
`OiMediaTileThemeData.selectedBorder` supports `BorderSide.strokeAlignOutside`;
external outlines paint without changing or clipping item bounds.

`OiVisualSnapshot.capture(RenderObject root, viewport: Rect)` captures visible
painted paragraphs after a frame, including labels excluded from semantics.
`texts` contains logical layout/visible bounds, tight line boxes and resolved
font tokens. Offstage, transparent and fully clipped children are excluded.
RenderView input uses its logical child origin, avoiding DPR multiplication.
This read-only diagnostic adds no widgets and has no web/application dependency;
tight font boxes describe metrics, not glyph ink pixels.

`OiChoiceScaleThemeData.lineOffset` optionally specifies the connecting line's
top inset; null keeps it centered in the shared marker row. Up/Down move through
choices in option order, independent of reading direction.

`OiDockedPage.slivers(slivers: List<Widget>, header:, dock:, maxWidth:,
scrollController:)` supplies a lazy `CustomScrollView` beneath the same fixed
header/dock and safe-area/keyboard handling. Both constructors accept an optional
`bodyPadding: EdgeInsetsGeometry` override for content with its own section
gutters; header/dock insets remain themed. Body padding and maximum width match
the intrinsic child constructor. Compose existing `OiSliverGrid`/`OiSliverList`
for large collections; vertical centering applies only to intrinsic children.

`OiTappable.semanticHint` attaches context to the named action.
`semanticContainer: true` isolates it from surrounding indexed/sliver semantics.
The default is false, preserving enclosing radio/checkbox flag merging.
