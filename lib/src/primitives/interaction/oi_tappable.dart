import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/foundation/oi_accessibility.dart';
import 'package:obers_ui/src/foundation/theme/oi_effects_theme.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme.dart';
import 'package:obers_ui/src/primitives/interaction/oi_touch_target.dart';

/// A foundational interactive widget that handles tap, double-tap, long-press,
/// hover, focus, and disabled states with animated visual feedback.
///
/// [OiTappable] reads interactive state effects from [OiEffectsTheme] and
/// applies background overlay, halo/glow, and scale transforms according to
/// the current state:
///
/// - **Pressed / active**: [OiEffectsTheme.active] (highest priority)
/// - **Hovered**: [OiEffectsTheme.hover] (pointer devices only)
/// - **Focused**: [OiEffectsTheme.focus]
/// - **Disabled**: 0.4 opacity, all interaction suppressed
///
/// A surface that has its own colours for these states — a pill that darkens
/// under the pointer, a row that tints — passes [background],
/// [hoverBackground] and [activeBackground]. The fill is painted in the
/// [clipBorderRadius] outline and cross-fades between states; the theme's
/// generic overlay steps aside for every state the widget colours itself.
/// [pressedScale] overrides the theme's press scale the same way.
///
/// The theme's wash is one colour for every surface; a surface it would not
/// show on — ink, an accent — passes its own as [overlayColor]. A card that
/// rises under the pointer passes [hoverShadows] and [hoverOffset]; one that
/// grows passes [hoverScale]. Where the theme says
/// [OiEffectsTheme.stateLayerBehindContent], the wash is painted between the
/// fill and the child.
///
/// The focus ring follows [clipBorderRadius] when one is given, and is drawn
/// [OiFocusRingStyle.offset] outside the element when that is above zero.
///
/// On touch platforms (Android, iOS) a transparent padding region ensures a
/// minimum 48 × 48 dp tap target via [OiA11y.minTouchTarget].  On pointer
/// platforms no extra padding is added.
///
/// {@category Primitives}
class OiTappable extends StatefulWidget {
  /// Creates an [OiTappable].
  const OiTappable({
    required this.child,
    this.onTap,
    this.onDoubleTap,
    this.onLongPress,
    this.onHover,
    this.onFocusChange,
    this.enabled = true,
    this.focusable = true,
    this.dragging = false,
    this.semanticLabel,
    this.cursor,
    this.clipBorderRadius,
    this.background,
    this.hoverBackground,
    this.activeBackground,
    this.pressedScale,
    this.overlayColor,
    this.hoverShadows,
    this.hoverOffset,
    this.hoverScale,
    this.stateOverlay = true,
    super.key,
  });

  /// The widget to render inside the tappable area.
  final Widget child;

  /// Called when the widget is tapped.
  final VoidCallback? onTap;

  /// Called when the widget is double-tapped.
  final VoidCallback? onDoubleTap;

  /// Called when the widget is long-pressed.
  final VoidCallback? onLongPress;

  /// Called when the hover state changes (pointer devices only).
  final ValueChanged<bool>? onHover;

  /// Called when the focus state changes.
  final ValueChanged<bool>? onFocusChange;

  /// Whether the widget responds to interactions.
  ///
  /// When `false`, callbacks are suppressed and the widget renders at 0.4
  /// opacity to indicate its disabled state.
  final bool enabled;

  /// Whether the widget participates in keyboard focus traversal.
  ///
  /// When `false`, the [Focus] node cannot receive focus.
  final bool focusable;

  /// Whether the widget is currently being dragged.
  ///
  /// This state is managed externally (e.g. by a parent [Draggable] or
  /// [LongPressDraggable]) and causes [OiEffectsTheme.dragging] to be applied.
  /// Dragging takes the highest visual priority among all interactive states.
  final bool dragging;

  /// An optional label announced by screen readers in place of the child's
  /// semantic content.
  final String? semanticLabel;

  /// The mouse cursor to display when hovering over this widget.
  ///
  /// Defaults to [SystemMouseCursors.click] when [enabled] is true and
  /// [SystemMouseCursors.basic] when disabled.
  final MouseCursor? cursor;

  /// Optional border radius used to clip the hover/active background overlay.
  ///
  /// When non-null the state overlay is clipped to this radius so it matches
  /// the visible shape of the child (e.g. a rounded button).
  final BorderRadius? clipBorderRadius;

  /// The fill at rest, painted in the [clipBorderRadius] outline behind the
  /// child. Null paints nothing.
  final Color? background;

