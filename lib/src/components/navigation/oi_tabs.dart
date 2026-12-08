import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/components/display/oi_badge.dart';
import 'package:obers_ui/src/foundation/oi_responsive.dart';
import 'package:obers_ui/src/foundation/persistence/oi_settings_driver.dart';
import 'package:obers_ui/src/foundation/persistence/oi_settings_mixin.dart';
import 'package:obers_ui/src/foundation/persistence/oi_settings_provider.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme.dart';
import 'package:obers_ui/src/models/settings/oi_tabs_settings.dart';
import 'package:obers_ui/src/primitives/display/oi_icon.dart';
import 'package:obers_ui/src/primitives/layout/oi_row.dart';

/// A single tab entry in an [OiTabs] bar.
///
/// {@category Components}
@immutable
class OiTabItem {
  /// Creates an [OiTabItem].
  const OiTabItem({
    required this.label,
    this.icon,
    this.badge,
    this.trailing,
    this.semanticLabel,
  });

  /// The text label shown for this tab.
  final String label;

  /// An optional icon shown alongside the label.
  final IconData? icon;

  /// An optional count shown over the icon, or after a text-only tab's label.
  final int? badge;

  /// Optional metadata after the label, such as a formatted record count.
  final Widget? trailing;

  /// Accessible name including metadata when its visual content is customized.
  final String? semanticLabel;
}

/// How the active-tab indicator is drawn.
///
/// {@category Components}
enum OiTabIndicatorStyle {
  /// A line drawn along the bottom of the selected tab.
  underline,

  /// The selected tab is given a filled background.
  filled,

  /// A rounded rectangle that slides to the selected tab.
  pill,
}

/// A horizontal tab bar with animated selection indicators.
///
/// Displays a row of [OiTabItem]s. The currently active tab is identified by
/// [selectedIndex]; tapping any tab fires [onSelected] with that index.
///
/// Three visual variants are available via [indicatorStyle]:
/// - [OiTabIndicatorStyle.underline]: an animated bottom border line.
/// - [OiTabIndicatorStyle.filled]: the tab background transitions to primary.
/// - [OiTabIndicatorStyle.pill]: a rounded-rect highlight slides between tabs.
///
/// When [scrollable] is `true` the tabs overflow horizontally instead of
/// stretching to fill the bar. An optional [content] widget is placed below
/// the tab row to host page-level content.
///
/// Keyboard users can press the left/right arrow keys to cycle selection while
/// any tab has focus.
///
/// {@category Components}
class OiTabs extends StatefulWidget {
  /// Creates an [OiTabs] widget.
  const OiTabs({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    this.indicatorStyle = OiTabIndicatorStyle.underline,
    this.scrollable = false,
    this.content,
    this.settingsDriver,
    this.settingsKey,
    this.settingsNamespace = 'oi_tabs',
    this.settingsSaveDebounce = const Duration(milliseconds: 500),
    super.key,
  });

  /// The list of tab items to display.
  final List<OiTabItem> tabs;

  /// The index of the currently active tab.
  final int selectedIndex;

  /// Called with the new index when the user selects a tab.
  final ValueChanged<int> onSelected;

  /// The visual style used to highlight the selected tab.
  final OiTabIndicatorStyle indicatorStyle;

  /// Whether the tab row scrolls horizontally when it overflows.
  final bool scrollable;

  /// Optional content widget rendered below the tab bar.
  final Widget? content;

  // ── Settings persistence ──────────────────────────────────────────────────

  /// Driver used to persist settings. When `null` settings are not persisted.
  final OiSettingsDriver? settingsDriver;

  /// Sub-key scoping this tabs' settings within [settingsNamespace].
  final String? settingsKey;

  /// Top-level namespace for settings storage.
  final String settingsNamespace;

  /// Debounce duration for auto-saving settings after changes.
  final Duration settingsSaveDebounce;

  @override
  State<OiTabs> createState() => _OiTabsState();
}

