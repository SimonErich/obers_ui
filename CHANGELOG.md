# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Versions 0.1.0 to 0.1.2 were never tagged. Their sections are reconstructed
from the git history, using the commits that changed `version:` in
`pubspec.yaml` as the release boundaries.

## [Unreleased]

- Combobox dropdowns use the native search input with explicit editor semantics,
  retain the latest asynchronous result, ignore responses after closing, and
  safely handle arrow navigation while no results are available.
- Raw text inputs use Flutter's text-selection gesture handling, so a click
  cannot reset the caret after typing starts. Word selection works with
  placeholders as well as ordinary inputs.
- Table empty and loading states stay within the visible viewport while wide
  headers scroll; populated rows retain synchronized horizontal scrolling.
- Empty states use compact spacing in short panels and retain vertical scroll
  access to longer descriptions and actions instead of overflowing.
- Add asynchronous `OiAutocomplete` with stale-result protection, keyboard
  selection, localized empty state and automatic reset after selection.
- Wizard controls accept localized labels; sheets can preserve initial focus.
  Checkbox label spacing and quantity suffixes are configurable.
- Toasts support external expiry timers, pause/resume callbacks and localized
  dismissal controls. Raw text inputs enforce maximum grapheme length after
  caller-provided formatters.

- Icon buttons honor their requested variant surface, border and interaction
  colors while preserving square bounds. Detailed steppers can opt into an
  intrinsic connected timeline rail, with appearance from `OiStepperThemeData`;
  ordinary layouts retain their defaults.
- Scrollable page layouts can opt compact headings/navigation into the body
  scroll while retaining a pinned footer and unchanged desktop layout.

- Navigation items can show contextual branches and semantic code identifiers;
  ordinary nested groups retain their previous presentation. Contextual groups
  stay visible and their decorative stroke has an independent theme color. Breadcrumbs honor
  the text link role and optional shell link overrides.
- Chart axis themes expose an optional plot-to-label gap, retaining existing
  defaults when omitted. Radio tiles expose optional title typography.
- Dialog action groups wrap at narrow widths while retaining action order,
  spacing and callbacks at desktop widths.

- Button themes expose optional `iconLabelPadding` for directional icon/label
  insets and `smallIconGap`, preserving global/default
  spacing for other sizes and reducing compact toolbar gaps independently.

- `OiFieldLabel` supports themed semantic edit markers without owning draft
  state. Input labels expose configurable typography and supporting spacing;
  quantity selectors accept an optional width and radio groups a heading gap.

- Labelled segmented controls honor themed label typography and spacing;
  choosing another segment keeps geometry stable. Distributed pagination uses
  natural-width groups with equal free gaps and retains compact wrapping.
- Theme documentation shows palette, semantic decoration and effect updates
  together; independent explicit decoration overrides retain precedence.

- Solid filter facets use full-size checkmarks, tabular numerals and semantic
  selected/inactive foregrounds; dashed filter triggers retain their density.
  Action-menu geometry and rounded table-row surfaces follow theme tokens.

- Chart legends expose separate inline/value-list marker and typography tokens;
  sectioned bars honor fixed widths and spacing, dashed grids and emphasized
  categories. Radial charts share painted geometry with pointer hit testing.

- Desktop shell titles/breadcrumbs fit the width left by search and account
  actions, preserving the configured search size without header overflow.

- Collapsible card header gaps collapse with their content; closed cards retain
  no phantom spacing. Underlined tab dividers occupy their own layout pixel
  below tab controls instead of painting over the active indicator.

- Sortable table headings retain their themed typography on hover. Color
  emphasis no longer changes text geometry or introduces truncation.

- Cards expose `headerGap` and preserve bounded child constraints when they have
  no header or footer. Segmented controls expose each segment as one named button
  with selected state, including icon-only controls. Bar charts honor axis
  typography/color and plot-padding tokens,
  including the numeric tick painter, instead of forcing small fallback fonts.

- Radio controls and rich radio cards share a themed indicator. Configure size,
  dot, stroke, colors and choice-heading typography once. Selection cards gain
  themed radius, padding, minimum height and state outlines; changing outline
  width never shifts content. Removed phantom empty-label spacing from tiles.

- `OiWizardLayout.stepHeader` pins the current heading above its independently
  scrolling body. Header padding and minimum height are configurable; short
  frames scroll the heading to preserve input access. Step changes reset the
  body scroll position without owning or replacing form state.