  /// The fill while the pointer is over the widget.
  ///
  /// When set, the theme's hover overlay is not painted: this colour is the
  /// hover state.
  final Color? hoverBackground;

  /// The fill while the widget is pressed; defaults to [hoverBackground].
  ///
  /// When this or [hoverBackground] is set, the theme's pressed overlay is not
  /// painted.
  final Color? activeBackground;

  /// The scale while pressed, overriding [OiEffectsTheme.active]'s.
  final double? pressedScale;

  /// The hover and pressed wash, overriding the theme's colour for both — a
  /// light wash on a dark surface, where the theme's dark one would not show.
  final Color? overlayColor;

  /// Shadows cast while the pointer is over the widget, faded in from none.
  final List<BoxShadow>? hoverShadows;

  /// How far the widget moves while the pointer is over it (and while it is
  /// pressed), e.g. `Offset(0, -2)` to rise.
  final Offset? hoverOffset;

  /// The scale while the pointer is over the widget and it is not pressed.
  final double? hoverScale;

  /// Whether the theme's hover and pressed wash is painted over the child.
  ///
  /// Turn it off for a surface that shows its states another way — it
  /// scales, glows or underlines — so no tinted box appears on top. Focus
  /// ring, cursor and semantics are unaffected.
  final bool stateOverlay;

  @override
  State<OiTappable> createState() => _OiTappableState();
}

class _OiTappableState extends State<OiTappable> {
  bool _isHovered = false;
  bool _isPressed = false;
  bool _isFocused = false;
  FocusHighlightMode _highlightMode = FocusHighlightMode.touch;

  @override
  void initState() {
    super.initState();
    _highlightMode = FocusManager.instance.highlightMode;
    FocusManager.instance.addHighlightModeListener(_handleHighlightModeChange);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(
      _handleHighlightModeChange,
    );
    super.dispose();
  }

  void _handleHighlightModeChange(FocusHighlightMode mode) {
    if (_highlightMode != mode) setState(() => _highlightMode = mode);
  }

  // ── State helpers ──────────────────────────────────────────────────────────

  void _setHovered(bool value) {
    if (_isHovered != value) setState(() => _isHovered = value);
  }

  void _setPressed(bool value) {
    if (_isPressed != value) setState(() => _isPressed = value);
  }

  void _setFocused(bool value) {
    if (_isFocused != value) setState(() => _isFocused = value);
  }

  // ── Effective style ────────────────────────────────────────────────────────

  OiInteractiveStyle _effectiveStyle(OiEffectsTheme effects) {
    if (!widget.enabled) return OiInteractiveStyle.none;
    if (widget.dragging) return effects.dragging;
    if (_isPressed) return effects.active;
    if (_isHovered) return effects.hover;
    if (_isFocused) return effects.focus;
    return OiInteractiveStyle.none;
  }

  /// Whether the widget colours its own hover and pressed states.
  bool get _ownsStateFill =>
      widget.hoverBackground != null || widget.activeBackground != null;

  bool get _paintsFill => widget.background != null || _ownsStateFill;

  Color? get _fill {
    if (!widget.enabled) return widget.background;
    if (_isPressed) {
      return widget.activeBackground ??
          widget.hoverBackground ??
          widget.background;
    }
    if (_isHovered) return widget.hoverBackground ?? widget.background;
    return widget.background;
  }

  Color _overlayColor(OiInteractiveStyle style) {
    if (!widget.stateOverlay) return const Color(0x00000000);
    final ownState =
        _ownsStateFill && !widget.dragging && (_isPressed || _isHovered);
    if (ownState) return const Color(0x00000000);
    final custom = widget.overlayColor;
    if (custom != null && !widget.dragging && (_isPressed || _isHovered)) {
      return custom;
    }
    return style.backgroundOverlay;
  }

  /// Whether the pointer is over the widget, as far as its looks go.
  bool get _hoverLook =>
      widget.enabled && !widget.dragging && (_isHovered || _isPressed);

  double _scale(OiInteractiveStyle style) {
    final pressed = widget.enabled && !widget.dragging && _isPressed;
    if (pressed && widget.pressedScale != null) return widget.pressedScale!;
    if (!pressed && _hoverLook && widget.hoverScale != null) {
      return widget.hoverScale!;
    }
    return style.scale;
  }

  /// [shadows] at no size and no colour: what CSS fades a shadow in from.
  static List<BoxShadow> _none(List<BoxShadow> shadows) => [
    for (final shadow in shadows)
      BoxShadow(
        color: shadow.color.withValues(alpha: 0),
        blurStyle: shadow.blurStyle,
      ),
  ];

