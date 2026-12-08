import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/foundation/oi_overlays.dart';
import 'package:obers_ui/src/foundation/theme/oi_color_scheme.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme.dart';

/// The severity level of an [OiToast] notification.
///
/// {@category Components}
enum OiToastLevel {
  /// Informational message (blue).
  info,

  /// Success message (green).
  success,

  /// Warning message (amber).
  warning,

  /// Error message (red).
  error,
}

/// Screen position for an [OiToast] notification.
///
/// {@category Components}
enum OiToastPosition {
  /// Top-left corner.
  topLeft,

  /// Top-center.
  topCenter,

  /// Top-right corner.
  topRight,

  /// Bottom-left corner.
  bottomLeft,

  /// Bottom-center.
  bottomCenter,

  /// Bottom-right corner.
  bottomRight,
}

// ── Toast queue manager ──────────────────────────────────────────────────────

/// Manages a single overlay entry that renders all active toasts in a column.
class _OiToastQueue {
  _OiToastQueue._();

  static _OiToastQueue? _instance;
  // A getter is used here to lazily initialise the singleton; a Dart factory
  // constructor cannot conditionally return an already-created instance.
  // ignore: prefer_constructors_over_static_methods
  static _OiToastQueue get _shared => _instance ??= _OiToastQueue._();

  OiOverlayHandle? _handle;
  final List<_OiToastEntry> _entries = [];
  final _notifier = _ToastQueueNotifier();

  OiOverlayHandle addToast(
    BuildContext context, {
    required String message,
    required OiToastLevel level,
    required OiToastPosition position,
    required Duration duration,
    required bool pauseOnHover,
    _OiToastAreaState? area,
    Widget? action,
    VoidCallback? onDismiss,
  }) {
    final entry = _OiToastEntry(
      message: message,
      level: level,
      position: position,
      duration: duration,
      pauseOnHover: pauseOnHover,
      area: area,
      action: action,
      onDismiss: onDismiss,
    );
    _entries.add(entry);

    if (_handle == null || _handle!.isDismissed) {
      _createOverlay(context, position);
    } else {
      _handle!.update();
    }
    _notifier.notify();

    // Return a handle that removes this specific entry.
    return _OiSingleToastHandle(onDismiss: () => _removeEntry(entry));
  }

  void _removeEntry(_OiToastEntry entry) {
    _entries.remove(entry);
    if (_entries.isEmpty) {
      _handle?.dismiss();
      _handle = null;
    } else {
      _handle?.update();
    }
    _notifier.notify();
  }

  void _createOverlay(BuildContext context, OiToastPosition position) {
    final service = OiOverlays.maybeOf(context);

    Widget builder(BuildContext _) => ListenableBuilder(
      listenable: _notifier,
      builder: (ctx, _) => _OiToastColumn(
        entries: List.of(_entries),
        onEntryDismissed: _removeEntry,
      ),
    );

    if (service != null) {
      _handle = service.show(
        label: 'Toast notifications',
        builder: builder,
        zOrder: OiOverlayZOrder.toast,
        dismissible: false,
      );
    } else {
      final entry = OverlayEntry(builder: builder);
      Overlay.of(context).insert(entry);
      _handle = createOiOverlayHandle(entry);
    }
  }
}

class _ToastQueueNotifier extends ChangeNotifier {
  // Intentional notify wrapper to keep the public API surface minimal.
  void notify() => notifyListeners();
}

/// Data for a single queued toast.
class _OiToastEntry {
  _OiToastEntry({
    required this.message,
    required this.level,
    required this.position,
    required this.duration,
    required this.pauseOnHover,
    this.area,
    this.action,
    this.onDismiss,
  });

  final String message;
  final OiToastLevel level;
  final OiToastPosition position;
  final Duration duration;
  final bool pauseOnHover;

  /// The [OiToastArea] the toast belongs to, or null for the whole screen.
  final _OiToastAreaState? area;
  final Widget? action;
  final VoidCallback? onDismiss;
}

/// A fake handle that dismisses a single entry from the queue.
class _OiSingleToastHandle implements OiOverlayHandle {
  _OiSingleToastHandle({required VoidCallback onDismiss})
    : _onDismiss = onDismiss;

  final VoidCallback _onDismiss;
  bool _dismissed = false;