- Badge themes can opt into explicit semantic muted/dark/foreground swatches with `useSwatchColors`; default translucent badges retain their existing appearance. Fixed-height badges stay sized to their content.

### Added

- `OiDatePicker.selectableDayPredicate`: days it refuses are disabled like days outside `firstDate`/`lastDate`; `OiDatePicker.show` also takes it, along with `disabledDates` and `disabledDaysOfWeek`
- `OiDateRangePicker.selectableDayPredicate`, and `OiDateRangePickerField.selectableDayPredicate`, `disabledDates` and `disabledDaysOfWeek`: refused days can't be the start or end of a range, but a range may span them
- `OiTappable`: `role` (`OiTappableRole`), `checked`, `mixed`, `toggled`, `selected`, `expanded`, `inMutuallyExclusiveGroup`, `onKeyEvent` and `skipTraversal`, so toggles, tabs and disclosure headers can be built on it
- `OiCalendar.labels` (`OiCalendarLabels`): the mode names and the week number column header can be translated
- `OiCalendarUtils.addDays`, `daysBetween` and `fractionalDaysBetween`: day arithmetic on calendar dates that is not thrown off by daylight-saving changes
- `OiClockDial`: a clock face that picks a time of day by tapping the hour, then the minute (drag for the exact one)
- `OiSelect` opens its menu with the selected option in view instead of at the top

- `OiBadge.showDot` adds a decorative status marker while retaining its visible
  and accessible text label across filled, soft and outline styles.

- `OiPageHeader.actionAlignment` positions the action group vertically beside
  its title, description and metadata while preserving stacked narrow layouts.

- Pagination applies its configured `buttonSize` consistently to arrows,
  numbered pages and the page-size selector. Number labels use compact padding;
  long labels and accessible text scaling can still grow without clipping.

- Navigation rail focus rings repaint immediately on keyboard entry and exit.
- Navigation rails style hover independently from selection through
  `hoverIconColor`, `hoverColor`, and `hoverLabelStyle`. Hover preserves configured
  unselected foregrounds, preventing dark selected icons from disappearing on
  dark rails when their light selection indicator is absent.

- `OiSheet.showHeader` supplies a pinned title and accessible close action.
  Compact page and wizard summaries enable it automatically and inset their
  scrollable content, keeping dismissal available on touch screens.

- `OiAppShell.onSearch` and `searchLabel` provide a labelled compact search
  button, preserving discoverability and keyboard access in narrow headers.
- Popovers label their open content independently of their trigger. Theme and
  account-menu triggers expose one accessible name, including custom avatars.
- App-shell content isolates nested route barriers so routed pages retain
  accessible header actions and navigation on every screen size.
- Closed navigation drawers retain their animation while excluding hidden
  content from pointer handling, keyboard focus and accessibility traversal.

- Narrow pagination stacks its page-size selector and total, keeping long
  localized labels and wrapped middle-page navigation within the available width.

- Checkbox rich labels retain one accessible name and keyboard activation;
  compact radio cards can omit indicator space. Disclosures expose one toggle
  name and a separate helper hint while preserving collapsed editor state.

- Standard buttons expose their accessible name once. Ghost and icon buttons
  use the same keyboard activation as other buttons, including Enter and Space.
- Tooltips can omit a duplicate semantic label when their child already has an
  accessible name; buttons do this automatically for matching tooltip text.

- Text inputs accept a stable `semanticLabel`; visual placeholders become
  hints for labelled inputs instead of changing their accessible names.
- Checkbox themes can style inactive checked indicators with `disabledColor`.

- Trailing `OiKeyValue` summaries reserve only the width their values need,
  while bounding long values on narrow surfaces and preserving custom slots.

- `OiDisclosure` provides a controlled, borderless form expander with keyboard
  interaction, retained child state and reduced-motion support.
- Quantity selectors expose item-specific accessible action labels and increase/
  decrease semantics. Combo boxes can hide visual labels while retaining their
  accessible field identity for compact tables.

- `OiFilterChip` provides reusable dashed filter triggers, selected facets and
  separate value-removal actions with keyboard and touch support.
- Segmented controls support an inset track with individually rounded selection
  pills. Pagination wraps its informational controls in constrained panels.
- Sidebar themes support plain count labels, label/item spacing and separate
  selected icon/outline colors. Pagination consumes all typography/spacing
  overrides and adds distributed layout, themed active pages and dimensions.
