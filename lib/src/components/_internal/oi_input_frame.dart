// Internal widget — no need for public doc comments on private class

import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/foundation/oi_icons.dart';
import 'package:obers_ui/src/foundation/theme/oi_decoration_theme.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme.dart';
import 'package:obers_ui/src/primitives/display/oi_label.dart';

class OiInputFrame extends StatefulWidget {
  const OiInputFrame({
    required this.child,
    this.label,
    this.hint,
    this.error,
    this.focused = false,
    this.enabled = true,
    this.readOnly = false,
    this.leading,
    this.trailing,
    this.padding,
    this.leadingGap = 8,
    this.trailingGap = 0,
    this.counter,
    super.key,
  });

  final Widget child;
  final String? label;
  final String? hint;
  final String? error;
  final bool focused;
  final bool enabled;
  final bool readOnly;
  final Widget? leading;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;

  /// Horizontal gap between [leading] and the child. Defaults to 8.
  final double leadingGap;

  /// Horizontal gap between the child and [trailing]. Defaults to 0.
  final double trailingGap;

  /// Optional counter widget rendered below the input (e.g. "3/50").
  final Widget? counter;

  @override
  State<OiInputFrame> createState() => _OiInputFrameState();
}

class _OiInputFrameState extends State<OiInputFrame> {
  var _hovered = false;

  Widget get child => widget.child;
  String? get label => widget.label;
  String? get hint => widget.hint;
  String? get error => widget.error;
  bool get focused => widget.focused;
  bool get enabled => widget.enabled;
  bool get readOnly => widget.readOnly;
  Widget? get leading => widget.leading;
  Widget? get trailing => widget.trailing;
  EdgeInsetsGeometry? get padding => widget.padding;
  double get leadingGap => widget.leadingGap;
  double get trailingGap => widget.trailingGap;
  Widget? get counter => widget.counter;

  OiBorderStyle _resolveBorder(BuildContext context) {
    final dec = context.decoration;
    if (error != null && error!.isNotEmpty) {
      return dec.errorBorder;
    }
    if (focused) {
      return dec.focusBorder;
    }
    return dec.defaultBorder;
  }

  @override
  Widget build(BuildContext context) {
    final border = _resolveBorder(context);
    final colors = context.colors;
    final ti = context.components.textInput;
    final anim = context.animations;
    final effectivePadding =
        padding ??
        ti?.contentPadding ??
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8);
    // The text-input theme speaks for text inputs; the decoration theme is
    // the fallback for every bordered element. Focus beats hover, an error
    // beats both.
    final hasError = error != null && error!.isNotEmpty;
    final hovered = _hovered && enabled && !readOnly;
    final borderColor = hasError
        ? (ti?.validationErrorColor ?? border.color)
        : focused
        ? (ti?.focusBorderColor ?? border.color)
        : hovered
        ? (ti?.hoverBorderColor ?? ti?.borderColor ?? border.color)
        : (ti?.borderColor ?? border.color);
    final borderWidth = hasError
        ? border.width
        : focused
        ? (ti?.focusBorderWidth ?? border.width)
        : hovered
        ? (ti?.hoverBorderWidth ?? ti?.borderWidth ?? border.width)
        : (ti?.borderWidth ?? border.width);

    final row = Row(
      children: [
        if (leading != null) ...[leading!, SizedBox(width: leadingGap)],
        Expanded(child: child),
        if (trailing != null) ...[SizedBox(width: trailingGap), trailing!],
      ],
    );

    final Color bgColor;
    if (!enabled) {
      bgColor = ti?.disabledBackgroundColor ?? colors.surfaceSubtle;
    } else if (focused) {
      bgColor =
          ti?.focusBackgroundColor ?? ti?.backgroundColor ?? colors.surface;
    } else {
      bgColor = ti?.backgroundColor ?? colors.surface;
    }

    final resolvedRadius =
        ti?.borderRadius ?? border.borderRadius ?? BorderRadius.circular(8);

    // RepaintBoundary isolates the implicit focus/error border+background
    // animation to this field's own layer, so it doesn't invalidate and
    // repaint sibling fields across the rest of the form.
    final surfaceWidget = RepaintBoundary(
      child: _AnimatedInputSurface(
        borderColor: borderColor,
        borderWidth: borderWidth,
        borderRadius: resolvedRadius,
        backgroundColor: bgColor,
        duration: anim.fast,
        curve: Curves.easeOut,
        padding: effectivePadding,
        child: row,
      ),
    );

