import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/components/_internal/oi_input_frame.dart';
import 'package:obers_ui/src/components/inputs/oi_select_scope.dart';
import 'package:obers_ui/src/foundation/oi_icons.dart';
import 'package:obers_ui/src/foundation/theme/oi_color_scheme.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme.dart';
import 'package:obers_ui/src/primitives/display/oi_icon.dart';
import 'package:obers_ui/src/primitives/input/oi_raw_input.dart';
import 'package:obers_ui/src/primitives/overlay/oi_floating.dart';
import 'package:obers_ui/src/primitives/scroll/oi_virtual_list.dart';

/// A single selectable option for [OiSelect].
///
/// {@category Components}
@immutable
class OiSelectOption<T> {
  /// Creates an [OiSelectOption].
  const OiSelectOption({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The underlying value represented by this option.
  final T value;

  /// The human-readable label shown in the list.
  final String label;

  /// Whether the option can be selected.
  final bool enabled;
}

/// A dropdown select input component.
///
/// Displays the currently selected option (or [placeholder]) inside an
/// [OiInputFrame] and opens an [OiFloating] dropdown on tap. When
/// [searchable] is true a text-filter field is shown at the top of the
/// dropdown. On compact breakpoints [bottomSheetOnCompact] renders the
/// dropdown as a bottom sheet instead.
///
/// {@category Components}
class OiSelect<T> extends StatefulWidget {
  /// Creates an [OiSelect].
  const OiSelect({
    required this.options,
    this.value,
    this.onChanged,
    this.label,
    this.hint,
    this.error,
    this.placeholder,
    this.enabled = true,
    this.searchable = false,
    this.bottomSheetOnCompact = false,
    this.inline = false,
    this.searchPlaceholder = 'Search…',
    this.noOptionsLabel = 'No options',
    super.key,
  });

  /// Creates an inline [OiSelect] without an input frame.
  ///
  /// Renders only the selected label and a chevron. The dropdown shows a
  /// checkmark next to the active option.
  const OiSelect.inline({
    required this.options,
    this.value,
    this.onChanged,
    this.placeholder,
    this.enabled = true,
    this.searchable = false,
    this.bottomSheetOnCompact = false,
    this.searchPlaceholder = 'Search…',
    this.noOptionsLabel = 'No options',
    super.key,
  }) : inline = true,
       label = null,
       hint = null,
       error = null;

  /// The currently selected value.
  final T? value;

  /// The list of options to display.
  final List<OiSelectOption<T>> options;

  /// Called when the user selects an option.
  final ValueChanged<T?>? onChanged;

  /// Optional label rendered above the frame.
  final String? label;

  /// Optional hint rendered below the frame.
  final String? hint;

  /// Validation error message.
  final String? error;

  /// Text shown when no value is selected.
  final String? placeholder;

  /// Whether the field accepts interaction.
  final bool enabled;

  /// When true a search field is shown at the top of the dropdown.
  final bool searchable;

  /// When true the dropdown appears as a bottom sheet on compact breakpoints.
  final bool bottomSheetOnCompact;

  /// When true renders an inline trigger (label + chevron) without an input
  /// frame. The dropdown shows a checkmark next to the selected option.
  final bool inline;

  /// Placeholder of the search input.
  final String searchPlaceholder;

  /// Shown when the search matches no option.
  final String noOptionsLabel;

  @override
  State<OiSelect<T>> createState() => _OiSelectState<T>();
}

class _OiSelectState<T> extends State<OiSelect<T>> {
  static const _itemHeight = 44.0;
  static const _maxListHeight = 300.0;

  bool _open = false;

  /// Scrolls the menu of the current opening; made fresh on each open so
  /// the menu starts with the selected option in view.
  ScrollController? _listCtrl;
  bool _hovered = false;
  String _query = '';
  late TextEditingController _searchCtrl;
  late FocusNode _searchFocus;
  OiSelectScopeNotifier? _scope;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController();
    _searchFocus = FocusNode();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newScope = OiSelectScope.of(context);
    if (newScope != _scope) {
      _scope?.removeListener(_onScopeChanged);
      _scope = newScope;
      _scope?.addListener(_onScopeChanged);
    }
  }

  void _onScopeChanged() {
    if (_open && !(_scope?.open(widget.key ?? this) ?? true)) {
      setState(() => _open = false);
    }
  }

  @override
  void dispose() {
    _scope?.removeListener(_onScopeChanged);
    _searchCtrl.dispose();
    _searchFocus.dispose();
    _listCtrl?.dispose();
    super.dispose();
  }

  List<OiSelectOption<T>> get _filtered {
    if (_query.isEmpty) return widget.options;
    final lower = _query.toLowerCase();
    return widget.options
        .where((o) => o.label.toLowerCase().contains(lower))
        .toList();
  }

  /// The field the menu opens from, to give the menu its width.
  final GlobalKey _anchorKey = GlobalKey();

  /// The menu's width: as wide as the field it opened from, or null (the
  /// default width) for an [OiSelect.inline].
  double? _menuWidth;

  /// A menu is never narrower than this, even under a narrow field.
  static const _minMenuWidth = 160.0;

  /// The width the menu has when nothing says otherwise.
  static const _defaultMenuWidth = 240.0;

  void _open_() {
    if (!widget.enabled) return;
    final field = _anchorKey.currentContext?.findRenderObject();
    _menuWidth = !widget.inline && field is RenderBox && field.hasSize
        ? math.max(field.size.width, _minMenuWidth)
        : null;
    _query = '';
    _searchCtrl.clear();
    // The closed menu is out of the tree, so the old controller is free.
    final previous = _listCtrl;
    if (previous != null && !previous.hasClients) previous.dispose();
    _listCtrl = ScrollController(initialScrollOffset: _initialOffset());
    _scope?.requestOpen(widget.key ?? this);
    setState(() => _open = true);
    if (widget.searchable) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _searchFocus.requestFocus();
      });
    }
  }

  void _close() {
    _scope?.requestClose(widget.key ?? this);
    setState(() => _open = false);
  }

  void _select(OiSelectOption<T> option) {
    if (!option.enabled) return;
    widget.onChanged?.call(option.value);
    _close();
  }

  /// The height the menu's list gets for [count] options.
  static double _listHeight(int count) =>
      (_itemHeight * count).clamp(0.0, _maxListHeight);

  /// Where the list starts so the selected option is in view, in the
  /// middle when the list scrolls that far; 0 without a value or when all
  /// options fit.
  double _initialOffset() {
    final options = widget.options;
    final index = widget.value == null
        ? -1
        : options.indexWhere((o) => o.value == widget.value);
    if (index < 0) return 0;
    final height = _listHeight(options.length);
    final maxOffset = _itemHeight * options.length - height;
    if (maxOffset <= 0) return 0;
    final centred = _itemHeight * index - (height - _itemHeight) / 2;
    return centred.clamp(0.0, maxOffset);
  }

  String? get _selectedLabel {
    if (widget.value == null) return null;
    for (final o in widget.options) {
      if (o.value == widget.value) return o.label;
    }
    return null;
  }

  Widget _buildDropdown(BuildContext context) {
    final colors = context.colors;
    final filtered = _filtered;
    const itemHeight = _itemHeight;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: colors.overlay,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      // As wide as the field (240 for an inline select); the OiFloating layout
      // delegate's getConstraintsForChild caps it to (screenWidth −
      // screenPadding) on narrow screens, so it is never wider than the
      // viewport.
      child: SizedBox(
        width: _menuWidth ?? _defaultMenuWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.searchable)
              Padding(
                padding: const EdgeInsets.all(8),
                child: OiRawInput(
                  controller: _searchCtrl,
                  focusNode: _searchFocus,
                  placeholder: widget.searchPlaceholder,
                  onChanged: (v) {
                    // A new query lists from its first match.
                    if (_listCtrl?.hasClients ?? false) _listCtrl?.jumpTo(0);
                    setState(() => _query = v);
                  },
                ),
              ),
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  widget.noOptionsLabel,
                  style: TextStyle(color: colors.textMuted, fontSize: 14),
                ),
              )
            else
              SizedBox(
                height: _listHeight(filtered.length),
                child: OiVirtualList(
                  controller: _listCtrl,
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final option = filtered[i];
                    final selected = option.value == widget.value;
                    return _SelectDropdownItem<T>(
                      option: option,
                      selected: selected,
                      height: itemHeight,
                      colors: colors,
                      showCheckmark: widget.inline,
                      onTap: option.enabled ? () => _select(option) : null,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = _selectedLabel;
    final displayText = label ?? widget.placeholder ?? '';
    final hasValue = label != null;

    final Widget anchor;
    if (widget.inline) {
      anchor = MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.enabled ? _open_ : null,
          behavior: HitTestBehavior.opaque,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                displayText,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                  color: _hovered
                      ? colors.primary.base
                      : hasValue
                      ? colors.text
                      : colors.textMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(width: 4),
              OiIcon.raw(OiIcons.arrowDown, size: 14, color: colors.textMuted),
            ],
          ),
        ),
      );
    } else {
      final chevron = OiIcon.raw(
        OiIcons.arrowDown,
        size: 16,
        color: colors.textMuted,
      );
      anchor = GestureDetector(
        key: _anchorKey,
        onTap: widget.enabled ? _open_ : null,
        behavior: HitTestBehavior.opaque,
        child: OiInputFrame(
          label: widget.label,
          hint: widget.hint,
          error: widget.error,
          focused: _open,
          enabled: widget.enabled,
          trailing: chevron,
          child: Text(
            displayText,
            style: TextStyle(
              fontSize: 14,
              color: hasValue ? colors.text : colors.textMuted,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    return OiFloating(
      visible: _open,
      bottomSheetOnCompact: widget.bottomSheetOnCompact,
      onDismiss: _close,
      anchor: anchor,
      child: _buildDropdown(context),
    );
  }
}

/// A single item in the select dropdown with hover support.
class _SelectDropdownItem<T> extends StatefulWidget {
  const _SelectDropdownItem({
    required this.option,
    required this.selected,
    required this.height,
    required this.colors,
    this.showCheckmark = false,
    this.onTap,
  });

  final OiSelectOption<T> option;
  final bool selected;
  final double height;
  final OiColorScheme colors;
  final bool showCheckmark;
  final VoidCallback? onTap;

  @override
  State<_SelectDropdownItem<T>> createState() => _SelectDropdownItemState<T>();
}

class _SelectDropdownItemState<T> extends State<_SelectDropdownItem<T>> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;

    Color? bgColor;
    if (widget.selected) {
      bgColor = colors.primary.base.withValues(alpha: 0.1);
    } else if (_hovered && widget.option.enabled) {
      bgColor = colors.primary.base.withValues(alpha: 0.05);
    }

    return MouseRegion(
      cursor: widget.option.enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: widget.height,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          color: bgColor,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.option.label,
                  style: TextStyle(
                    fontSize: 14,
                    color: !widget.option.enabled
                        ? colors.textMuted
                        : widget.selected && !widget.showCheckmark
                        ? colors.primary.base
                        : colors.text,
                  ),
                ),
              ),
              if (widget.showCheckmark && widget.selected)
                OiIcon.raw(OiIcons.check, size: 16, color: colors.text),
            ],
          ),
        ),
      ),
    );
  }
}
