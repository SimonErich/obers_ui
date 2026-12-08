import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/foundation/oi_icons.dart';
import 'package:obers_ui/src/foundation/theme/oi_decoration_theme.dart';
import 'package:obers_ui/src/foundation/theme/oi_effects_theme.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme.dart';
import 'package:obers_ui/src/primitives/display/oi_icon.dart';
import 'package:obers_ui/src/primitives/display/oi_surface.dart';
import 'package:obers_ui/src/primitives/interaction/oi_tappable.dart';

// Chevron icon codepoint from Material Icons (expand_more).
const IconData _kChevronIcon = OiIcons.chevronDown;

// Key for the horizontal separator between body and footer.
const _kCardDividerKey = Key('_oi_card_divider');

/// The corner position of a `statusBadge` on an [OiCard].
///
/// {@category Components}
enum OiBadgePosition {
  /// Top-right corner (default).
  topRight,

  /// Top-left corner.
  topLeft,

  /// Bottom-right corner.
  bottomRight,

  /// Bottom-left corner.
  bottomLeft,
}

/// Internal discriminator for [OiCard] factory constructors.
enum _OiCardKind { elevated, flat, outlined, interactive, compact }

/// A themed card container with optional header, footer, collapsible body,
/// and tap interaction.
///
/// [OiCard] composes [OiSurface] and optionally [OiTappable] to produce a
/// styled card that supports title/subtitle/leading/trailing header slots, a
/// footer separated by a horizontal line, and an animated collapsible body.
///
/// Use the named factory constructors for common visual presets:
/// - [OiCard.flat] — no shadow.
/// - [OiCard.outlined] — border only, no shadow.
/// - [OiCard.interactive] — always shows hover/focus effects via [OiTappable].
/// - [OiCard.compact] — reduced internal padding (`EdgeInsets.all(8)`).
///
/// {@category Components}
class OiCard extends StatefulWidget {
  /// Creates an elevated [OiCard] with optional header, footer, and tap support.
  ///
  /// [label] is required when [onTap] is provided.
  const OiCard({
    required this.child,
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.footer,
    this.onTap,
    this.label,
    this.collapsible = false,
    this.collapseLeading = false,
    this.defaultCollapsed = false,
    this.collapsed,
    this.onCollapsedChanged,
    this.padding,
    this.headerGap = 0,
    this.border,
    this.gradient,
    this.color,
    this.halo,
    this.statusBadge,
    this.statusBadgePosition = OiBadgePosition.topRight,
    super.key,
  }) : assert(
         onTap == null || label != null,
         'label is required when onTap is provided',
       ),
       _kind = _OiCardKind.elevated;

  // Private constructor used by factory constructors to set the kind.
  const OiCard._({
    required this.child,
    required _OiCardKind kind,
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.footer,
    this.onTap,
    this.label,
    this.collapsible = false,
    this.collapseLeading = false,
    this.defaultCollapsed = false,
    this.collapsed,
    this.onCollapsedChanged,
    this.padding,
    this.headerGap = 0,
    this.border,
    this.gradient,
    this.color,
    this.halo,
    this.statusBadge,
    this.statusBadgePosition = OiBadgePosition.topRight,
    super.key,
  }) : assert(
         onTap == null || label != null,
         'label is required when onTap is provided',
       ),
       _kind = kind;

