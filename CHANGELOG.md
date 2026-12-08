# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - Unreleased

### Added

- Initial package scaffold with directory structure
- Test infrastructure (widget tests, golden tests)
- Example catalog app
- GitHub Actions CI (analyze, test, golden tests, docs)
- Documentation setup (dartdoc, README, CONTRIBUTING)
- `OiContextMenu.anchored` dropdowns with `OiMenuTrigger`, `OiMenuAlignment`
  and `matchTriggerWidth`; long menus are capped beside their trigger and
  scroll; arrow keys scroll the focused row into view; type-ahead jumps to a
  row by its first letters.
- `OiTappable`: `background`, `hoverBackground`, `activeBackground`,
  `pressedScale` and `stateOverlay`; the focus ring sits outside the child.
- `OiFocusRingStyle.offset`.
- `OiScrollbar(overlay: true)`: hidden until hover or scroll on pointer
  devices.
- `OiSkeletonBox.borderRadius`.
- `OiSwitch` sizes, thumb inset and thumb shadow from `OiSwitchThemeData`;
  `OiTextInput.style` and `contentPadding`; the input frame honours the text
  input theme's radius, border colours, padding and minimum height.
- `OiTappable`: `overlayColor` (a wash per widget, e.g. a light one on a dark
  fill), `hoverShadows`, `hoverOffset` and `hoverScale` for cards that lift
  under the pointer.
- `OiEffectsThemeData.stateLayerBehindContent` paints the hover and pressed
  wash under the child, like a CSS background, instead of over it; and
  `transformTransition` paces scale and offset separately from colours.
- `OiTextInputThemeData`: `hoverBorderColor`, `borderWidth`,
  `hoverBorderWidth` and `focusBorderWidth`; the input frame's border follows
  error, focus, hover and rest in that order.
- `OiFieldFrame`: the text input's frame for custom fields — a search bar, a
  pill field — with the same hover and focus borders from the theme.
- `OiFieldFrame.outline`: a fixed ring in place of the rest and hover rings
  (e.g. a key that tested good or bad); `BorderSide.none` keeps the field
  plain under the pointer. Focus still wins.
- `OiAppear`: fades and rises its child into place once, on mount; still
  under reduced motion.
- `OiSkeletonThemeData` (`components.skeleton`): placeholder colour, shimmer
  highlight, period, curve and corner radius (held to half the height, as in
  CSS).
- `OiProgressThemeData`: `spinnerSweep`, `spinnerPeriod`, `spinnerTrack` and
  `spinnerCap` shape the indeterminate circle, e.g. a CSS border spinner.
- `OiToastThemeData`: `textStyle`, `borderColor`, `accentStrip`, `minWidth`,
  `maxWidth`, `iconBuilder` (a badge per level), default `position` and
  `duration`, `margin`, and an entrance (`enterOffset`, `enterDuration`,
  `enterCurve`). `OiToast.show` takes its position and duration from the
  theme when the call names none.
- `OiPulse.curve`, e.g. `Curves.easeInOut` for a breathing dot or
  `Threshold(0.5)` for a blinking caret. Its `duration` is documented as one
  sweep (a full cycle takes twice as long), which is what it always did.
- `OiToastArea`: toasts shown from a screen land over this widget's box
  (with its own `margin`) instead of the window, e.g. above a panel's
  bottom bar.

### Fixed

- `OiProgress.linear` (and the bulk bar) fills exactly its share of the track:
  bar and fill are pills inside the box instead of round-capped lines that
  stuck out half their thickness at each end, so 64% no longer reads as 64%
  plus a cap.
- `OiSkeletonGroup(active: false)` now stops its skeletons' shimmer.
- `OiToast` hugs its message (up to its maximum width) instead of always
  taking the full 400 px, and stacked toasts no longer add a gap below the
  last one.
- An indeterminate `OiProgress` holds still under reduced motion instead of
  repeating with a zero period; its still frame leaves the gap facing right.
- `OiProgressThemeData` was declared but never read; `OiProgress` now reads
  its spinner fields (`height` and `borderRadius` are still unused).
- `OiTooltip` hides when its anchor is pressed, and is announced as a tooltip
  instead of doubling the anchor's label.
- `OiSwitch` reports its state as `toggled` to assistive technology.
- Context menus consume the keys they handle (arrow keys no longer move app
  focus behind an open menu); Up with nothing focused starts at the last row.
- `OiButton` uses the theme's hover/pressed colours with a single dim.
