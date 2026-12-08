import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme.dart';

/// Fades its child in and lifts it into place the first time it is built:
/// new content arriving — results after a search, a panel after it loads —
/// rather than appearing all at once.
///
/// Plays once, on mount; a rebuild does not replay it. With reduced motion
/// the child is simply there.
///
/// {@category Primitives}
class OiAppear extends StatefulWidget {
  /// Creates an entrance for [child].
  const OiAppear({
    required this.child,
    this.duration = const Duration(milliseconds: 320),
    this.curve = const Cubic(0.2, 0.8, 0.2, 1),
    this.offset = const Offset(0, 6),
    super.key,
  });

  /// What appears.
  final Widget child;

  /// How long the entrance takes.
  final Duration duration;

  /// Its pace.
  final Curve curve;

  /// Where the child starts, relative to where it ends, in logical pixels.
  final Offset offset;

  @override
  State<OiAppear> createState() => _OiAppearState();
}

class _OiAppearState extends State<OiAppear>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final _progress = CurvedAnimation(
    parent: _controller,
    curve: widget.curve,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced =
        context.animations.reducedMotion ||
        MediaQuery.disableAnimationsOf(context);
    if (reduced) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      unawaited(_controller.forward());
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _progress,
    child: widget.child,
    builder: (context, child) {
      final t = _progress.value;
      return Opacity(
        opacity: _controller.value,
        child: Transform.translate(
          offset: widget.offset * (1 - t),
          child: child,
        ),
      );
    },
  );
}
