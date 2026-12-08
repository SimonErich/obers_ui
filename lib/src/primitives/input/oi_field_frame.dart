import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme.dart';

/// The surface of a field: the text-input theme's fill, and its ring at rest,
/// under the pointer and while anything inside has focus.
///
/// `OiTextInput` draws this itself. Use the frame for a field that is more
/// than a text input — a search pill with a clear button, a note bar with a
/// send button, an input beside a "Test" action — so it still looks and
/// behaves like every other field of the app.
///
/// The ring is drawn inside the frame, so it never changes its size, and
/// focus beats hover. An [outline] replaces the rest and hover rings with a
/// fixed one — a key that tested good or bad — while focus still shows.
///
/// {@category Primitives}
class OiFieldFrame extends StatefulWidget {
  /// Frames [child].
  const OiFieldFrame({
    required this.child,
    this.borderRadius,
    this.backgroundColor,
    this.padding = EdgeInsets.zero,
    this.height,
    this.focused,
    this.outline,
    super.key,
  });

  /// The field's content: an `OiRawInput` and whatever sits beside it.
  final Widget child;

  /// The outline; the text-input theme's radius when null.
  final BorderRadius? borderRadius;

  /// The fill; the text-input theme's background when null.
  final Color? backgroundColor;

  /// Space between the frame and [child].
  final EdgeInsetsGeometry padding;

  /// A fixed height; the content's own when null.
  final double? height;

  /// Whether to draw the focus ring regardless of where focus is — for a
  /// field that is the whole point of its screen and always looks active.
  /// When null the ring follows focus inside [child].
  final bool? focused;

  /// A ring that stands in for the rest and hover rings, e.g. green for a
  /// value that checked out. [BorderSide.none] draws none and ignores the
  /// pointer. Focus still draws the focus ring over it.
  final BorderSide? outline;

  @override
  State<OiFieldFrame> createState() => _OiFieldFrameState();
}

class _OiFieldFrameState extends State<OiFieldFrame> {
  var _hovered = false;
  var _focusInside = false;

  @override
  Widget build(BuildContext context) {
    final theme = OiTheme.of(context);
    final input = theme.components.textInput;
    final focused = widget.focused ?? _focusInside;
    final outline = widget.outline;
    final (color, width) = focused
        ? (input?.focusBorderColor, input?.focusBorderWidth)
        : outline != null
        ? (
            outline.style == BorderStyle.none ? null : outline.color,
            outline.width,
          )
        : _hovered
        ? (
            input?.hoverBorderColor ?? input?.borderColor,
            input?.hoverBorderWidth ?? input?.borderWidth,
          )
        : (input?.borderColor, input?.borderWidth);
    final radius =
        widget.borderRadius ??
        input?.borderRadius ??
        const BorderRadius.all(Radius.circular(8));
    final ring = color == null || width == null || width <= 0
        ? null
        : Border.all(color: color, width: width);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onFocusChange: (value) => setState(() => _focusInside = value),
        child: AnimatedContainer(
          duration: theme.effects.stateTransition,
          curve: theme.effects.stateTransitionCurve,
          height: widget.height,
          padding: widget.padding,
          // The ring as a foreground, inside the outline: like CSS
          // `box-shadow: inset`, it covers the fill's edge, not the content's
          // room.
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? input?.backgroundColor,
            borderRadius: radius,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border:
                ring ??
                Border.all(
                  color: (color ?? const Color(0x00000000)).withValues(
                    alpha: 0,
                  ),
                  width: 0,
                ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