  /// [radius] with [by] added to every corner, so a ring drawn [by] outside
  /// an outline stays parallel to it.
  static BorderRadius _grow(BorderRadius radius, double by) {
    if (by == 0) return radius;
    final add = Radius.circular(by);
    return BorderRadius.only(
      topLeft: radius.topLeft + add,
      topRight: radius.topRight + add,
      bottomLeft: radius.bottomLeft + add,
      bottomRight: radius.bottomRight + add,
    );
  }

  // ── Gesture callbacks ──────────────────────────────────────────────────────

  void _handleTapDown(TapDownDetails _) => _setPressed(true);
  void _handleTapUp(TapUpDetails _) => _setPressed(false);
  void _handleTapCancel() => _setPressed(false);

  void _handleTap() {
    if (widget.enabled) widget.onTap?.call();
  }

  void _handleDoubleTap() {
    if (widget.enabled) widget.onDoubleTap?.call();
  }

  void _handleLongPress() {
    if (widget.enabled) widget.onLongPress?.call();
  }

  // ── Keyboard callbacks ─────────────────────────────────────────────────────

  /// Whether this widget saw the key-down of the activation key now held.
  ///
  /// A key-up only activates when its key-down landed here too, like a
  /// native button: focus that arrives mid-press — returned by a menu that the
  /// key-down just closed — must not turn the key-up into a second activation.
  bool _activationKeyDown = false;

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (!widget.enabled) return KeyEventResult.ignored;

    final isActivationKey =
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space;

    if (!isActivationKey) return KeyEventResult.ignored;

    if (event is KeyDownEvent) {
      _activationKeyDown = true;
      _setPressed(true);
      return KeyEventResult.handled;
    }