class _OiTabsState extends State<OiTabs>
    with OiSettingsMixin<OiTabs, OiTabsSettings> {
  // Track each tab's key so we can measure positions for the pill indicator.
  late List<GlobalKey> _tabKeys;
  late List<FocusNode> _tabFocusNodes;

  /// Resolved driver: explicit widget prop → OiSettingsProvider → null.
  OiSettingsDriver? _resolvedDriver;

  // ── OiSettingsMixin contract ───────────────────────────────────────────────

  @override
  String get settingsNamespace => widget.settingsNamespace;

  @override
  String? get settingsKey => widget.settingsKey;

  @override
  OiSettingsDriver? get settingsDriver => _resolvedDriver;

  @override
  OiTabsSettings get defaultSettings =>
      OiTabsSettings(selectedIndex: widget.selectedIndex);

  @override
  OiTabsSettings deserializeSettings(Map<String, dynamic> json) =>
      OiTabsSettings.fromJson(json);

  @override
  OiTabsSettings mergeSettings(OiTabsSettings saved, OiTabsSettings defaults) =>
      saved.mergeWith(defaults);

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    _resolvedDriver = widget.settingsDriver;
    super.initState();
    _tabKeys = List.generate(widget.tabs.length, (_) => GlobalKey());
    _tabFocusNodes = List.generate(
      widget.tabs.length,
      (_) => FocusNode(skipTraversal: true),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newDriver = widget.settingsDriver ?? OiSettingsProvider.of(context);
    if (newDriver != _resolvedDriver) {
      _resolvedDriver = newDriver;
      if (settingsLoaded) {
        unawaited(reloadSettings());
      }
    }
  }

  @override
  void didUpdateWidget(OiTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabs.length != widget.tabs.length) {
      for (final node in _tabFocusNodes) {
        node.dispose();
      }
      _tabKeys = List.generate(widget.tabs.length, (_) => GlobalKey());
      _tabFocusNodes = List.generate(
        widget.tabs.length,
        (_) => FocusNode(skipTraversal: true),
      );
    }
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      updateSettings(
        OiTabsSettings(selectedIndex: widget.selectedIndex),
        debounce: widget.settingsSaveDebounce,
      );
    }
  }

  @override
  void dispose() {
    for (final node in _tabFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _handleKey(int index, KeyEvent event) {
    if (event is! KeyDownEvent) return;
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      final next = (index + 1) % widget.tabs.length;
      _tabFocusNodes[next].requestFocus();
      widget.onSelected(next);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      final prev = (index - 1 + widget.tabs.length) % widget.tabs.length;
      _tabFocusNodes[prev].requestFocus();
      widget.onSelected(prev);
    }
  }

  /// Tracks which tab indices are currently hovered (underline / filled).
  final Set<int> _hoveredTabIndices = {};

  Widget _buildTab(BuildContext context, int index) {
    final colors = context.colors;
    final tab = widget.tabs[index];
    final isSelected = index == widget.selectedIndex;
    final isHovered = _hoveredTabIndices.contains(index);

    final tt = context.components.tabs;
    final activeColor = tt?.activeLabelColor ?? colors.primary.base;
    final inactiveColor = tt?.inactiveLabelColor ?? colors.textMuted;
    final indicatorColor = tt?.indicatorColor ?? activeColor;

    // For underline style: hover → bold + primary color, no grey bg.
    // For filled style: hover → grey bg with rounded corners (same as active).
    final textColor = switch (widget.indicatorStyle) {
      OiTabIndicatorStyle.filled when isSelected => colors.textOnPrimary,
      _ when isSelected => activeColor,
      _ when isHovered => activeColor,
      _ => inactiveColor,
    };

    final bgColor = switch (widget.indicatorStyle) {
      OiTabIndicatorStyle.filled when isSelected => indicatorColor,
      OiTabIndicatorStyle.filled when isHovered => colors.textMuted.withValues(
        alpha: 0.1,
      ),
      _ => const Color(0x00000000),
    };

    final baseLabelStyle = tt?.labelStyle ?? const TextStyle(fontSize: 14);
    Widget label = Text(
      tab.label,
      style: baseLabelStyle.copyWith(
        fontWeight:
            baseLabelStyle.fontWeight ??
            ((isSelected || isHovered) ? FontWeight.w600 : FontWeight.w400),
        color: textColor,
      ),
    );

    if (tab.icon != null) {
      Widget iconWidget = OiIcon.raw(tab.icon, size: 18, color: textColor);
      if (tab.badge != null && tab.badge! > 0) {
        iconWidget = Stack(
          clipBehavior: Clip.none,
          children: [
            iconWidget,
            Positioned(
              top: -4,
              right: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                decoration: BoxDecoration(
                  color: colors.error.base,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  '${tab.badge}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: colors.error.foreground,
                    height: 1,
                  ),
                ),
              ),
            ),
          ],
        );
      }
      label = Row(
        mainAxisSize: MainAxisSize.min,
        children: [iconWidget, const SizedBox(width: 6), label],
      );
    }

    if (tab.icon == null && tab.badge != null && tab.badge! > 0) {
      label = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          label,
          const SizedBox(width: 8),
          OiBadge.counter(
            label: '${tab.badge}',
            color: OiBadgeColor.neutral,
            style: OiBadgeStyle.soft,
          ),
        ],
      );
    }

    if (tab.trailing != null) {
      label = Row(
        mainAxisSize: MainAxisSize.min,
        children: [label, const SizedBox(width: 8), tab.trailing!],
      );
    }

    final animDuration =
        context.animations.reducedMotion ||
            MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);

    Widget tabContent = AnimatedContainer(
      key: _tabKeys[index],
      duration: animDuration,
      padding:
          tt?.tabPadding ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: widget.indicatorStyle == OiTabIndicatorStyle.filled
            ? BorderRadius.circular(6)
            : null,
      ),
      child: Center(child: label),
    );

    if (widget.indicatorStyle == OiTabIndicatorStyle.underline) {
      tabContent = IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            tabContent,
            AnimatedContainer(
              duration: animDuration,
              height: tt?.indicatorThickness ?? 2,
              decoration: BoxDecoration(
                color: isSelected ? indicatorColor : const Color(0x00000000),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
        ),
      );
    }

    void select() {
      _tabFocusNodes[index].requestFocus();
      widget.onSelected(index);
    }

    // For screen readers: a tab, and whether it is the selected one.
    return Semantics(
      role: SemanticsRole.tab,
      label: tab.semanticLabel,
      selected: isSelected,
      excludeSemantics: tab.semanticLabel != null,
      // Excluding the children also drops the gesture's own tap action.
      onTap: tab.semanticLabel != null ? select : null,
      child: Focus(
        focusNode: _tabFocusNodes[index],
        onKeyEvent: (node, event) {
          _handleKey(index, event);
          return KeyEventResult.ignored;
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hoveredTabIndices.add(index)),
          onExit: (_) => setState(() => _hoveredTabIndices.remove(index)),
          child: GestureDetector(
            onTap: select,
            behavior: HitTestBehavior.opaque,
            child: tabContent,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    // ignore: omit_local_variable_types — reassigned below, type needed
    Widget tabRow = widget.indicatorStyle == OiTabIndicatorStyle.pill
        ? _PillTabRow(
            tabs: widget.tabs,
            selectedIndex: widget.selectedIndex,
            onSelected: widget.onSelected,
          )
        : Row(
            mainAxisSize: widget.scrollable
                ? MainAxisSize.min
                : MainAxisSize.max,
            children: [
              for (var i = 0; i < widget.tabs.length; i++) ...[
                if (i > 0 && widget.scrollable)
                  SizedBox(width: context.components.tabs?.tabSpacing ?? 0),
                if (widget.scrollable)
                  _buildTab(context, i)
                else
                  Expanded(child: _buildTab(context, i)),
              ],
            ],
          );

    if (widget.scrollable) {
      tabRow = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: tabRow,
      );
    }

    // The divider belongs below the tab controls, rather than painting over
    // their active indicator. Container includes its border in layout.
    // ignore: use_decorated_box
    final bar = Container(
      decoration: BoxDecoration(
        border: widget.indicatorStyle == OiTabIndicatorStyle.underline
            ? Border(bottom: BorderSide(color: colors.borderSubtle))
            : null,
      ),
      child: tabRow,
    );

    if (widget.content != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [bar, widget.content!],
      );
    }
    return bar;
  }
}

