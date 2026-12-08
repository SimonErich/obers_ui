part of '../oi_context_menu.dart';

/// Keyboard focus and sub-menu state for [_MenuPanelState].
///
/// All [setState] calls for the menu panel live here.
mixin _MenuPanelKeyboardMixin on State<_MenuPanel> {
  int _focusedIndex = -1;
  int _keyboardSubMenuIndex = -1;

  /// Whether the arrow keys, not the pointer, moved [_focusedIndex] last: only
  /// then does the focused row scroll itself into view.
  bool _focusFromKeyboard = false;

  /// What has been typed to jump to a row, and when it was last added to.
  String _typed = '';
  Duration _typedAt = Duration.zero;
  final Stopwatch _typeClock = Stopwatch()..start();

  /// Type-ahead: typing a label's first letters focuses that row; repeating
  /// one letter walks through the rows that start with it.
  bool _focusByTyping(KeyEvent event) {
    final char = event.character;
    if (event is! KeyDownEvent || char == null || char.trim().isEmpty) {
      return false;
    }
    final now = _typeClock.elapsed;
    final fresh = now - _typedAt > const Duration(milliseconds: 800);
    final repeat = !fresh && _typed.length == 1 && _typed == char;
    _typed = fresh || repeat ? char : _typed + char;
    _typedAt = now;
    final needle = _typed.toLowerCase();
    final interactable = _interactableIndices();
    final current = interactable.indexOf(_focusedIndex);
    // A new single letter looks past the focused row; a longer prefix may
    // still match it.
    final start = _typed.length == 1 ? current + 1 : math.max(current, 0);
    for (var k = 0; k < interactable.length; k++) {
      final i = interactable[(start + k) % interactable.length];
      if (widget.items[i].label.toLowerCase().startsWith(needle)) {
        setState(() {
          _focusFromKeyboard = true;
          _focusedIndex = i;
          _keyboardSubMenuIndex = -1;
        });
        break;
      }
    }
    return true;
  }

  List<int> _interactableIndices() => [
    for (var i = 0; i < widget.items.length; i++)
      if (widget.items[i] is! OiMenuDivider && widget.items[i].enabled) i,
  ];

  bool _itemHasChildren(int index) {
    if (index < 0 || index >= widget.items.length) return false;
    final item = widget.items[index];
    return item.children != null && item.children!.isNotEmpty;
  }

  void _applyFocusNext() {
    final interactable = _interactableIndices();
    if (interactable.isEmpty) return;
    final pos = interactable.indexOf(_focusedIndex);
    setState(() {
      _focusFromKeyboard = true;
      _focusedIndex = interactable[(pos + 1) % interactable.length];
      _keyboardSubMenuIndex = -1;
    });
  }

  void _applyFocusPrevious() {
    final interactable = _interactableIndices();
    if (interactable.isEmpty) return;
    final pos = interactable.indexOf(_focusedIndex);
    setState(() {
      _focusFromKeyboard = true;
      // Up with nothing focused starts from the last row.
      _focusedIndex = pos < 0
          ? interactable.last
          : interactable[(pos - 1 + interactable.length) % interactable.length];
      _keyboardSubMenuIndex = -1;
    });
  }

  void _openKeyboardSubMenuForFocusedItem() {
    if (_focusedIndex >= 0 && _itemHasChildren(_focusedIndex)) {
      setState(() => _keyboardSubMenuIndex = _focusedIndex);
    }
  }

  void _onHoverRow(int i) {
    setState(() {
      _focusFromKeyboard = false;
      _focusedIndex = i;
      _keyboardSubMenuIndex = -1;
    });
  }

  void _clearKeyboardSubMenuAndRefocus() {
    setState(() => _keyboardSubMenuIndex = -1);
    final panel = this as _MenuPanelState;
    panel._focusNode.requestFocus();
  }

  /// Acts on [event]; returns whether the menu used it.
  bool _handleKey(KeyEvent event) {
    final key = event.logicalKey;
    final menuKeys = {
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.escape,
    };
    if (!menuKeys.contains(key)) return _focusByTyping(event);
    // Key-up and repeat of a key the menu owns are consumed too, so they
    // cannot reach a widget behind the menu.
    if (event is! KeyDownEvent) return true;
    final interactable = _interactableIndices();
    if (key == LogicalKeyboardKey.escape) {
      widget.onClose();
      return true;
    }
    if (interactable.isEmpty) return true;

    if (key == LogicalKeyboardKey.arrowDown) {
      _applyFocusNext();
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _applyFocusPrevious();
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _openKeyboardSubMenuForFocusedItem();
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      if (widget.subMenu) {
        widget.onCloseSubMenu?.call();
      }
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.space) {
      if (_focusedIndex >= 0 && _focusedIndex < widget.items.length) {
        final item = widget.items[_focusedIndex];
        if (item.enabled && item is! OiMenuDivider) {
          if (_itemHasChildren(_focusedIndex)) {
            setState(() => _keyboardSubMenuIndex = _focusedIndex);
            return true;
          }
          item.onTap?.call();
          widget.onClose();
        }
      }
    }
    return true;
  }
}

/// Hover / sub-menu open state for [_MenuItemRowState].
///
/// All [setState] calls for the row live here.
mixin _MenuItemRowInteractionMixin on State<_MenuItemRow> {
  bool _hovered = false;
  bool _hoverSubMenuOpen = false;
  Timer? _openTimer;
  Timer? _closeTimer;

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  @override
  void didUpdateWidget(_MenuItemRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focused && !oldWidget.focused && widget.revealWhenFocused) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  /// Scrolls a long menu just enough to show this row.
  void _reveal() {
    if (!mounted) return;
    for (final policy in [
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    ]) {
      unawaited(Scrollable.ensureVisible(context, alignmentPolicy: policy));
    }
  }

  void _openHoverSubMenu() {
    final row = this as _MenuItemRowState;
    if (!row._hasChildren || _hoverSubMenuOpen) return;
    setState(() => _hoverSubMenuOpen = true);
  }

  void _closeHoverSubMenu() {
    if (!_hoverSubMenuOpen) return;
    setState(() => _hoverSubMenuOpen = false);
  }

  void _onMouseEnter() {
    _setHovered(true);
    widget.onHoverIndex();
    final row = this as _MenuItemRowState;
    if (row._hasChildren) {
      _closeTimer?.cancel();
      _openTimer?.cancel();
      _openTimer = Timer(const Duration(milliseconds: 150), _openHoverSubMenu);
    }
  }

  void _onMouseExit() {
    _setHovered(false);
    final row = this as _MenuItemRowState;
    if (row._hasChildren && _hoverSubMenuOpen) {
      _openTimer?.cancel();
      _closeTimer?.cancel();
      _closeTimer = Timer(
        const Duration(milliseconds: 300),
        _closeHoverSubMenu,
      );
    }
  }

  void _onSubMenuMouseEnter() {
    _closeTimer?.cancel();
  }

  void _onSubMenuMouseExit() {
    _closeTimer?.cancel();
    _closeTimer = Timer(const Duration(milliseconds: 300), _closeHoverSubMenu);
  }
}