- Tabs accept trailing metadata and accessible names, with independent tab
  spacing. Date inputs support accessible hidden labels and leading icons;
  switches support leading labels and honor configured track dimensions.

- `OiBanner.inlineTitle` keeps a title and message on one wrapping line without
  changing existing stacked banners, semantics or dismissal behavior.

- `OiKeyValue` supports trailing-aligned values and custom label content for
  compact totals; groups preserve those slots and row padding. Capacity tracks
  can hide duplicate visual headings while retaining accessible labels and
  values, with an optional explanatory caption below the track.
- User menus accept an avatar override; tables support shrink-wrapped height.
  Resizable panels synchronize updated configured sizes.
- Bulk bars support compact/inverse presentation, optional select-all, dismissal
  callbacks and localized dismissal labels, with existing defaults preserved.
- Controlled card expansion, pinned aside footer slots and radio-card body
  widgets. Search inputs expose configurable placeholders. Table selection uses
  named keyboard-operable checkboxes with checked/mixed semantics and Space/Enter
  activation; row-selection labels are configurable through `OiTableLabels`.

- `OiStepper` supports detailed milestone content, configurable indicator size,
  outlined current steps, and an explicit completed color while retaining the
  existing compact/default presentations.

- Component theme propagation for shells, navigation rails, cards, tables,
  buttons, inputs and sheets. `OiTextTheme.headingScale` and themed default text
  styles preserve variable-font axes.
- `OiIconThemeData` maps icons to SVG, asset or font sources through the shared
  renderer; `OiAppShell` supports separate primary and contextual rails.
- `OiPageLayout` and extended page headers, plus controlled wizard layouts with
  readable connected steps, a pinned footer, full-height aside and compact sheet.
- Rich `OiRadioTile.card` slots, checked indicators and merged selection
  semantics; controlled table expansion; inset sheet headers/footers and typed
  reusable filter-panel editors.
- Horizontal capacity indicators with a hatched remainder and configurable
  avatar foregrounds. Chart presentations add bar patterns, category colors,
  grouping, legend values, and donut center/legend slots.
- `OiPlatform.inputModalityOf`, `platformOf` and `keyboardHeightOf` (with `OiPlatformAspect`): read one part of the platform data and rebuild only when that part changes
- `OiInfiniteScroll.scrollDirection`: the axis of the scrollable that drives loading (default vertical)
- `OiRedoIntent`: Ctrl+Shift+Z, Cmd+Shift+Z and Ctrl+Y redo the `OiUndoStack`
- `OiShortcutScopeState.helpActive`: set when the user presses `?`
- `OiInputModalityDetector.debugInitialModalityOverride` (tests only): pins the modality an app starts in
- `OiComboBox.labels` (`OiComboBoxLabels`): the dropdown's search placeholder, loading text, create action and load-more row can be translated
- `OiComboBox` opens from the keyboard: the trigger takes focus and Enter, Space or Arrow Down opens the dropdown
- `OiSearchOverlay.errorStateTitle` and `errorStateDescription`: a failed search shows an error state instead of "no results"
- `obers_ui_charts`: `OiChartController.setSeriesVisible` shows or hides a series without toggling, and `OiChartLabelPainter.textDirection` sets the reading direction of axis labels
- `obers_ui_charts`: `OiLineChart` labels its y-axis with round numbers and leaves a gap at non-finite points; `OiPieChart` gives negative and non-finite segments no share
- `obers_ui_charts`: `OiLogarithmicScale.toPixel` returns NaN for values that are not positive (the low end with `clamp`), `buildTicks` honours `count` and adds sub-decade ticks; `OiLinearScale.fromData` pads a single value by 10 % of its magnitude instead of ±1
- `OiVectorMap`, `OiTileMap`, `OiCarousel`, `OiRadialSlider` and `OiAuthMode.lock`
- `OiCalendarWeekPicker`
- `OiAutocomplete`
- Localizable texts across the library through per-widget `*Labels` classes, including `OiTable`, `OiPagination`, `OiWizard`, `OiBulkBar` and the week and month pickers
- `OiWizard`: asynchronous next step, customizable navigation buttons, optional title, optional stepper label, and a per-step `nextEnabled` to disable Next
- `OiTable`: `shrinkWrap` to size the table to its rows, and an optional header tooltip on `OiTableColumn`
- `OiTextInput`: select all on focus; `OiTextInput.search` takes a placeholder and a leading widget
- `OiTouchTarget`: callers can place the child inside the enlarged touch target
- `OiToast`: state-driven usage and a dismiss button
- `OiButton`: themeable per-size font sizes and weights
- `OiDialog`: width parameters
- `OiCheckbox`: `labelGap`; quantity selector: suffix
- `OiLabel`: runtime variant constructor
- `OiSegmentedControl`: theme overrides
- `OiCalendar`: drag-and-drop for events
- `OiKanban`: dragging cards between columns
- Semantics for `OiSwitch`, `OiCheckbox`, `OiRadio`, `OiTabs` and `OiSlider`
- `OiTappable` honors `backgroundOverride` on interaction states
- `obers_ui_autoforms`: `OiAfMessageResolver` is used for validation messages
- `obers_ui_autoforms`: `OiAfController.updateAttachment` (how `OiAfForm` applies changed props), `OiAfController.dispose` now also disposes the field controllers, `OiAfScope.enabled`, and `OiAfMessageResolver` messages for `ipAddress`, `multipleOf`, `decimal`, `digitsBetween`, `distinct`, the today-inclusive date rules and a failed `buildData`
- README files for `obers_ui_charts` and `obers_ui_autoforms`

