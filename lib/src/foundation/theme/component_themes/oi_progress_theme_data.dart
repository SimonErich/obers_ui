import 'package:flutter/widgets.dart';

/// Theme data for linear- and circular-progress components.
///
/// All fields are nullable; a `null` value instructs the component to use
/// its built-in defaults.
///
/// {@category Foundation}
@immutable
class OiProgressThemeData {
  /// Creates an [OiProgressThemeData].
  const OiProgressThemeData({
    this.height,
    this.borderRadius,
    this.spinnerSweep,
    this.spinnerPeriod,
    this.spinnerTrack,
    this.spinnerCap,
  });

  /// The height of the linear progress track in logical pixels.
  final double? height;

  /// The corner radius of the linear progress track.
  final BorderRadius? borderRadius;

  /// How much of the ring an indeterminate circular indicator draws, as a
  /// share of a full turn. Defaults to `0.6`.
  final double? spinnerSweep;

  /// How long an indeterminate circular indicator takes for one turn.
  /// Defaults to 1200 ms.
  final Duration? spinnerPeriod;

  /// Whether an indeterminate circular indicator draws its track under the
  /// arc. Defaults to `true`.
  final bool? spinnerTrack;

  /// The ends of an indeterminate circular indicator's arc. Defaults to
  /// [StrokeCap.round]; [StrokeCap.butt] gives the square-cut ring of a CSS
  /// border spinner.
  final StrokeCap? spinnerCap;

  /// Creates a copy with optionally overridden values.
  OiProgressThemeData copyWith({
    double? height,
    BorderRadius? borderRadius,
    double? spinnerSweep,
    Duration? spinnerPeriod,
    bool? spinnerTrack,
    StrokeCap? spinnerCap,
  }) {
    return OiProgressThemeData(
      height: height ?? this.height,
      borderRadius: borderRadius ?? this.borderRadius,
      spinnerSweep: spinnerSweep ?? this.spinnerSweep,
      spinnerPeriod: spinnerPeriod ?? this.spinnerPeriod,
      spinnerTrack: spinnerTrack ?? this.spinnerTrack,
      spinnerCap: spinnerCap ?? this.spinnerCap,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OiProgressThemeData &&
        other.height == height &&
        other.borderRadius == borderRadius &&
        other.spinnerSweep == spinnerSweep &&
        other.spinnerPeriod == spinnerPeriod &&
        other.spinnerTrack == spinnerTrack &&
        other.spinnerCap == spinnerCap;
  }

  @override
  int get hashCode => Object.hash(
    height,
    borderRadius,
    spinnerSweep,
    spinnerPeriod,
    spinnerTrack,
    spinnerCap,
  );
}