  /// Creates a flat [OiCard] with no shadow.
  factory OiCard.flat({
    required Widget child,
    Widget? title,
    Widget? subtitle,
    Widget? leading,
    Widget? trailing,
    Widget? footer,
    VoidCallback? onTap,
    String? label,
    bool collapsible = false,
    bool collapseLeading = false,
    bool defaultCollapsed = false,
    bool? collapsed,
    ValueChanged<bool>? onCollapsedChanged,
    EdgeInsetsGeometry? padding,
    double headerGap = 0,
    OiBorderStyle? border,
    OiGradientStyle? gradient,
    Color? color,
    OiHaloStyle? halo,
    Widget? statusBadge,
    OiBadgePosition statusBadgePosition = OiBadgePosition.topRight,
    Key? key,
  }) {
    return OiCard._(
      kind: _OiCardKind.flat,
      title: title,
      subtitle: subtitle,
      leading: leading,
      trailing: trailing,
      footer: footer,
      onTap: onTap,
      label: label,
      collapsible: collapsible,
      collapseLeading: collapseLeading,
      defaultCollapsed: defaultCollapsed,
      collapsed: collapsed,
      onCollapsedChanged: onCollapsedChanged,
      padding: padding,
      headerGap: headerGap,
      border: border,
      gradient: gradient,
      color: color,
      halo: halo,
      statusBadge: statusBadge,
      statusBadgePosition: statusBadgePosition,
      key: key,
      child: child,
    );
  }

  /// Creates an outlined [OiCard] with a border and no shadow.
  ///
  /// When [border] is null, uses [OiDecorationTheme.defaultBorder].
  factory OiCard.outlined({
    required Widget child,
    Widget? title,
    Widget? subtitle,
    Widget? leading,
    Widget? trailing,
    Widget? footer,
    VoidCallback? onTap,
    String? label,
    bool collapsible = false,
    bool collapseLeading = false,
    bool defaultCollapsed = false,
    bool? collapsed,
    ValueChanged<bool>? onCollapsedChanged,
    EdgeInsetsGeometry? padding,
    double headerGap = 0,
    OiBorderStyle? border,
    OiGradientStyle? gradient,
    Color? color,
    OiHaloStyle? halo,
    Widget? statusBadge,
    OiBadgePosition statusBadgePosition = OiBadgePosition.topRight,
    Key? key,
  }) {
    return OiCard._(
      kind: _OiCardKind.outlined,
      title: title,
      subtitle: subtitle,
      leading: leading,
      trailing: trailing,
      footer: footer,
      onTap: onTap,
      label: label,
      collapsible: collapsible,
      collapseLeading: collapseLeading,
      defaultCollapsed: defaultCollapsed,
      collapsed: collapsed,
      onCollapsedChanged: onCollapsedChanged,
      padding: padding,
      headerGap: headerGap,
      border: border,
      gradient: gradient,
      color: color,
      halo: halo,
      statusBadge: statusBadge,
      statusBadgePosition: statusBadgePosition,
      key: key,
      child: child,
    );
  }

  /// Creates an interactive [OiCard] that always shows hover/focus effects.
  ///
  /// [label] is required for accessibility.
  factory OiCard.interactive({
    required Widget child,
    required String label,
    Widget? title,
    Widget? subtitle,
    Widget? leading,
    Widget? trailing,
    Widget? footer,
    VoidCallback? onTap,
    bool collapsible = false,
    bool collapseLeading = false,
    bool defaultCollapsed = false,
    bool? collapsed,
    ValueChanged<bool>? onCollapsedChanged,
    EdgeInsetsGeometry? padding,
    double headerGap = 0,
    OiBorderStyle? border,
    OiGradientStyle? gradient,
    Color? color,
    OiHaloStyle? halo,
    Widget? statusBadge,
    OiBadgePosition statusBadgePosition = OiBadgePosition.topRight,
    Key? key,
  }) {
    return OiCard._(
      kind: _OiCardKind.interactive,
      label: label,
      title: title,
      subtitle: subtitle,
      leading: leading,
      trailing: trailing,
      footer: footer,
      onTap: onTap,
      collapsible: collapsible,
      collapseLeading: collapseLeading,
      defaultCollapsed: defaultCollapsed,
      collapsed: collapsed,
      onCollapsedChanged: onCollapsedChanged,
      padding: padding,
      headerGap: headerGap,
      border: border,
      gradient: gradient,
      color: color,
      halo: halo,
      statusBadge: statusBadge,
      statusBadgePosition: statusBadgePosition,
      key: key,
      child: child,
    );
  }