  @override
  bool get isDismissed => _dismissed;

  @override
  void dismiss() {
    if (_dismissed) return;
    _dismissed = true;
    _onDismiss();
  }

  @override
  void update() {}
}

/// Renders the column of active toasts.
class _OiToastColumn extends StatelessWidget {
  const _OiToastColumn({required this.entries, required this.onEntryDismissed});

  final List<_OiToastEntry> entries;
  final void Function(_OiToastEntry) onEntryDismissed;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();

    final position = entries.first.position;
    final isTop =
        position == OiToastPosition.topLeft ||
        position == OiToastPosition.topCenter ||
        position == OiToastPosition.topRight;

    final alignment = _alignmentOf(position);
    final area = entries.last.area;
    final margin =
        (area != null && area.mounted ? area.widget.margin : null) ??
        context.components.toast?.margin ??
        const EdgeInsets.all(16);

    final crossAlignment = switch (position) {
      OiToastPosition.topLeft ||
      OiToastPosition.bottomLeft => CrossAxisAlignment.start,
      OiToastPosition.topCenter ||
      OiToastPosition.bottomCenter => CrossAxisAlignment.center,
      OiToastPosition.topRight ||
      OiToastPosition.bottomRight => CrossAxisAlignment.end,
    };

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAlignment,
      children: [
        for (final (index, entry) in entries.indexed) ...[
          if (index > 0) const SizedBox(height: 8),
          OiToast(
            key: ValueKey(entry),
            label: entry.message,
            message: entry.message,
            level: entry.level,
            position: entry.position,
            duration: entry.duration,
            pauseOnHover: entry.pauseOnHover,
            action: entry.action,
            onDismiss: () {
              entry.onDismiss?.call();
              onEntryDismissed(entry);
            },
          ),
        ],
      ],
    );

    // In an area, the column hangs off the area's box: its edge sits the
    // margin inside the area's matching edge.
    if (area != null && area.mounted) {
      final inset = Offset(
        alignment.x < 0
            ? margin.left
            : alignment.x > 0
            ? -margin.right
            : 0,
        isTop ? margin.top : -margin.bottom,
      );
      return Align(
        alignment: Alignment.topLeft,
        child: CompositedTransformFollower(
          link: area.link,
          showWhenUnlinked: false,
          targetAnchor: alignment,
          followerAnchor: alignment,
          offset: inset,
          child: column,
        ),
      );
    }

    return Align(
      alignment: alignment,
      child: Padding(
        padding: isTop ? margin.copyWith(bottom: 0) : margin.copyWith(top: 0),
        child: column,
      ),
    );
  }
}

Alignment _alignmentOf(OiToastPosition position) => switch (position) {
  OiToastPosition.topLeft => Alignment.topLeft,
  OiToastPosition.topCenter => Alignment.topCenter,
  OiToastPosition.topRight => Alignment.topRight,
  OiToastPosition.bottomLeft => Alignment.bottomLeft,
  OiToastPosition.bottomCenter => Alignment.bottomCenter,
  OiToastPosition.bottomRight => Alignment.bottomRight,
};

/// Where the toasts shown from a screen appear: over this widget's box
/// instead of the whole window, e.g. a panel whose toasts should sit above
/// its own bottom bar.
///
/// [OiToast.show] uses the nearest area around the context it is given, or
/// else the first one inside it — so a screen that wraps one of its panels
/// in an area shows its toasts there. The position and margin still come
/// from the call and the toast theme.
///
/// {@category Components}
class OiToastArea extends StatefulWidget {
  /// Creates an area around [child].
  const OiToastArea({required this.child, this.margin, super.key});

  /// The box the toasts are placed in.
  final Widget child;

  /// The space between the toasts and the area's edges, in place of the
  /// toast theme's margin — e.g. to clear a bar along the bottom.
  final EdgeInsets? margin;

  /// The area around [context], else the first one inside it, or null.
  static _OiToastAreaState? _find(BuildContext context) {
    final around = context.getInheritedWidgetOfExactType<_OiToastAreaScope>();
    if (around != null) return around.area;
    _OiToastAreaState? inside;
    void visit(Element element) {
      if (inside != null) return;
      final widget = element.widget;
      if (widget is _OiToastAreaScope) {
        inside = widget.area;
        return;
      }
      element.visitChildElements(visit);
    }

    if (context is Element && context.mounted) {
      context.visitChildElements(visit);
    }
    return inside;
  }