    // The theme's height is a floor: a single-line field is that tall with
    // its content centred, a multi-line one still grows.
    Widget frame = ti?.height == null
        ? surfaceWidget
        : ConstrainedBox(
            constraints: BoxConstraints(minHeight: ti!.height!),
            child: surfaceWidget,
          );

    if (!enabled) {
      frame = Opacity(opacity: 0.6, child: frame);
    }

    // Hover only changes the border, so the region wraps the field alone.
    frame = MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: frame,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null && label!.isNotEmpty) ...[
          OiLabel.smallStrong(label!),
          const SizedBox(height: 4),
        ],
        frame,
        if (hasError) ...[
          const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            child: Row(
              children: [
                // REQ-0025: error icon so color is never the sole indicator.
                Icon(
                  OiIcons.circleAlert, // error
                  size: 14,
                  color: colors.error.base,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    error!,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.error.base,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ] else if (hint != null) ...[
          const SizedBox(height: 4),
          Text(
            hint!,
            style: TextStyle(
              fontSize: 12,
              color: colors.textMuted,
              height: 1.3,
            ),
          ),
        ],
        if (counter != null) ...[
          const SizedBox(height: 4),
          Semantics(child: counter),
        ],
      ],
    );
  }
}

/// Implicitly animates border color, width, radius, and background color
/// so that focus/error transitions feel smooth rather than snapping.
class _AnimatedInputSurface extends ImplicitlyAnimatedWidget {
  const _AnimatedInputSurface({
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
    required this.backgroundColor,
    required this.padding,
    required super.duration,
    required super.curve,
    this.child,
  });

  final Color borderColor;
  final double borderWidth;
  final BorderRadius borderRadius;
  final Color backgroundColor;
  final EdgeInsetsGeometry padding;
  final Widget? child;

  @override
  _AnimatedInputSurfaceState createState() => _AnimatedInputSurfaceState();
}

class _AnimatedInputSurfaceState
    extends AnimatedWidgetBaseState<_AnimatedInputSurface> {
  ColorTween? _borderColorTween;
  Tween<double>? _borderWidthTween;
  BorderRadiusTween? _borderRadiusTween;
  ColorTween? _bgColorTween;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _borderColorTween =
        visitor(
              _borderColorTween,
              widget.borderColor,
              (dynamic value) => ColorTween(begin: value as Color),
            )
            as ColorTween?;
    _borderWidthTween =
        visitor(
              _borderWidthTween,
              widget.borderWidth,
              (dynamic value) => Tween<double>(begin: value as double),
            )
            as Tween<double>?;
    _borderRadiusTween =
        visitor(
              _borderRadiusTween,
              widget.borderRadius,
              (dynamic value) =>
                  BorderRadiusTween(begin: value as BorderRadius),
            )
            as BorderRadiusTween?;
    _bgColorTween =
        visitor(
              _bgColorTween,
              widget.backgroundColor,
              (dynamic value) => ColorTween(begin: value as Color),
            )
            as ColorTween?;
  }

  @override
  Widget build(BuildContext context) {
    final color = _borderColorTween?.evaluate(animation) ?? widget.borderColor;
    final width = _borderWidthTween?.evaluate(animation) ?? widget.borderWidth;
    final radius =
        _borderRadiusTween?.evaluate(animation) ?? widget.borderRadius;
    final bgColor =
        _bgColorTween?.evaluate(animation) ?? widget.backgroundColor;

    return CustomPaint(
      foregroundPainter: _InputFrameBorderPainter(
        color: color,
        width: width,
        radius: radius,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(color: bgColor, borderRadius: radius),
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );
  }
}

class _InputFrameBorderPainter extends CustomPainter {
  const _InputFrameBorderPainter({
    required this.color,
    required this.width,
    required this.radius,
  });

  final Color color;
  final double width;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (width <= 0) return;
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final rect = Offset.zero & size;
    // Draw the stroke fully inside to avoid visual size jumps on width changes.
    final rrect = radius.toRRect(rect).deflate(width / 2);
    canvas.drawRRect(rrect, strokePaint);
  }

  @override
  bool shouldRepaint(_InputFrameBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.width != width ||
        oldDelegate.radius != radius;
  }
}