  /// Creates a compact [OiCard] with reduced padding (`EdgeInsets.all(8)`).
  factory OiCard.compact({
    required Widget child,
    Widget? title,
    Widget? subtitle,
    Widget? leading,
    Widget? trailing,
    Widget? footer,
    VoidCallback? onTap,
    String? label,
    bool collapsible = false,
    bool collapseLeading = false,
    bool defaultCollapsed = false,
    bool? collapsed,
    ValueChanged<bool>? onCollapsedChanged,
    EdgeInsetsGeometry? padding,
    double headerGap = 0,
    OiBorderStyle? border,
    OiGradientStyle? gradient,
    Color? color,
    OiHaloStyle? halo,
    Widget? statusBadge,
    OiBadgePosition statusBadgePosition = OiBadgePosition.topRight,
    Key? key,
  }) {
    return OiCard._(
      kind: _OiCardKind.compact,
      title: title,
      subtitle: subtitle,
      leading: leading,
      trailing: trailing,
      footer: footer,
      onTap: onTap,
      label: label,
      collapsible: collapsible,
      collapseLeading: collapseLeading,
      defaultCollapsed: defaultCollapsed,
      collapsed: collapsed,
      onCollapsedChanged: onCollapsedChanged,
      padding: padding,
      headerGap: headerGap,
      border: border,
      gradient: gradient,
      color: color,
      halo: halo,
      statusBadge: statusBadge,
      statusBadgePosition: statusBadgePosition,
      key: key,
      child: child,
    );
  }

  /// The primary content rendered inside the card body.
  final Widget child;

  /// Optional title rendered in the card header.
  final Widget? title;

  /// Optional subtitle rendered below [title] in the card header.
  final Widget? subtitle;

  /// Optional widget rendered to the left of [title] in the header.
  final Widget? leading;

  /// Optional widget rendered to the right of [title] in the header.
  final Widget? trailing;

  /// Optional widget rendered below the body, separated by a horizontal line.
  final Widget? footer;

  /// Callback fired when the card is tapped. Requires [label].
  final VoidCallback? onTap;

  /// Accessibility label announced by screen readers. Required when [onTap]
  /// is provided.
  final String? label;

  /// When true, the card body and footer can be collapsed/expanded via a
  /// chevron in the header.
  final bool collapsible;

  /// Places the disclosure before the title, pointing right while collapsed.
  final bool collapseLeading;

  /// When true and [collapsible] is true, the card starts collapsed.
  final bool defaultCollapsed;

  /// Controlled collapsed state; null lets the card own its expansion state.
  final bool? collapsed;

  /// Reports a user-requested collapsed state, for controlled presentations.
  final ValueChanged<bool>? onCollapsedChanged;

  /// Padding inside the card surface. Defaults to `EdgeInsets.all(16)` for
  /// most variants and `EdgeInsets.all(8)` for [OiCard.compact].
  final EdgeInsetsGeometry? padding;

  /// Space between the header and body, without adding a gap to headerless cards.
  final double headerGap;

  /// Explicit border override. When null, [OiCard.outlined] and
  /// [OiCard.interactive] fall back to [OiDecorationTheme.defaultBorder].
  final OiBorderStyle? border;

  /// Optional background gradient. Overrides the surface fill colour.
  final OiGradientStyle? gradient;

  /// Fill override, for example a soft highlight on the one card a page
  /// leads with. Null uses the theme's card background.
  final Color? color;

  /// Optional halo/glow effect rendered around the card.
  final OiHaloStyle? halo;

  /// Optional badge widget overlaid on the card at [statusBadgePosition].
  final Widget? statusBadge;

  /// Corner position of the [statusBadge]. Defaults to [OiBadgePosition.topRight].
  final OiBadgePosition statusBadgePosition;

  final _OiCardKind _kind;

  @override
  State<OiCard> createState() => _OiCardState();
}

