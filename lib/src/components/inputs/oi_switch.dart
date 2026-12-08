import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme.dart';
import 'package:obers_ui/src/primitives/display/oi_label.dart';
import 'package:obers_ui/src/primitives/interaction/oi_tappable.dart';

/// The size variants for [OiSwitch].
///
/// {@category Components}
enum OiSwitchSize {
  /// A small 28×16 dp switch track.
  small,

  /// A medium 40×22 dp switch track (default).
  medium,

  /// A large 52×28 dp switch track.
  large,
}

/// An animated toggle switch with on/off states.
///
/// The thumb slides between the off (left) and on (right) positions with an
/// [AnimatedContainer] transition. The track is rounded and colored using the
/// primary color when [value] is `true` and a muted grey when `false`.
///
/// Track dimensions are controlled by [size]:
/// - [OiSwitchSize.small]: 28×16 dp
/// - [OiSwitchSize.medium]: 40×22 dp
/// - [OiSwitchSize.large]: 52×28 dp
///
/// {@category Components}
class OiSwitch extends StatefulWidget {
  /// Creates an [OiSwitch].
  const OiSwitch({
    required this.value,
    this.onChanged,
    this.size = OiSwitchSize.medium,
    this.enabled = true,
    this.label,
    this.semanticLabel,
    this.labelLeading = false,
    super.key,
  });

  /// Whether the switch is currently on.
  final bool value;

  /// Called when the user toggles the switch.
  final ValueChanged<bool>? onChanged;

  /// The size variant of the switch.
  final OiSwitchSize size;

  /// Whether the switch responds to taps.
  final bool enabled;

  /// Optional label rendered to the right of the switch.
  final String? label;

  /// The name screen readers announce for the switch, when it has no visible
  /// [label] (the surrounding UI shows the text), or to say it differently.
  ///
  /// Defaults to [label]. Nothing is drawn for it.
  final String? semanticLabel;

  /// Places the visible label before the switch, useful in trailing toolbars.
  final bool labelLeading;

  @override
  State<OiSwitch> createState() => _OiSwitchState();
}

class _OiSwitchState extends State<OiSwitch> {
  ({double width, double height}) _dimensions() {
    switch (widget.size) {
      case OiSwitchSize.small:
        return (width: 28, height: 16);
      case OiSwitchSize.medium:
        return (width: 40, height: 22);
      case OiSwitchSize.large:
        return (width: 52, height: 28);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dim = _dimensions();
    final st = context.components.switchTheme;
    final trackW = st?.width ?? dim.width;
    final trackH = st?.height ?? dim.height;
    final padding = st?.thumbInset ?? 2.0;
    final thumbSize = trackH - padding * 2;
    final travelDistance = trackW - thumbSize - padding * 2;

    final trackColor = widget.value
        ? (st?.activeTrackColor ?? colors.primary.base)
        : (st?.inactiveTrackColor ?? colors.border);

    final reduceMotion =
        context.animations.reducedMotion ||
        MediaQuery.disableAnimationsOf(context);
    final trackDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 300);
    final thumbDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 350);

    final track = AnimatedContainer(
      duration: trackDuration,
      curve: Curves.easeInOut,
      width: trackW,
      height: trackH,
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(trackH / 2),
      ),
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: thumbDuration,
            curve: Curves.easeOutBack,
            top: padding,
            left: widget.value ? padding + travelDistance : padding,
            child: AnimatedContainer(
              duration: thumbDuration,
              curve: Curves.easeInOut,
              width: thumbSize,
              height: thumbSize,
              decoration: BoxDecoration(
                color: st?.thumbColor ?? colors.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: colors.overlay.withValues(
                      alpha: widget.value ? 0.4 : 0.3,
                    ),
                    blurRadius: widget.value ? 6 : 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    Widget content = OiTappable(
      onTap: widget.enabled
          ? () => widget.onChanged?.call(!widget.value)
          : null,
      enabled: widget.enabled,
      clipBorderRadius: BorderRadius.circular(trackH / 2),
      child: track,
    );

    if (widget.label != null) {
      content = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled
            ? () => widget.onChanged?.call(!widget.value)
            : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!widget.labelLeading) ...[content, const SizedBox(width: 8)],
            OiLabel.body(
              widget.label!,
              color: colors.text,
              style: const TextStyle(fontSize: 14),
            ),
            if (widget.labelLeading) ...[const SizedBox(width: 8), content],
          ],
        ),
      );
    }

    // One node for screen readers: named, with its on/off state and a tap
    // action, instead of the unlabelled button the inner [OiTappable] makes.
    return Semantics(
      container: true,
      label: widget.semanticLabel ?? widget.label,
      toggled: widget.value,
      enabled: widget.enabled,
      onTap: widget.enabled && widget.onChanged != null
          ? () => widget.onChanged!(!widget.value)
          : null,
      child: ExcludeSemantics(child: content),
    );
  }
}
