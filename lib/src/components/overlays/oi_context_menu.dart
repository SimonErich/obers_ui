import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/components/overlays/oi_menu_item.dart';
import 'package:obers_ui/src/foundation/oi_icons.dart';
import 'package:obers_ui/src/foundation/oi_overlays.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme.dart';
import 'package:obers_ui/src/primitives/display/oi_icon.dart';
import 'package:obers_ui/src/primitives/display/oi_label.dart';
import 'package:obers_ui/src/primitives/interaction/oi_tappable.dart';

export 'package:obers_ui/src/components/overlays/oi_menu_item.dart';

part 'oi_context_menu/oi_context_menu_layout_delegates.part.dart';
part 'oi_context_menu/oi_context_menu_interactions.part.dart';
part 'oi_context_menu/oi_context_menu_panel.part.dart';
part 'oi_context_menu/oi_context_menu_item_row.part.dart';
part 'oi_context_menu/oi_context_menu_submenu.part.dart';
part 'oi_context_menu/oi_context_menu_root.part.dart';

/// A widget that opens a context menu on right-click (pointer) or long-press
/// (touch).
///
/// The menu appears at the cursor/finger position via the [Overlay]. Keyboard
/// navigation with arrow keys, Enter/Space to select, and Escape to dismiss
/// is supported. Disabled items are shown greyed-out and cannot be selected.
/// Sub-menus open on hover (pointer) or tap (touch), and via right-arrow key.
///
/// ```dart
/// OiContextMenu(
///   label: 'File options',
///   items: [
///     OiMenuItem(label: 'Cut', shortcut: 'Cmd+X', onTap: _cut),
///     OiMenuItem(label: 'Copy', shortcut: 'Cmd+C', onTap: _copy),
///     const OiMenuDivider(),
///     OiMenuItem(
///       label: 'Share',
///       icon: OiIcons.share,
///       children: [
///         OiMenuItem(label: 'Email', onTap: _shareEmail),
///         OiMenuItem(label: 'Link', onTap: _shareLink),
///       ],
///     ),
///     const OiMenuDivider(),
///     OiMenuItem(label: 'Delete', destructive: true, onTap: _delete),
///   ],
///   child: myWidget,
/// )
/// ```
///
/// For a dropdown — a "Sort", "⋯" or "Download" button — use
/// [OiContextMenu.anchored]: the menu opens under its trigger instead of at
/// the pointer, the trigger opens it from the keyboard too, and a second click
/// on the trigger closes it.
///
/// {@category Components}
class OiContextMenu extends StatefulWidget {
  /// Creates an [OiContextMenu].
  const OiContextMenu({
    required this.label,
    required Widget this.child,
    required this.items,
    this.enabled = true,
    this.openOnTap = false,
    super.key,
  }) : builder = null,
       alignment = OiMenuAlignment.start,
       matchTriggerWidth = false;

  /// Creates a dropdown menu anchored to the trigger [builder] returns.
  ///
  /// [builder] receives an [OiMenuTrigger]: wire its `open` to the trigger's
  /// own tap handler — so a click, Enter and Space all open the menu, and the
  /// trigger keeps its own hover and focus states — and read `expanded` to
  /// style the trigger or announce it. The menu appears under the trigger, aligned
  /// to its [alignment] edge, and flips above it when there is no room
  /// below. Focus returns to the trigger when the menu closes. With
  /// [matchTriggerWidth] it is at least as wide as the trigger, as a select
  /// field's list is.
  ///
  /// ```dart
  /// OiContextMenu.anchored(
  ///   label: 'Sort',
  ///   items: [OiMenuItem(label: 'Newest', onTap: _newest)],
  ///   builder: (context, menu) =>
  ///       OiButton.secondary(label: 'Newest', onTap: menu.open),
  /// )
  /// ```
  const OiContextMenu.anchored({
    required this.label,
    required this.items,
    required OiMenuTriggerBuilder this.builder,
    this.enabled = true,
    this.alignment = OiMenuAlignment.start,
    this.matchTriggerWidth = false,
    super.key,
  }) : child = null,
       openOnTap = false;

  /// The accessible label describing this context menu for screen readers.
  final String label;

  /// The widget that triggers the context menu; null for
  /// [OiContextMenu.anchored], which builds its trigger with [builder].
  final Widget? child;

  /// Builds the trigger of an anchored menu.
  final OiMenuTriggerBuilder? builder;

  /// Which edge of the trigger an anchored menu lines up with.
  final OiMenuAlignment alignment;

  /// Whether an anchored menu is at least as wide as its trigger — for a
  /// select field, whose options should line up under the whole field.
  final bool matchTriggerWidth;

  /// The menu items to display.
  final List<OiMenuItem> items;

  /// Whether the context menu is active. Defaults to `true`.
  final bool enabled;

  /// Whether a normal (left) click / tap should open the context menu.
  ///
  /// Defaults to `false` – only right-click and long-press trigger the menu.
  /// Set to `true` for action buttons (e.g. a "⋮" icon in a table row) where
  /// a single click is the expected interaction.
  final bool openOnTap;

  @override
  State<OiContextMenu> createState() => _OiContextMenuState();
}

/// Builds the trigger of an [OiContextMenu.anchored].
typedef OiMenuTriggerBuilder =
    Widget Function(BuildContext context, OiMenuTrigger menu);

/// What the trigger of an [OiContextMenu.anchored] can do with its menu.
final class OiMenuTrigger {
  const OiMenuTrigger._(this._menu);

  final _OiContextMenuState _menu;

  /// Opens the menu under the trigger. Does nothing while the menu is
  /// disabled; a second call from the click that just closed it is ignored.
  void open() {
    if (_menu.widget.enabled) _menu._openAnchored();
  }