    if (event is KeyUpEvent) {
      if (!_activationKeyDown) return KeyEventResult.handled;
      _activationKeyDown = false;
      _setPressed(false);
      _handleTap();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final effects = context.effects;
    final animations = context.animations;
    final reducedMotion =
        animations.reducedMotion || MediaQuery.disableAnimationsOf(context);
    final minTarget = OiA11y.minTouchTarget(context);
    final style = _effectiveStyle(effects);

    final effectiveCursor =
        widget.cursor ??
        (widget.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic);

    final transition = reducedMotion ? Duration.zero : effects.stateTransition;
    final shape = widget.clipBorderRadius;

    // ── Fill, state overlay and focus ring ───────────────────────────────────
    // Every layer is always in the tree, so a state change only repaints: the
    // child keeps its element (and any state below it) across hover, press,
    // focus and drag.
    // ignore: omit_local_variable_types
    Widget content = widget.child;

    final overlayColor = _overlayColor(style);
    final showOverlay = overlayColor.a > 0;
    final behind = effects.stateLayerBehindContent;

    if (behind) {
      // The wash as a second background, over the fill and under the child.
      final child = content;
      content = TweenAnimationBuilder<Color?>(
        tween: ColorTween(
          end: showOverlay ? overlayColor : overlayColor.withValues(alpha: 0),
        ),
        duration: transition,
        curve: effects.stateTransitionCurve,
        builder: (context, color, _) => DecoratedBox(
          decoration: BoxDecoration(color: color, borderRadius: shape),
          child: child,
        ),
      );
    }

    if (_paintsFill) {
      content = AnimatedContainer(
        duration: transition,
        curve: effects.stateTransitionCurve,
        decoration: BoxDecoration(color: _fill, borderRadius: shape),
        child: content,
      );
    }

    Widget overlay = IgnorePointer(
      child: AnimatedOpacity(
        opacity: showOverlay && !behind ? 1.0 : 0.0,
        duration: reducedMotion ? Duration.zero : animations.fast,
        child: ColoredBox(
          color: showOverlay ? overlayColor : effects.hover.backgroundOverlay,
        ),
      ),
    );
    if (shape != null) {
      overlay = ClipRRect(borderRadius: shape, child: overlay);
    }

    // Focus ring — shown only while keyboard navigation is active, so a click
    // never leaves a ring behind; reappears on the next keyboard event.
    final ring = effects.focusRing.enforced;
    final showRing =
        _isFocused &&
        widget.focusable &&
        widget.enabled &&
        _highlightMode == FocusHighlightMode.traditional;
    final outset = ring.offset > 0 ? ring.offset + ring.width : 0.0;
    content = Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        content,
        Positioned.fill(child: overlay),
        Positioned(
          left: -outset,
          top: -outset,
          right: -outset,
          bottom: -outset,
          child: showRing
              ? IgnorePointer(
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      border: Border.all(color: ring.color, width: ring.width),
                      borderRadius: _grow(shape ?? ring.borderRadius, outset),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );

    // Halo / glow behind the content, and the shadows of a lift.
    final halo = style.halo;
    final hasHalo =
        halo != OiHaloStyle.none &&
        (halo.color.a > 0 || halo.spread > 0 || halo.blur > 0);
    content = DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: hasHalo ? [halo.toBoxShadow()] : null,
      ),
      child: content,
    );
    final lift = widget.hoverShadows;
    if (lift != null) {
      final child = content;
      content = TweenAnimationBuilder<double>(
        tween: Tween(end: _hoverLook ? 1 : 0),
        duration: transition,
        curve: effects.stateTransitionCurve,
        builder: (context, t, _) => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: shape,
            boxShadow: BoxShadow.lerpList(_none(lift), lift, t),
          ),
          child: child,
        ),
      );
    }

    // Scale for pressed, hovered and dragging states, and the rise of a lift.
    final transform = reducedMotion
        ? Duration.zero
        : effects.transformTransition ?? effects.stateTransition;
    content = AnimatedScale(
      scale: _scale(style),
      duration: transform,
      curve: effects.stateTransitionCurve,
      child: content,
    );
    if (widget.hoverOffset != null) {
      final child = content;
      content = TweenAnimationBuilder<Offset>(
        tween: Tween(end: _hoverLook ? widget.hoverOffset! : Offset.zero),
        duration: transform,
        curve: effects.stateTransitionCurve,
        builder: (context, offset, _) =>
            Transform.translate(offset: offset, child: child),
      );
    }

    // Reduced opacity when disabled.
    content = Opacity(
      opacity: widget.enabled ? 1 : effects.disabled.opacity ?? 0.4,
      child: content,
    );

    // Enforce minimum touch target. Always rendered (even when minTarget is
    // zero) so the widget-tree structure stays stable across input-modality
    // changes (pointer ↔ touch). With minTarget == 0, OiTouchTarget.custom
    // behaves as a no-op pass-through.
    content = OiTouchTarget.custom(minSize: minTarget, child: content);

    // Gesture detection.
    content = GestureDetector(
      onTap: widget.onTap != null ? _handleTap : null,
      onDoubleTap: widget.onDoubleTap != null ? _handleDoubleTap : null,
      onLongPress: widget.onLongPress != null ? _handleLongPress : null,
      // Only register tap down/up/cancel when onTap is set. When onTap is null,
      // registering these would create a competing TapGestureRecognizer that
      // prevents DoubleTapGestureRecognizer from firing.
      onTapDown: widget.onTap != null ? _handleTapDown : null,
      onTapUp: widget.onTap != null ? _handleTapUp : null,
      onTapCancel: widget.onTap != null ? _handleTapCancel : null,
      behavior: HitTestBehavior.opaque,
      child: content,
    );

    // Hover region. Always rendered to keep the widget-tree structure stable
    // across input-modality changes (pointer ↔ touch). MouseRegion callbacks
    // only fire for mouse/trackpad/stylus pointer events, so they are silent
    // no-ops on touch devices. Removing this widget conditionally (based on
    // minTarget) would move the GestureDetector within the element tree mid-
    // gesture, resetting in-flight DoubleTapGestureRecognisers.
    content = MouseRegion(
      cursor: effectiveCursor,
      onEnter: (_) {
        if (widget.enabled) {
          _setHovered(true);
          widget.onHover?.call(true);
        }
      },
      onExit: (_) {
        _setHovered(false);
        widget.onHover?.call(false);
      },
      child: content,
    );

    // Keyboard focus.
    content = Focus(
      canRequestFocus: widget.focusable && widget.enabled,
      onFocusChange: (focused) {
        if (!focused) _activationKeyDown = false;
        _setFocused(focused);
        widget.onFocusChange?.call(focused);
      },
      onKeyEvent: _handleKeyEvent,
      child: content,
    );

    // Semantics label.
    if (widget.semanticLabel != null) {
      content = Semantics(
        label: widget.semanticLabel,
        button: true,
        enabled: widget.enabled,
        child: content,
      );
    }

    // Animated wrapper for smooth state transitions.
    return AnimatedOpacity(
      opacity: 1,
      duration: reducedMotion ? Duration.zero : animations.fast,
      child: content,
    );
  }
}