class _OiCardState extends State<OiCard> with SingleTickerProviderStateMixin {
  late bool _collapsed;
  late AnimationController _controller;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _collapsed =
        widget.collapsible && (widget.collapsed ?? widget.defaultCollapsed);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: _collapsed ? 0.0 : 1.0,
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void didUpdateWidget(OiCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.collapsible && !widget.collapsible) {
      _controller.value = 1.0;
    } else if (widget.collapsible &&
        widget.collapsed != null &&
        widget.collapsed != _collapsed) {
      _collapsed = widget.collapsed!;
      _animateExpansion();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleCollapsed() {
    final next = !_collapsed;
    widget.onCollapsedChanged?.call(next);
    if (widget.collapsed != null) return;
    setState(() => _collapsed = next);
    _animateExpansion();
  }

  void _animateExpansion() {
    final reducedMotion =
        context.animations.reducedMotion ||
        MediaQuery.disableAnimationsOf(context);
    if (reducedMotion) {
      _controller.value = _collapsed ? 0.0 : 1.0;
    } else if (_collapsed) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ct = context.components.card;

    OiBorderStyle? effectiveBorder;
    List<BoxShadow>? shadow;

    // Build a border style from theme borderColor/borderWidth if set.
    OiBorderStyle? themeBorder;
    if (ct?.borderColor != null) {
      themeBorder = OiBorderStyle(
        lineStyle: OiBorderLineStyle.solid,
        color: ct!.borderColor!,
        width: ct.borderWidth ?? 1.0,
      );
    }

    final defaultElevatedShadow = [
      BoxShadow(
        color: colors.overlay.withValues(alpha: 0.08),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
      BoxShadow(
        color: colors.overlay.withValues(alpha: 0.04),
        blurRadius: 2,
        offset: const Offset(0, 1),
      ),
    ];

    switch (widget._kind) {
      case _OiCardKind.elevated:
        shadow =
            ct?.shadow ??
            (ct?.elevation == null
                ? defaultElevatedShadow
                : [
                    BoxShadow(
                      color: colors.overlay.withValues(alpha: .12),
                      blurRadius: ct!.elevation! * 2,
                      offset: Offset(0, ct.elevation! / 2),
                    ),
                  ]);
        effectiveBorder = widget.border ?? themeBorder;
      case _OiCardKind.flat:
        effectiveBorder = widget.border ?? themeBorder;
      case _OiCardKind.outlined:
        effectiveBorder =
            widget.border ?? themeBorder ?? context.decoration.defaultBorder;
      case _OiCardKind.interactive:
        effectiveBorder =
            widget.border ?? themeBorder ?? context.decoration.defaultBorder;
      case _OiCardKind.compact:
        shadow =
            ct?.shadow ??
            (ct?.elevation == null
                ? defaultElevatedShadow
                : [
                    BoxShadow(
                      color: colors.overlay.withValues(alpha: .12),
                      blurRadius: ct!.elevation! * 2,
                      offset: Offset(0, ct.elevation! / 2),
                    ),
                  ]);
        effectiveBorder = widget.border ?? themeBorder;
    }

    final effectivePadding =
        widget.padding ??
        ct?.padding ??
        (widget._kind == _OiCardKind.compact
            ? const EdgeInsets.all(8)
            : const EdgeInsets.all(16));

    final hasHeader =
        widget.title != null ||
        widget.subtitle != null ||
        widget.leading != null ||
        widget.trailing != null ||
        widget.collapsible;

    final body = _buildBodyAndFooter(context);
    final bodyAndFooter = hasHeader && widget.headerGap > 0
        ? Padding(
            padding: EdgeInsets.only(top: widget.headerGap),
            child: body,
          )
        : body;

    Widget collapsibleContent;
    if (widget.collapsible) {
      collapsibleContent = SizeTransition(
        sizeFactor: _expandAnimation,
        alignment: Alignment.topCenter,
        child: ExcludeFocus(
          excluding: _collapsed,
          child: ExcludeSemantics(
            excluding: _collapsed,
            child: FadeTransition(
              opacity: _expandAnimation,
              child: bodyAndFooter,
            ),
          ),
        ),
      );
    } else {
      collapsibleContent = bodyAndFooter;
    }

    // A plain surface must forward its constraints. An unnecessary Column
    // makes a bounded table/scroll view receive infinite available height.
    final content = !hasHeader && widget.footer == null
        ? collapsibleContent
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasHeader) _buildHeader(context),
              collapsibleContent,
            ],
          );

