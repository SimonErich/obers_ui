part of '../oi_button.dart';

extension _OiButtonStandardVariants on _OiButtonState {
  Widget _buildStandardButton(BuildContext context) {
    if (widget.variant == OiButtonVariant.ghost) {
      return _buildGhostButton(context);
    }

    final density = OiDensityScope.of(context);
    final bt = context.components.button;
    final height = bt?.height ?? _buttonHeight(density);
    final hPad = _hPadding(context);
    final foreground = _foregroundColor(context, widget.variant);
    final themeRadius = bt?.borderRadius;
    final effectiveRadius =
        widget.borderRadius ?? themeRadius ?? context.radius.sm;
    final decoration = _decoration(
      context,
      widget.variant,
      borderRadius: widget.borderRadius,
    );
    final variantStyle = _variantStyle(bt, widget.variant);
    final isActive = widget.enabled && !widget.loading;

    // The fill belongs to the tappable, so the theme's hover and pressed
    // colours replace the generic state wash; OiTappable also dims a disabled
    // button, so no second Opacity here.
    Widget button = OiTappable(
      onTap: isActive ? widget.onTap : null,
      enabled: isActive,
      semanticLabel: widget.semanticLabel ?? widget.label,
      clipBorderRadius: effectiveRadius,
      background: decoration.color,
      hoverBackground: variantStyle?.backgroundHover,
      activeBackground: variantStyle?.backgroundPressed,
      child: Container(
        height: height,
        padding: EdgeInsets.symmetric(horizontal: hPad),
        decoration: BoxDecoration(
          borderRadius: decoration.borderRadius,
          border: decoration.border,
        ),
        child: Center(
          widthFactor: 1,
          child: _buildContent(
            context,
            label: widget.label,
            icon: widget.icon,
            iconPosition: widget.iconPosition,
            foreground: foreground,
            loading: widget.loading,
          ),
        ),
      ),
    );

    if (bt?.minWidth != null) {
      button = ConstrainedBox(
        constraints: BoxConstraints(minWidth: bt!.minWidth!),
        child: button,
      );
    }
    if (widget.fullWidth) {
      button = SizedBox(width: double.infinity, child: button);
    } else {
      button = UnconstrainedBox(
        constrainedAxis: Axis.vertical,
        child: button,
      );
    }
    if (widget.tooltip != null) {
      return OiTooltip(
        label: widget.tooltip!,
        message: widget.tooltip!,
        child: button,
      );
    }
    return button;
  }

  Widget _buildGhostButton(BuildContext context) {
    final density = OiDensityScope.of(context);
    final bt = context.components.button;
    final height = bt?.height ?? _buttonHeight(density);
    final hPad = _hPadding(context);
    final foreground = _foregroundColor(context, widget.variant);
    final isActive = widget.enabled && !widget.loading;

    Widget content = Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Center(
        widthFactor: 1,
        child: _buildContent(
          context,
          label: widget.label,
          icon: widget.icon,
          iconPosition: widget.iconPosition,
          foreground: foreground,
          loading: widget.loading,
          bold: _highlighted,
        ),
      ),
    );

    if (!widget.enabled) {
      content = Opacity(opacity: 0.4, child: content);
    }

    content = GestureDetector(
      onTap: isActive ? widget.onTap : null,
      behavior: HitTestBehavior.opaque,
      child: content,
    );

    content = MouseRegion(
      cursor: isActive ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) {
        if (isActive) _setHighlighted(true);
      },
      onExit: (_) => _setHighlighted(false),
      child: content,
    );

    content = Focus(
      canRequestFocus: isActive,
      onFocusChange: _setHighlighted,
      child: content,
    );

    final semLabel = widget.semanticLabel ?? widget.label;
    if (semLabel != null) {
      content = Semantics(
        label: semLabel,
        button: true,
        enabled: widget.enabled,
        child: content,
      );
    }

    var button = content;

    if (bt?.minWidth != null) {
      button = ConstrainedBox(
        constraints: BoxConstraints(minWidth: bt!.minWidth!),
        child: button,
      );
    }
    if (widget.fullWidth) {
      button = SizedBox(width: double.infinity, child: button);
    } else {
      button = UnconstrainedBox(
        constrainedAxis: Axis.vertical,
        child: button,
      );
    }
    if (widget.tooltip != null) {
      return OiTooltip(
        label: widget.tooltip!,
        message: widget.tooltip!,
        child: button,
      );
    }
    return button;
  }

  Widget _buildIconButton(BuildContext context) {
    final density = OiDensityScope.of(context);
    final height = context.components.button?.height ?? _buttonHeight(density);
    final foreground = _foregroundColor(context, widget.variant);
    final highlightColor = context.colors.primary.base;
    final isActive = widget.enabled && !widget.loading;
    final iconSize = _iconSize();
    final highlightedSize = iconSize + 2;

    Widget content = SizedBox(
      width: height,
      height: height,
      child: Center(
        child: Icon(
          widget.icon,
          size: _highlighted ? highlightedSize : iconSize,
          color: _highlighted ? highlightColor : foreground,
        ),
      ),
    );

    if (!widget.enabled) {
      content = Opacity(opacity: 0.4, child: content);
    }

    content = GestureDetector(
      onTap: isActive ? widget.onTap : null,
      behavior: HitTestBehavior.opaque,
      child: content,
    );

    content = MouseRegion(
      cursor: isActive ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) {
        if (isActive) _setHighlighted(true);
      },
      onExit: (_) => _setHighlighted(false),
      child: content,
    );

    content = Focus(
      canRequestFocus: isActive,
      onFocusChange: _setHighlighted,
      child: content,
    );

    final semLabel = widget.semanticLabel ?? widget.label;
    if (semLabel != null) {
      content = Semantics(
        label: semLabel,
        button: true,
        enabled: widget.enabled,
        child: content,
      );
    }

    return content;
  }
}