  @override
  State<OiToastArea> createState() => _OiToastAreaState();
}

class _OiToastAreaState extends State<OiToastArea> {
  final link = LayerLink();

  @override
  Widget build(BuildContext context) => _OiToastAreaScope(
    area: this,
    child: CompositedTransformTarget(link: link, child: widget.child),
  );
}

class _OiToastAreaScope extends InheritedWidget {
  const _OiToastAreaScope({required this.area, required super.child});

  final _OiToastAreaState area;

  @override
  bool updateShouldNotify(_OiToastAreaScope oldWidget) =>
      area != oldWidget.area;
}

/// A transient notification banner that auto-dismisses after [duration].
///
/// [OiToast] displays a message with a colored left-border accent and optional
/// [action] widget. When [pauseOnHover] is `true` (the default), moving the
/// pointer over the toast pauses the auto-dismiss timer. The timer is also
/// paused while the widget is pressed on touch devices.
///
/// Use [OiToast.show] to insert a toast into the overlay stack. The returned
/// [OiOverlayHandle] can be used to dismiss the toast early.
///
/// {@category Components}
class OiToast extends StatefulWidget {
  /// Creates an [OiToast].
  const OiToast({
    required this.label,
    required this.message,
    this.level = OiToastLevel.info,
    this.position,
    this.duration,
    this.pauseOnHover = true,
    this.action,
    this.onDismiss,
    super.key,
  });

  /// The accessible label describing this toast for screen readers.
  final String label;

  /// The text message displayed in the toast.
  final String message;

  /// The severity level that controls the accent color and icon.
  final OiToastLevel level;

  /// Where on screen the toast appears. Defaults to the toast theme's
  /// position, else [OiToastPosition.bottomRight].
  final OiToastPosition? position;

  /// How long the toast remains visible before auto-dismissing. Defaults to
  /// the toast theme's duration, else four seconds.
  final Duration? duration;

  /// Whether hovering over the toast pauses the auto-dismiss timer.
  final bool pauseOnHover;

  /// An optional action widget rendered to the right of the message.
  final Widget? action;

  /// Called just before the toast is dismissed (either automatically or by
  /// the user).
  final VoidCallback? onDismiss;

  /// Shows a toast notification above the current widget tree.
  ///
  /// Multiple toasts are stacked vertically instead of overlapping. Inside
  /// (or above) an [OiToastArea] they appear over that area.
  /// [position] and [duration] default to the toast theme's.
  /// Returns an [OiOverlayHandle] for early dismissal.
  static OiOverlayHandle show(
    BuildContext context, {
    required String message,
    OiToastLevel level = OiToastLevel.info,
    OiToastPosition? position,
    Duration? duration,
    bool pauseOnHover = true,
    Widget? action,
    VoidCallback? onDismiss,
  }) {
    final theme = context.components.toast;
    return _OiToastQueue._shared.addToast(
      context,
      message: message,
      level: level,
      position: position ?? theme?.position ?? OiToastPosition.bottomRight,
      duration: duration ?? theme?.duration ?? const Duration(seconds: 4),
      pauseOnHover: pauseOnHover,
      area: OiToastArea._find(context),
      action: action,
      onDismiss: onDismiss,
    );
  }

  @override
  State<OiToast> createState() => _OiToastState();
}

