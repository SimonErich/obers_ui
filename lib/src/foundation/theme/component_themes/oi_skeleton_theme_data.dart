import 'package:flutter/widgets.dart';

/// Theme overrides for loading placeholders: `OiSkeletonLine`,
/// `OiSkeletonBox` and the `OiShimmer` that sweeps across them.
///
/// {@category Foundation}
@immutable
class OiSkeletonThemeData {
  /// Creates an [OiSkeletonThemeData].
  const OiSkeletonThemeData({
    this.color,
    this.highlightColor,
    this.period,
    this.curve,
    this.radius,
  });

  /// The placeholder's fill, and the shimmer's darker colour.
  final Color? color;

  /// The lighter band that sweeps across.
  final Color? highlightColor;

  /// How long one sweep takes.
  final Duration? period;

  /// The pace of a sweep.
  final Curve? curve;

  /// The corner radius of lines and boxes that set none of their own.
  ///
  /// Like a CSS `border-radius`, it never exceeds half the placeholder's
  /// height: a 14px line with an 8px radius is fully round. Without it lines
  /// are fully round and boxes have 4px corners.
  final double? radius;

  /// Creates a copy with optionally overridden values.
  OiSkeletonThemeData copyWith({
    Color? color,
    Color? highlightColor,
    Duration? period,
    Curve? curve,
    double? radius,
  }) => OiSkeletonThemeData(
    color: color ?? this.color,
    highlightColor: highlightColor ?? this.highlightColor,
    period: period ?? this.period,
    curve: curve ?? this.curve,
    radius: radius ?? this.radius,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OiSkeletonThemeData &&
          other.color == color &&
          other.highlightColor == highlightColor &&
          other.period == period &&
          other.curve == curve &&
          other.radius == radius;

  @override
  int get hashCode =>
      Object.hash(color, highlightColor, period, curve, radius);
}
