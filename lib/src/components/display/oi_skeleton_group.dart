import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme.dart';
import 'package:obers_ui/src/primitives/animation/oi_shimmer.dart';

/// The theme's placeholder [radius], held to half of [height] as CSS does.
double? _corner(double? radius, double? height) {
  if (radius == null) return null;
  return height == null ? radius : math.min(radius, height / 2);
}

/// A horizontal shimmer placeholder line.
///
/// Used inside an [OiSkeletonGroup] to represent a single line of text or
/// other narrow content while data is loading.
///
/// {@category Components}
class OiSkeletonLine extends StatelessWidget {
  /// Creates an [OiSkeletonLine].
  const OiSkeletonLine({this.width, this.height = 14, super.key});

  /// Optional width constraint. Defaults to filling available width.
  final double? width;

  /// Height of the line in logical pixels. Defaults to 14.
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return OiShimmer(
      active: _SkeletonScope.activeOf(context),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: context.components.skeleton?.color ?? colors.surfaceHover,
          borderRadius: BorderRadius.circular(
            _corner(context.components.skeleton?.radius, height) ?? height / 2,
          ),
        ),
      ),
    );
  }
}

/// A rectangular shimmer placeholder block.
///
/// Used inside an [OiSkeletonGroup] to represent images, cards, or other
/// rectangular content while data is loading.
///
/// {@category Components}
class OiSkeletonBox extends StatelessWidget {
  /// Creates an [OiSkeletonBox].
  const OiSkeletonBox({
    this.width,
    this.height,
    this.borderRadius,
    super.key,
  });

  /// Optional width constraint. Defaults to filling available width.
  final double? width;

  /// Optional height constraint.
  final double? height;

  /// The block's corners; defaults to the skeleton theme's radius, else 4.
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return OiShimmer(
      active: _SkeletonScope.activeOf(context),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: context.components.skeleton?.color ?? colors.surfaceHover,
          borderRadius:
              borderRadius ??
              BorderRadius.circular(
                _corner(context.components.skeleton?.radius, height) ?? 4,
              ),
        ),
      ),
    );
  }
}

/// A group of skeleton elements that can be toggled on/off together.
///
/// When [active] is `true` (the default), every [OiSkeletonLine] and
/// [OiSkeletonBox] inside it shimmers; when `false` they render as still
/// placeholders.
///
/// {@category Components}
class OiSkeletonGroup extends StatelessWidget {
  /// Creates an [OiSkeletonGroup].
  const OiSkeletonGroup({
    required this.children,
    this.active = true,
    super.key,
  });

  /// The skeleton elements to render.
  final List<Widget> children;

  /// When `false`, the shimmer animation is suppressed for all children.
  final bool active;

  @override
  Widget build(BuildContext context) {
    return _SkeletonScope(
      active: active,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Inherited scope
// ---------------------------------------------------------------------------

/// An [InheritedWidget] that propagates the skeleton [active] state.
///
/// [OiSkeletonLine] and [OiSkeletonBox] can read this to conditionally
/// suppress the shimmer effect.
class _SkeletonScope extends InheritedWidget {
  const _SkeletonScope({required this.active, required super.child});

  /// Whether skeletons within this scope should animate.
  final bool active;

  /// Whether a skeleton at [context] animates: true outside any group.
  static bool activeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SkeletonScope>()?.active ??
      true;

  @override
  bool updateShouldNotify(_SkeletonScope old) => old.active != active;
}