### Changed

- `file_picker` moved to 12.x, so that consumers that depend on win32 ^6 can resolve it
- Golden tests moved from golden_toolkit to alchemist; only machine-independent CI goldens are committed
- `OiButton`: ghost buttons signal hover with the text colour instead of a grey fill
- `OiTappable` shows the focus ring only while the keyboard is used
- `OiSelect` sizes its menu to its field
- Large widgets (`OiTable`, `OiButton`, `OiContextMenu`, `OiButtonGroup`, field display) are split into part files
- `obers_ui_charts` and `obers_ui_autoforms` use very_good_analysis ^10, like the root package, and share its version number
- CI runs the tests of both sub-packages and analyzes the example app; all workflows read the Flutter version from `.tool-versions`
- Build output and lockfiles of the sub-packages are no longer tracked
- `obers_ui_autoforms`: `OiAfController.set` and `patch` (and so `restore` in `patchCurrent` mode) no longer mark fields touched; pass `markTouched: true` to `set` / `patch` for the old behaviour
- `obers_ui_autoforms`: `OiAfValidators.email` requires a top-level domain and rejects leading, trailing and doubled dots; `url` requires a host for http(s), ftp(s) and ws(s); `ipAddress` validates IPv6 properly and rejects IPv4 octets with leading zeros
- `obers_ui_autoforms`: a circular or unregistered derived-field dependency throws a `StateError` instead of failing an assertion
- `OiGanttTask.end` is now documented and treated as exclusive everywhere: the timeline no longer adds an empty day after the last task, and bars are positioned by time of day (a 09:00 to 17:00 task is a third of a day wide instead of a sliver)
- `OiCalendar` follows a new `mode` or `initialDate` from its parent, and its all-day row only lists events on the dates in view
- Android, iOS and Fuchsia start in touch mode, so tappables have their 48 dp touch target from the first frame instead of growing on the first touch
  - Widget tests are affected too: `flutter test` reports Android, so apps' tests now start in touch mode and lay tappables out at 48 dp. Tests or goldens that expect desktop sizes can pin the old starting mode in `test/flutter_test_config.dart` with `OiInputModalityDetector.debugInitialModalityOverride = OiInputModality.pointer;`
- `OiVirtualList` pull-to-refresh works at every density and with bouncing scroll physics (iOS), calls `onRefresh` once per pull, and only reacts to touch input: scrolling past the top with a mouse or trackpad does not refresh
- `OiInfiniteScroll`, `OiListView` and `OiActivityFeed` load the next page when the first one does not fill the viewport, and once per arrival at the end instead of on every scroll tick; a load that fails or brings nothing is not retried until new items arrive or the user scrolls away and back. `OiChatWindow.onScrollToTop` fires once per arrival at the top
- `OiInfiniteScroll` watches the nearest scrollable on its axis, also inside a scroller on the other axis, and ignores scrollables on the other axis; pass `scrollDirection: Axis.horizontal` for a horizontal list
- `context.isCompact`, `isMedium`, `isExpanded`, `isLarge` and `isExtraLarge` are ranges, so exactly one is true on scales with extra breakpoints (`OiBreakpointScale.extended()`: 480 is compact, 1920 is extraLarge)
- `OiGrid` counts the gaps when deriving the column count from `minColumnWidth`, and lays its columns out right-to-left under an RTL `Directionality`
- `OiApp` without an explicit `locale` takes its text direction from the resolved device locale
- `OiLongPressMenu` is positioned with `OiFloating`: it stays on screen and takes its colours, radius and shadow from the theme