class _OiToastState extends State<OiToast> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late CurvedAnimation _opacity;
  Timer? _timer;
  bool _hovered = false;
  bool _animationStarted = false;

  static const Duration _animDuration = Duration(milliseconds: 220);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  }

  /// How long the toast stays: its own duration, else the theme's.
  Duration get _duration =>
      widget.duration ??
      context.components.toast?.duration ??
      const Duration(seconds: 4);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced =
        context.animations.reducedMotion ||
        MediaQuery.disableAnimationsOf(context);
    final theme = context.components.toast;
    _controller.duration = reduced
        ? Duration.zero
        : theme?.enterDuration ?? _animDuration;
    _opacity.curve = theme?.enterCurve ?? Curves.easeOut;
    if (!_animationStarted) {
      _animationStarted = true;
      _scheduleTimer();
      unawaited(_controller.forward());
    }
  }

  void _scheduleTimer() {
    _timer?.cancel();
    _timer = Timer(_duration, _dismiss);
  }

  void _pauseTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _resumeTimer() {
    if (_timer == null && !_hovered) {
      _scheduleTimer();
    }
  }

  Future<void> _dismiss() async {
    if (!mounted) return;
    await _controller.reverse();
    if (mounted) widget.onDismiss?.call();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  Color _accentColor(OiColorScheme colors) {
    switch (widget.level) {
      case OiToastLevel.info:
        return colors.info.base;
      case OiToastLevel.success:
        return colors.success.base;
      case OiToastLevel.warning:
        return colors.warning.base;
      case OiToastLevel.error:
        return colors.error.base;
    }
  }

  String _icon() {
    switch (widget.level) {
      case OiToastLevel.info:
        return 'ℹ';
      case OiToastLevel.success:
        return '✓';
      case OiToastLevel.warning:
        return '⚠';
      case OiToastLevel.error:
        return '✕';
    }
  }

  String _iconSemanticLabel() {
    switch (widget.level) {
      case OiToastLevel.info:
        return 'Info';
      case OiToastLevel.success:
        return 'Success';
      case OiToastLevel.warning:
        return 'Warning';
      case OiToastLevel.error:
        return 'Error';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final accent = _accentColor(colors);
    final tt = context.components.toast;

    final effectiveBorderRadius = tt?.borderRadius ?? BorderRadius.circular(8);
    final effectivePadding =
        tt?.padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 12);
    final effectiveIconSize = tt?.iconSize ?? 16.0;
    final effectiveGap = tt?.gap ?? 8.0;
    final effectiveBgColor = tt?.backgroundColor ?? colors.surface;
    final effectiveShadow =
        tt?.shadow ??
        [
          BoxShadow(
            color: colors.overlay.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ];

    final borderColor = tt?.borderColor ?? colors.border;
    final badge =
        tt?.iconBuilder?.call(context, widget.level) ??
        Text(
          _icon(),
          style: TextStyle(
            color: accent,
            fontSize: effectiveIconSize,
            fontWeight: FontWeight.w700,
          ),
        );

    Widget toast = Semantics(
      label: widget.label,
      liveRegion: true,
      explicitChildNodes: true,
      child: Container(
        constraints: BoxConstraints(
          minWidth: tt?.minWidth ?? 240,
          maxWidth: tt?.maxWidth ?? 400,
        ),
        decoration: BoxDecoration(
          color: effectiveBgColor,
          borderRadius: effectiveBorderRadius,
          border: borderColor.a == 0 ? null : Border.all(color: borderColor),
          boxShadow: effectiveShadow,
        ),
        child: ClipRRect(
          borderRadius: effectiveBorderRadius,
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Colored left-border accent strip.
                if (tt?.accentStrip ?? true) Container(width: 4, color: accent),
                Flexible(
                  child: Padding(
                    padding: effectivePadding,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          label: _iconSemanticLabel(),
                          container: true,
                          excludeSemantics: true,
                          child: badge,
                        ),
                        SizedBox(width: effectiveGap),
                        Flexible(
                          child: Text(
                            widget.message,
                            style: textTheme.small
                                .copyWith(color: colors.text)
                                .merge(tt?.textStyle),
                          ),
                        ),
                        if (widget.action != null) ...[
                          SizedBox(width: effectiveGap),
                          widget.action!,
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (widget.pauseOnHover) {
      toast = MouseRegion(
        onEnter: (_) {
          _hovered = true;
          _pauseTimer();
        },
        onExit: (_) {
          _hovered = false;
          _scheduleTimer();
        },
        child: toast,
      );
    }

    // Pause on long-press for touch devices.
    toast = GestureDetector(
      onLongPressStart: (_) => _pauseTimer(),
      onLongPressEnd: (_) => _resumeTimer(),
      child: toast,
    );

    final enter = tt?.enterOffset ?? Offset.zero;
    return FadeTransition(
      opacity: _opacity,
      alwaysIncludeSemantics: true,
      child: enter == Offset.zero
          ? toast
          : AnimatedBuilder(
              animation: _opacity,
              builder: (context, child) => Transform.translate(
                offset: enter * (1 - _opacity.value),
                child: child,
              ),
              child: toast,
            ),
    );
  }
}
