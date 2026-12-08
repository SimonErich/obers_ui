import 'dart:async';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme.dart';

/// The default pull distance required to trigger a pull-to-refresh.
const double _kRefreshTriggerDistance = 60;

/// A virtualised, lazily-rendered list of items.
///
/// Uses [ListView.builder] under the hood for efficient rendering of large
/// datasets. Only items near the visible viewport are built.
///
/// When [onRefresh] is provided, a pull-to-refresh gesture is enabled on
/// vertical lists: dragging the list down past its top edge by the theme's
/// refresh trigger distance (60 px by default) calls [onRefresh] once per
/// pull and shows a loading indicator at the top of the list until the
/// returned future completes. It works with both clamping and bouncing
/// scroll physics and at every density.
///
/// Only touch input pulls (a finger or a stylus). Scrolling past the top with
/// a mouse or a trackpad, as bouncing physics on macOS allow, never refreshes.
///
/// ```dart
/// OiVirtualList(
///   itemCount: items.length,
///   itemBuilder: (context, index) => Text(items[index]),
/// )
/// ```
///
/// {@category Primitives}
class OiVirtualList extends StatefulWidget {
  /// Creates an [OiVirtualList].
  const OiVirtualList({
    required this.itemCount,
    required this.itemBuilder,
    this.cacheExtent,
    this.onRefresh,
    this.controller,
    this.scrollDirection = Axis.vertical,
    this.reverse = false,
    this.padding,
    this.primary,
    this.physics,
    this.shrinkWrap = false,
    super.key,
  });

  /// Number of items in the list.
  final int itemCount;

  /// Builder for each item at the given index.
  final IndexedWidgetBuilder itemBuilder;

  /// Cache extent in pixels beyond the viewport.
  final double? cacheExtent;

  /// Called when the user pulls the list down past its top edge with touch
  /// input (a finger or a stylus).
  ///
  /// Called once per pull, and not again while a previous call is still
  /// running. A loading indicator is shown until the future completes.
  final Future<void> Function()? onRefresh;

  /// An optional scroll controller.
  final ScrollController? controller;

  /// The axis along which the list scrolls.
  final Axis scrollDirection;

  /// Whether to reverse the scroll direction.
  final bool reverse;

  /// Padding around the list content.
  final EdgeInsetsGeometry? padding;

  /// Whether this is the primary scroll view associated with the parent.
  final bool? primary;

  /// Custom scroll physics.
  final ScrollPhysics? physics;

  /// Whether the list should shrink-wrap its content.
  final bool shrinkWrap;

  @override
  State<OiVirtualList> createState() => _OiVirtualListState();
}

class _OiVirtualListState extends State<OiVirtualList> {
  bool _isRefreshing = false;

  /// How far the current drag has pulled the list past its leading edge.
  double _pullDistance = 0;

  /// Set once a pull has triggered a refresh, so the same pull cannot trigger
  /// another one however quickly [OiVirtualList.onRefresh] completes. Cleared
  /// when the scroll gesture ends.
  bool _pullLatched = false;

  double get _triggerDistance =>
      context.components.refreshIndicator?.triggerDistance ??
      _kRefreshTriggerDistance;

  Future<void> _triggerRefresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    try {
      await widget.onRefresh!();
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  /// Whether [details] belong to a drag by a finger or a stylus.
  ///
  /// Checked per drag rather than through the app's input modality, which
  /// only switches to touch a frame after the first touch lands. A trackpad
  /// scroll past the top with bouncing physics is not a pull.
  static bool _isTouchDrag(DragUpdateDetails? details) =>
      switch (details?.kind) {
        PointerDeviceKind.touch ||
        PointerDeviceKind.stylus ||
        PointerDeviceKind.invertedStylus => true,
        _ => false,
      };

  bool _handleScrollNotification(ScrollNotification notification) {
    if (widget.onRefresh == null) return false;
    // Only this list's own vertical scrolling counts, not a nested scrollable.
    if (notification.depth != 0) return false;
    if (notification.metrics.axis != Axis.vertical) return false;

    if (notification is ScrollStartNotification ||
        notification is ScrollEndNotification) {
      _pullDistance = 0;
      _pullLatched = false;
      return false;
    }

    if (notification is OverscrollNotification) {
      // Clamping physics: the position stays at the edge and the unused drag
      // is reported as overscroll (negative past the leading edge).
      if (_isTouchDrag(notification.dragDetails) &&
          notification.overscroll < 0) {
        _pullDistance += -notification.overscroll;
      }
    } else if (notification is ScrollUpdateNotification) {
      // Bouncing physics never report overscroll; the position itself moves
      // past the leading edge instead.
      final metrics = notification.metrics;
      final beyond = metrics.minScrollExtent - metrics.pixels;
      if (_isTouchDrag(notification.dragDetails) && beyond > 0) {
        if (beyond > _pullDistance) _pullDistance = beyond;
      }
    }

    if (!_pullLatched && !_isRefreshing && _pullDistance >= _triggerDistance) {
      _pullLatched = true;
      unawaited(_triggerRefresh());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final list = ListView.builder(
      scrollCacheExtent: widget.cacheExtent == null
          ? null
          : ScrollCacheExtent.pixels(widget.cacheExtent!),
      itemCount: widget.itemCount,
      itemBuilder: widget.itemBuilder,
      controller: widget.controller,
      scrollDirection: widget.scrollDirection,
      reverse: widget.reverse,
      padding: widget.padding,
      primary: widget.primary,
      physics: widget.physics,
      shrinkWrap: widget.shrinkWrap,
    );

    if (widget.onRefresh == null) return list;

    return NotificationListener<ScrollNotification>(
      onNotification: _handleScrollNotification,
      child: Stack(
        children: [
          list,
          if (_isRefreshing && widget.scrollDirection == Axis.vertical)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(context.spacing.sm),
                  child: _OiSpinner(
                    key: const ValueKey('oi_virtual_list_refresh_indicator'),
                    color:
                        context.components.refreshIndicator?.indicatorColor ??
                        context.colors.primary.base,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A simple platform-native spinner used as a loading indicator.
class _OiSpinner extends StatefulWidget {
  const _OiSpinner({required this.color, super.key});

  final Color color;

  @override
  State<_OiSpinner> createState() => _OiSpinnerState();
}

class _OiSpinnerState extends State<_OiSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _controller.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced =
        context.animations.reducedMotion ||
        MediaQuery.disableAnimationsOf(context);
    _controller.duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 800);
    if (reduced && _controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!reduced && !_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: SizedBox(
        width: 24,
        height: 24,
        child: CustomPaint(painter: _SpinnerPainter(widget.color)),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      0,
      4.2,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) => oldDelegate.color != color;
}