### Fixed

- `OiDatePickerField.selectableDayPredicate` disables the days it refuses in the calendar; it was ignored before
- Overlays: dialog crash when the overlay host rebuilt on a `MediaQuery` change; the hidden overlay asserting on covered routes; floating content dismissing when its own anchor was pressed; overlay position gap in the two-column layout
- `OiSegmentedControl` no longer crashes with fewer than two segments
- `OiSlider` animates without a `setState` per frame, and no longer exposes scroll and tap actions in its semantics
- `OiRawInput` enforces `maxLength`, keeps the selection valid on programmatic updates, and reuses the default text selection controls
- Text inputs: focus delay, text selection gestures, multi-line placeholder, the OTP focus indicator, and the layout shift caused by the focus border
- `OiInputFrame` gives slot icons a theme colour
- `OiSelect` pins its overlay when the dropdown is wider than the remaining space
- `OiButton`: icon-only buttons draw the variant's fill; per-state colours from `OiButtonVariantStyle` are honored
- `OiTouchTarget`: taps and drags that start in the padding reach the child, and the child is centred in the enlarged hit area
- `OiTouchTarget` reports the minimum touch target as its max intrinsic width and height on touch, so `IntrinsicHeight` (as in `OiGrid`, `OiTimeline`, `OiOrderTracker` and `OiToast`) no longer overflows around buttons and other tappables
- `OiTable`: focus nodes are disposed, column headers follow their column's `textAlign`
- `OiGrid` re-measures stretched rows when a child grows
- `OiWizard` clamps the current step when the number of steps shrinks
- `OiFocusTrap` keeps Escape and Tab working when `initialFocus` is false
- Ctrl+Z is left to a focused text field
- `OiBanner` colours in the dark theme
- `OiSheet` autofocus
- `OiExportButton` menu had a transparent surface
- `obers_ui_autoforms`: field controllers are notified on form-level batch mutations
- `obers_ui_autoforms`: `OiAfForm` applies changed props (`enabled`, `validateMode`, `onSubmit`, `onSubmitResult`, `errorMapper`, …) to an already attached controller
- `obers_ui_autoforms`: a validation overtaken by a newer one no longer reports the field invalid, and a result for an old value no longer lands on a changed, hidden, disabled or reset field
- `obers_ui_autoforms`: `submit()` and a form-wide `validate()` only pass once every visible and enabled field has a verdict for its current value: fields that changed, were reset, rebased, or hidden and shown again while validators were running are validated again first
- `obers_ui_autoforms`: `rebase` and `restore(rebaseInitial)` re-evaluate `visibleWhen` / `enabledWhen` and derived fields; a derived value given in the map and a derived field the user overrode are kept
- `obers_ui_autoforms`: `integer`, `digitsBetween` and `multipleOf` no longer throw on NaN, infinity or a zero factor; `multipleOf` and `decimal` tolerate binary rounding (`multipleOf(0.1)` accepts 0.3)
- `obers_ui_charts`: `OiTileMap` wraps markers across the antimeridian and pins every visible world copy
- `OiCalendar`: week and day views dropped events shorter than an hour, events past midnight and events spanning the focused day
- `OiCalendar` and `OiGantt`: dates were repeated or a day off after a daylight-saving change (month grid, week numbers, navigation, bar and today-line positions)
- `OiGantt`: scrolling the timeline threw "ScrollController attached to multiple scroll views" and the header did not follow the body; a saved scroll position was never restored
- `OiThemeData.fromBrand` sets `colors.textOnPrimary` from the brand swatch, so a light brand colour gets dark text
- Keyboard insets no longer rebuild every tappable on each frame of the keyboard animation
- `OiStagger` no longer adds animation listeners on every frame
- A hidden `OiVisibility` child no longer receives taps or focus, and keeps its state with `transition: none`
- `OiOptimisticAction` rolls back and completes when `commit` throws an `Error`; a pending action no longer leaks into another app or test
- `OiApp` reuses and disposes one `HeroController`
- `OiGrid` no longer throws when the gaps are wider than the available width
- `OiResponsive` without a value for the smallest breakpoint falls back to the nearest larger one instead of throwing; equal instances have equal hash codes
- The `?` shortcut (`OiShortcutScopeState.helpActive`) works on real keyboards (it is Shift+/ on most layouts) and is left alone in text fields
- `OiDecorationTheme`, `OiFileExplorerThemeData` and `OiContextMenuThemeData` compare every field, and collections by content

