import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/components/overlays/oi_toast.dart';

/// Builds the badge at the start of a toast for its [OiToastLevel].
typedef OiToastIconBuilder =
    Widget Function(BuildContext context, OiToastLevel level);

/// Theme data for toast / snackbar components.
///
/// All fields are nullable; a `null` value instructs the component to use
/// its built-in defaults.
///
/// {@category Foundation}
@immutable
class OiToastThemeData {
  /// Creates an [OiToastThemeData].
  const OiToastThemeData({
    this.borderRadius,
    this.elevation,
    this.padding,
    this.iconSize,
    this.gap,
    this.backgroundColor,
    this.shadow,
    this.textStyle,
    this.borderColor,
    this.accentStrip,
    this.minWidth,
    this.maxWidth,
    this.iconBuilder,
    this.position,
    this.duration,
    this.margin,
    this.enterOffset,
    this.enterDuration,
    this.enterCurve,
  });

  /// The corner radius of the toast surface.
  final BorderRadius? borderRadius;

  /// The elevation (shadow depth) of the toast.
  final double? elevation;

  /// Internal padding of the toast content.
  final EdgeInsets? padding;

  /// Size of the status icon.
  final double? iconSize;

  /// Gap between the icon and message text.
  final double? gap;

  /// Background color override.
  final Color? backgroundColor;

  /// Explicit shadow override (takes precedence over [elevation]).
  final List<BoxShadow>? shadow;

  /// The message's style, merged over the theme's small text in the text
  /// colour.
  final TextStyle? textStyle;

  /// The outline. Defaults to the theme's border colour; a transparent
  /// colour draws none.
  final Color? borderColor;

  /// Whether a strip in the level's colour runs down the left edge.
  /// Defaults to `true`.
  final bool? accentStrip;

  /// The narrowest a toast gets. Defaults to 240.
  final double? minWidth;

  /// The widest a toast gets before its message wraps. Defaults to 400.
  final double? maxWidth;

  /// Builds the badge before the message, replacing the level's glyph.
  final OiToastIconBuilder? iconBuilder;

  /// Where toasts appear when [OiToast.show] names no position. Defaults to
  /// [OiToastPosition.bottomRight].
  final OiToastPosition? position;

  /// How long toasts stay when [OiToast.show] names no duration. Defaults to
  /// four seconds.
  final Duration? duration;

  /// The space between the toasts and the edges of the screen or of their
  /// [OiToastArea]. Defaults to 16 on every side.
  final EdgeInsets? margin;

  /// Where a toast starts from as it fades in, relative to its place, e.g.
  /// `Offset(0, 6)` to rise six pixels. Defaults to none.
  final Offset? enterOffset;

  /// How long the entrance takes. Defaults to 220 ms.
  final Duration? enterDuration;

  /// The pace of the entrance. Defaults to [Curves.easeOut].
  final Curve? enterCurve;

  /// Creates a copy with optionally overridden values.
  OiToastThemeData copyWith({
    BorderRadius? borderRadius,
    double? elevation,
    EdgeInsets? padding,
    double? iconSize,
    double? gap,
    Color? backgroundColor,
    List<BoxShadow>? shadow,
    TextStyle? textStyle,
    Color? borderColor,
    bool? accentStrip,
    double? minWidth,
    double? maxWidth,
    OiToastIconBuilder? iconBuilder,
    OiToastPosition? position,
    Duration? duration,
    EdgeInsets? margin,
    Offset? enterOffset,
    Duration? enterDuration,
    Curve? enterCurve,
  }) {
    return OiToastThemeData(
      borderRadius: borderRadius ?? this.borderRadius,
      elevation: elevation ?? this.elevation,
      padding: padding ?? this.padding,
      iconSize: iconSize ?? this.iconSize,
      gap: gap ?? this.gap,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      shadow: shadow ?? this.shadow,
      textStyle: textStyle ?? this.textStyle,
      borderColor: borderColor ?? this.borderColor,
      accentStrip: accentStrip ?? this.accentStrip,
      minWidth: minWidth ?? this.minWidth,
      maxWidth: maxWidth ?? this.maxWidth,
      iconBuilder: iconBuilder ?? this.iconBuilder,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      margin: margin ?? this.margin,
      enterOffset: enterOffset ?? this.enterOffset,
      enterDuration: enterDuration ?? this.enterDuration,
      enterCurve: enterCurve ?? this.enterCurve,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OiToastThemeData &&
        listEquals(other.shadow, shadow) &&
        other.borderRadius == borderRadius &&
        other.elevation == elevation &&
        other.padding == padding &&
        other.iconSize == iconSize &&
        other.gap == gap &&
        other.backgroundColor == backgroundColor &&
        other.textStyle == textStyle &&
        other.borderColor == borderColor &&
        other.accentStrip == accentStrip &&
        other.minWidth == minWidth &&
        other.maxWidth == maxWidth &&
        other.iconBuilder == iconBuilder &&
        other.position == position &&
        other.duration == duration &&
        other.margin == margin &&
        other.enterOffset == enterOffset &&
        other.enterDuration == enterDuration &&
        other.enterCurve == enterCurve;
  }

  @override
  int get hashCode => Object.hashAll([
    borderRadius,
    elevation,
    padding,
    iconSize,
    gap,
    backgroundColor,
    ...?shadow,
    textStyle,
    borderColor,
    accentStrip,
    minWidth,
    maxWidth,
    iconBuilder,
    position,
    duration,
    margin,
    enterOffset,
    enterDuration,
    enterCurve,
  ]);
}