// ── Pill indicator implementation ──────────────────────────────────────────

/// Internal row widget that renders the sliding pill indicator.
class _PillTabRow extends StatefulWidget {
  const _PillTabRow({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<OiTabItem> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<_PillTabRow> createState() => _PillTabRowState();
}

class _PillTabRowState extends State<_PillTabRow> {
  final List<GlobalKey> _keys = [];
  final List<FocusNode> _focusNodes = [];
  final Set<int> _hoveredIndices = {};

  @override
  void initState() {
    super.initState();
    _keys.addAll(List.generate(widget.tabs.length, (_) => GlobalKey()));
    _focusNodes.addAll(
      List.generate(widget.tabs.length, (_) => FocusNode(skipTraversal: true)),
    );
  }

  @override
  void didUpdateWidget(_PillTabRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabs.length != widget.tabs.length) {
      for (final node in _focusNodes) {
        node.dispose();
      }
      _keys
        ..clear()
        ..addAll(List.generate(widget.tabs.length, (_) => GlobalKey()));
      _focusNodes
        ..clear()
        ..addAll(
          List.generate(
            widget.tabs.length,
            (_) => FocusNode(skipTraversal: true),
          ),
        );
      _hoveredIndices.clear();
    }
  }

  @override
  void dispose() {
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reducedMotion =
        context.animations.reducedMotion ||
        MediaQuery.disableAnimationsOf(context);
    final animDuration = reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 200);

    final children = <Widget>[];
    for (var i = 0; i < widget.tabs.length; i++) {
      final isSelected = i == widget.selectedIndex;
      final isHovered = _hoveredIndices.contains(i);
      final tab = widget.tabs[i];
      final textColor = (isSelected || isHovered)
          ? colors.primary.base
          : colors.textMuted;

      Widget label = Text(
        tab.label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: (isSelected || isHovered)
              ? FontWeight.w600
              : FontWeight.w400,
          color: textColor,
        ),
      );

      if (tab.icon != null) {
        label = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OiIcon.raw(tab.icon, size: 18, color: textColor),
            const SizedBox(width: 6),
            label,
          ],
        );
      }

      if (tab.trailing != null) {
        label = Row(
          mainAxisSize: MainAxisSize.min,
          children: [label, const SizedBox(width: 8), tab.trailing!],
        );
      }

      Color bgColor;
      if (isSelected) {
        bgColor = colors.primary.base.withValues(alpha: 0.12);
      } else {
        bgColor = const Color(0x00000000);
      }

      final index = i;
      children.add(
        Semantics(
          label: tab.semanticLabel,
          button: true,
          selected: isSelected,
          excludeSemantics: tab.semanticLabel != null,
          child: Focus(
            focusNode: _focusNodes[index],
            onKeyEvent: (node, event) {
              if (event is! KeyDownEvent) return KeyEventResult.ignored;
              if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
                final next = (index + 1) % widget.tabs.length;
                _focusNodes[next].requestFocus();
                widget.onSelected(next);
                return KeyEventResult.handled;
              }
              if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                final prev =
                    (index - 1 + widget.tabs.length) % widget.tabs.length;
                _focusNodes[prev].requestFocus();
                widget.onSelected(prev);
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => _hoveredIndices.add(index)),
              onExit: (_) => setState(() => _hoveredIndices.remove(index)),
              child: GestureDetector(
                key: _keys[index],
                onTap: () {
                  _focusNodes[index].requestFocus();
                  widget.onSelected(index);
                },
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: animDuration,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: label,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return OiRow(
      breakpoint: context.breakpoint,
      gap: const OiResponsive<double>(4),
      children: children,
    );
  }
}