    final surface = OiSurface(
      border: effectiveBorder,
      shadow: shadow,
      borderRadius: ct?.borderRadius ?? BorderRadius.circular(8),
      color: widget.color ?? ct?.backgroundColor,
      padding: effectivePadding,
      gradient: widget.gradient,
      halo: widget.halo,
      child: content,
    );

    final needsTappable =
        widget.onTap != null || widget._kind == _OiCardKind.interactive;
    Widget result;
    if (needsTappable) {
      // The label goes on a Semantics wrapper, not on the tappable: a
      // tappable's semanticLabel replaces everything its child announces,
      // which would hide the card content and its controls.
      result = Semantics(
        label: widget.label,
        child: OiTappable(
          onTap: widget.onTap,
          clipBorderRadius: ct?.borderRadius ?? BorderRadius.circular(8),
          child: surface,
        ),
      );
    } else {
      result = surface;
    }

    if (widget.statusBadge != null) {
      result = Stack(
        clipBehavior: Clip.none,
        children: [
          result,
          Positioned(
            top:
                widget.statusBadgePosition == OiBadgePosition.topRight ||
                    widget.statusBadgePosition == OiBadgePosition.topLeft
                ? -8
                : null,
            bottom:
                widget.statusBadgePosition == OiBadgePosition.bottomRight ||
                    widget.statusBadgePosition == OiBadgePosition.bottomLeft
                ? -8
                : null,
            right:
                widget.statusBadgePosition == OiBadgePosition.topRight ||
                    widget.statusBadgePosition == OiBadgePosition.bottomRight
                ? -8
                : null,
            left:
                widget.statusBadgePosition == OiBadgePosition.topLeft ||
                    widget.statusBadgePosition == OiBadgePosition.bottomLeft
                ? -8
                : null,
            child: widget.statusBadge!,
          ),
        ],
      );
    }

    return result;
  }

  Widget _buildHeader(BuildContext context) {
    final reducedMotion =
        context.animations.reducedMotion ||
        MediaQuery.disableAnimationsOf(context);
    final animationDuration = reducedMotion
        ? Duration.zero
        : context.animations.normal;
    final disclosure = OiTappable(
      onTap: _toggleCollapsed,
      semanticLabel:
          '${_collapsed ? 'Expand' : 'Collapse'} ${widget.label ?? 'card'}',
      child: AnimatedRotation(
        turns: widget.collapseLeading
            ? (_collapsed ? -.25 : 0)
            : (_collapsed ? 0 : .5),
        duration: animationDuration,
        child: OiIcon.raw(
          _kChevronIcon,
          size: widget.collapseLeading ? 14 : null,
        ),
      ),
    );
    return Row(
      crossAxisAlignment:
          context.components.card?.headerAlignment ?? CrossAxisAlignment.center,
      children: [
        if (widget.collapsible && widget.collapseLeading) ...[
          disclosure,
          const SizedBox(width: 12),
        ],
        if (widget.leading != null) widget.leading!,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.title != null) widget.title!,
              if (widget.subtitle != null) ...[
                if (widget.title != null)
                  SizedBox(height: context.components.card?.subtitleGap ?? 0),
                widget.subtitle!,
              ],
            ],
          ),
        ),
        if (widget.trailing != null) widget.trailing!,
        if (widget.collapsible && !widget.collapseLeading) disclosure,
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    return widget.child;
  }

  Widget _buildFooter(BuildContext context) {
    return widget.footer!;
  }

  Widget _buildBodyAndFooter(BuildContext context) {
    if (widget.footer == null) {
      return _buildBody(context);
    }
    final separatorColor = context.colors.border;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildBody(context),
        const SizedBox(height: 8),
        SizedBox(
          key: _kCardDividerKey,
          height: 1,
          child: ColoredBox(color: separatorColor),
        ),
        const SizedBox(height: 12),
        _buildFooter(context),
      ],
    );
  }
}