  /// Closes the menu.
  void close() => _menu._close();

  /// Whether the menu is showing.
  bool get expanded => _menu._handle != null;
}

/// Which edge of its trigger an anchored menu lines up with.
enum OiMenuAlignment {
  /// The menu's left edge meets the trigger's left edge.
  start,

  /// The menu's right edge meets the trigger's right edge.
  end,
}

class _OiContextMenuState extends State<OiContextMenu> {
  OiOverlayHandle? _handle;
  ScrollPosition? _scrollPosition;
  final GlobalKey _triggerKey = GlobalKey();
  FocusNode? _returnFocus;

  /// The pointer that went down on the trigger while the menu was open (or
  /// had just been closed by that same pointer). Its tap must close the menu,
  /// not reopen it.
  var _swallowNextOpen = false;
  var _justClosed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateScrollListener();
  }

  void _updateScrollListener() {
    final shouldListen = _handle != null;
    final newPosition = shouldListen
        ? Scrollable.maybeOf(context)?.position
        : null;

    if (newPosition == _scrollPosition) return;

    _scrollPosition?.removeListener(_onAncestorScroll);
    _scrollPosition = newPosition;
    _scrollPosition?.addListener(_onAncestorScroll);
  }

  void _onAncestorScroll() {
    _close();
  }

  void _openAnchored() {
    if (_swallowNextOpen) {
      _swallowNextOpen = false;
      return;
    }
    final box = _triggerKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final anchor = box.localToGlobal(Offset.zero) & box.size;
    _show(anchor.bottomLeft, anchor: anchor);
  }

  void _show(Offset globalPosition, {Rect? anchor}) {
    _close();
    _returnFocus = FocusManager.instance.primaryFocus;

    final overlays = OiOverlays.maybeOf(context);
    if (overlays != null) {
      _handle = overlays.show(
        label: widget.label,
        zOrder: OiOverlayZOrder.dropdown,
        dismissOnScroll: true,
        onDismiss: _close,
        builder: (_) => _ContextMenuRoot(
          position: globalPosition,
          anchor: anchor,
          alignEnd: widget.alignment == OiMenuAlignment.end,
          minWidth: widget.matchTriggerWidth ? anchor?.width : null,
          items: widget.items,
          onClose: _close,
        ),
      );
    } else {
      final overlay = Overlay.of(context);
      late final OverlayEntry entry;
      entry = OverlayEntry(
        builder: (_) => Semantics(
          label: widget.label,
          scopesRoute: true,
          explicitChildNodes: true,
          child: Stack(
            children: [
              Positioned.fill(
                child: Listener(
                  behavior: HitTestBehavior.translucent,
                  onPointerDown: (_) => _close(),
                ),
              ),
              _ContextMenuRoot(
                position: globalPosition,
                anchor: anchor,
                alignEnd: widget.alignment == OiMenuAlignment.end,
                minWidth: widget.matchTriggerWidth ? anchor?.width : null,
                items: widget.items,
                onClose: _close,
              ),
            ],
          ),
        ),
      );
      overlay.insert(entry);
      _handle = createOiOverlayHandle(entry);
    }

    _updateScrollListener();
    if (widget.builder != null) setState(() {});
  }

  void _close() {
    if (!_dismiss()) return;
    // A pointer that closed the menu from outside may be landing on the
    // trigger in this same event; see [_onTriggerPointerDown].
    _justClosed = true;
    scheduleMicrotask(() => _justClosed = false);
    final returnFocus = _returnFocus;
    _returnFocus = null;
    if (returnFocus != null && returnFocus.context != null) {
      returnFocus.requestFocus();
    }
    if (widget.builder != null) setState(() {});
  }

  /// Removes the menu's overlay; returns whether one was showing.
  bool _dismiss() {
    _scrollPosition?.removeListener(_onAncestorScroll);
    _scrollPosition = null;
    final handle = _handle;
    _handle = null;
    handle?.dismiss();
    return handle != null;
  }

  void _onTriggerPointerDown(PointerDownEvent _) {
    if (_handle != null || _justClosed) _swallowNextOpen = true;
  }

  // The tap (if any) resolves after the pointer-up dispatch, so the flag is
  // cleared only once that has run: a drag that never taps cannot leave it
  // armed for the next real open.
  void _onTriggerPointerEnd(PointerEvent _) =>
      scheduleMicrotask(() => _swallowNextOpen = false);

  @override
  void dispose() {
    _dismiss();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final builder = widget.builder;
    if (builder != null) {
      return Listener(
        onPointerDown: _onTriggerPointerDown,
        onPointerUp: _onTriggerPointerEnd,
        onPointerCancel: _onTriggerPointerEnd,
        child: KeyedSubtree(
          key: _triggerKey,
          child: builder(context, OiMenuTrigger._(this)),
        ),
      );
    }
    final child = widget.child!;
    if (!widget.enabled) return child;

    return GestureDetector(
      // onSecondaryTapDown shows the menu immediately on right-click.
      // Registering this callback also makes Flutter's gesture recognizer
      // claim the pointer, which on web calls preventDefault() on the DOM
      // contextmenu event — suppressing the browser's native context menu.
      onSecondaryTapDown: (details) => _show(details.globalPosition),
      // Long-press for touch devices.
      onLongPressStart: (details) => _show(details.globalPosition),
      // When openOnTap is true, a normal click/tap opens the menu.
      onTapUp: widget.openOnTap
          ? (details) => _show(details.globalPosition)
          : null,
      behavior: HitTestBehavior.opaque,
      child: child,
    );
  }
}