### Removed

- A leftover diagnostic test for `OiAppShell` that only printed to stdout

## [0.1.2] - 2026-03-29

### Added

- Helper components: `OiStatusDot`, `OiKbd`, `OiPanelHeader`, `OiPropertyGrid`, `OiPageHeader` and `OiWorkflowTree`
- `OiScrollBehavior` and the library's own text selection controls

## [0.1.1] - 2026-03-29

### Added

- `obers_ui_autoforms` package: controller-first form handling (`OiAfForm`, `OiAfController`) with field wrappers, validation, derived fields and conditional visibility
- Modules: `OiSettingsPage`, `OiProfilePage`, `OiHelpCenter`, `OiOnboardingFlow`, `OiPricingTable`, `OiSubscriptionManager`, `OiSearchOverlay`, `OiMediaPicker`, `OiMaintenancePage`, `OiFeedbackSheet`, `OiConsentBanner`, `OiChangelogView`, `OiChatWindow`, `OiDevMenu` and `OiDrawerNavigation`
- Components: `OiMenuBar`, `OiStatusBar`, `OiFormSection`, `OiFilterableNavList`, `OiThreeColumnLayout`, `OiWorkflowStepper`, `OiPipelineProgress`, `OiColorPalettePicker` and `OiImagePreviewCard`

## [0.1.0] - 2026-03-28

### Added

- Initial package scaffold with directory structure
- Foundation: theme tokens, responsive breakpoints, accessibility helpers
- Primitives, components, composites and modules of the core library
- `obers_ui_charts` package with the chart foundation and chart composites
- Test infrastructure (widget tests, golden tests)
- Example catalog app
- GitHub Actions CI (analyze, test, golden tests, docs)
- Documentation setup (dartdoc, README, CONTRIBUTING)

### Changed

- The minimum supported Flutter is 3.47.0 (was 3.41.0). The scroll cache
  extent, reorderable-list and alignment APIs now used by the library do not
  exist in Flutter 3.41, and the `unnecessary_unawaited` lint of 3.47 replaced
  the `unawaited` calls around futures the framework marks as not needing an
  await. CI and `.tool-versions` now use Flutter 3.47.8; the Dart floor stays
  3.11.0.

### Fixed

- Toggle buttons size to their natural content width.
- Combobox clear buttons expose independent named keyboard actions, preserving
  the field’s accessible open action. Radio options expose checked, mutually
  exclusive semantics with Space/Enter activation; horizontal and empty groups
  remain valid. Checkbox labels wrap within narrow filter panels.
- `OiDateInput` uses locale-aware `OiFormatters.dateTime`; bundled intl date
  symbols initialize automatically without an application startup hook.

- Date and date-time inputs accept an explicit locale alongside their intl date
  pattern, keeping textual month names consistent with surrounding formatted
  values.
- `OiDateInput` uses the existing intl date-pattern formatter, correctly rendering
  textual months, weekdays and quoted literals instead of replacing `MM` inside
  longer tokens such as `MMM`.
- Dialog result futures complete after their route/overlay subtree is removed,
  keeping caller-owned form controllers alive through close animations and focus
  teardown.
- Hidden floating portals no longer leave invisible interactive surfaces behind.
- Badges use semantic muted/foreground colors and respect intrinsic content width.
- Raw inputs retain stable controllers and expose enabled/focus semantics.
- Disabling a raw input releases focus and prevents new focus requests without
  changing its controller, selection or caller-owned focus policy. Reenabled
  inputs establish a fresh editing connection instead of retaining a stale
  read-only browser editor after an asynchronous action.
- Donut charts apply inner-radius geometry correctly, and bar charts honor
  explicitly configured axis bounds.
- `OiTappable.semanticLabel` now replaces what the child announces instead of being read before it, as documented. A tappable that wraps other controls or content the label does not cover should get its label from a `Semantics` wrapper instead

### Fixed

- `OiTappable` no longer rebuilds its child from scratch (losing its `State`) when it is pressed, focused with the keyboard, dragged, disabled or hovered with a halo theme
- `OiTappable` is announced as a button with its enabled state even without a `semanticLabel`, and offers no tap or long-press action to assistive technology while disabled
