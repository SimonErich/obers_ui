import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/components/display/oi_card.dart';
import 'package:obers_ui/src/components/display/oi_field_display.dart';
import 'package:obers_ui/src/foundation/oi_responsive.dart';
import 'package:obers_ui/src/foundation/theme/oi_text_theme.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme.dart';
import 'package:obers_ui/src/primitives/clipboard/oi_copyable.dart';
import 'package:obers_ui/src/primitives/display/oi_label.dart';
import 'package:obers_ui/src/primitives/interaction/oi_tappable.dart';
import 'package:obers_ui/src/primitives/layout/oi_column.dart';
import 'package:obers_ui/src/primitives/layout/oi_row.dart';

/// Lightweight label-value pair for read-only data display.
///
/// Simpler alternative to [OiFieldDisplay.pair] when you don't need
/// type-based formatting. Just shows a label and a value as strings.
///
/// ```dart
/// const OiKeyValue(label: 'Name', value: 'John Doe')
/// const OiKeyValue(label: 'Email', value: null, emptyText: 'Not provided')
/// ```
///
/// {@category Components}
class OiKeyValue extends StatelessWidget {
  /// Creates an [OiKeyValue].
  const OiKeyValue({
    required this.label,
    required this.value,
    this.direction,
    this.labelWidth,
    this.leading,
    this.trailing,
    this.valueWidget,
    this.labelWidget,
    this.valueAtEnd = false,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.valueMaxWidthFraction = .5,
    this.padding,
    this.emptyText = '---',
    this.copyable = false,
    this.onTap,
    this.dense = false,
    this.semanticLabel,
    super.key,
  });

  /// The field label.
  final String label;

  /// The field value as a string. If null or empty, [emptyText] is shown.
  final String? value;

  /// Layout direction. Defaults to horizontal on expanded+, vertical on
  /// compact.
  final Axis? direction;

  /// Fixed width for the label column (horizontal direction only).
  final double? labelWidth;

  /// Leading widget before the label (e.g., icon).
  final Widget? leading;

  /// Trailing widget after the value (e.g., action button, badge).
  final Widget? trailing;

  /// Custom widget to render instead of a text value.
  /// When provided, [value] is ignored for display (but still used for copy).
  final Widget? valueWidget;

  /// Custom label content, for example a title with a tax explanation below it.
  final Widget? labelWidget;

  /// Gives the label the remaining width and aligns the value to the trailing
  /// edge. Useful for totals and compact summaries with varying label lengths.
  final bool valueAtEnd;

  /// Vertical alignment of a horizontal label and value.
  final CrossAxisAlignment crossAxisAlignment;

  /// Maximum horizontal space occupied by a trailing value.
  final double valueMaxWidthFraction;

  /// Overrides the normal row padding.
  final EdgeInsetsGeometry? padding;

  /// Placeholder when [value] is null or empty.
  final String emptyText;

  /// Whether the value can be tapped to copy to clipboard.
  final bool copyable;

  /// Makes the entire row tappable.
  final VoidCallback? onTap;

  /// Reduced vertical padding.
  final bool dense;

  /// Accessibility label.
  final String? semanticLabel;

  /// Group multiple [OiKeyValue] rows into a visual section.
  ///
  /// Adds dividers between rows and optional title/card wrapper.
  static Widget group({
    required List<OiKeyValue> children,
    String? title,
    bool dividers = true,
    bool wrapInCard = false,
    Axis? direction,
    double? labelWidth,
    Key? key,
  }) {
    return _OiKeyValueGroup(
      title: title,
      dividers: dividers,
      wrapInCard: wrapInCard,
      direction: direction,
      labelWidth: labelWidth,
      key: key,
      children: children,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final breakpoint = context.breakpoint;

    final effectiveDirection =
        direction ??
        (breakpoint.compareTo(OiBreakpoint.compact) <= 0
            ? Axis.vertical
            : Axis.horizontal);

    final hasValue = value != null && value!.isNotEmpty;
    final displayValue = hasValue ? value! : emptyText;
    final fieldTheme = context.components.fieldDisplay;

    Widget valueContent;
    if (valueWidget != null) {
      valueContent = valueWidget!;
    } else if (copyable && hasValue) {
      valueContent = OiCopyable(
        value: value!,
        child: OiLabel.body(
          displayValue,
          color: fieldTheme?.valueStyle?.color ?? colors.text,
          style: fieldTheme?.valueStyle,
        ),
      );
    } else {
      valueContent = OiLabel.body(
        displayValue,
        color: hasValue
            ? (fieldTheme?.valueStyle?.color ?? colors.text)
            : (fieldTheme?.emptyStyle?.color ?? colors.textMuted),
        style: hasValue ? fieldTheme?.valueStyle : fieldTheme?.emptyStyle,
      );
    }

    final labelContent = SizedBox(
      width: effectiveDirection == Axis.horizontal ? labelWidth : null,
      child:
          labelWidget ??
          OiLabel.variant(
            label,
            variant: OiLabelVariant.small,
            color: fieldTheme?.labelStyle?.color ?? colors.textSubtle,
            style: fieldTheme?.labelStyle,
          ),
    );

    final paddingVertical = dense ? spacing.xs / 2 : spacing.xs;

    Widget content;
    if (effectiveDirection == Axis.horizontal) {
      content = Padding(
        padding: padding ?? EdgeInsets.symmetric(vertical: paddingVertical),
        child: LayoutBuilder(
          builder: (context, constraints) => OiRow(
            breakpoint: breakpoint,
            gap: OiResponsive<double>(spacing.sm),
            crossAxisAlignment: crossAxisAlignment,
            children: [
              ?leading,
              if (valueAtEnd) ...[
                Expanded(child: labelContent),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth.isFinite
                        ? constraints.maxWidth * valueMaxWidthFraction
                        : double.infinity,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.topEnd,
                    widthFactor: 1,
                    child: valueContent,
                  ),
                ),
              ] else ...[
                labelContent,
                Expanded(child: valueContent),
              ],
              ?trailing,
            ],
          ),
        ),
      );
    } else {
      content = Padding(
        padding: padding ?? EdgeInsets.symmetric(vertical: paddingVertical),
        child: OiColumn(
          breakpoint: breakpoint,
          gap: OiResponsive<double>(spacing.xs / 2),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (leading != null)
              OiRow(
                breakpoint: breakpoint,
                gap: OiResponsive<double>(spacing.xs),
                children: [leading!, labelContent],
              )
            else
              labelContent,
            valueContent,
            ?trailing,
          ],
        ),
      );
    }

    if (onTap != null) {
      // The label goes on a Semantics wrapper, not on the tappable: a
      // tappable's semanticLabel replaces everything its child announces,
      // which would hide a control passed as trailing.
      content = Semantics(
        label: semanticLabel ?? '$label: $displayValue',
        child: OiTappable(onTap: onTap, child: content),
      );
    } else if (semanticLabel != null) {
      content = Semantics(label: semanticLabel, child: content);
    }

    return content;
  }
}

class _OiKeyValueGroup extends StatelessWidget {
  const _OiKeyValueGroup({
    required this.children,
    this.title,
    this.dividers = true,
    this.wrapInCard = false,
    this.direction,
    this.labelWidth,
    super.key,
  });

  final List<OiKeyValue> children;
  final String? title;
  final bool dividers;
  final bool wrapInCard;
  final Axis? direction;
  final double? labelWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final breakpoint = context.breakpoint;

    final items = <Widget>[];

    if (title != null) {
      items.add(
        Padding(
          padding: EdgeInsets.only(bottom: spacing.sm),
          child: OiLabel.bodyStrong(title!),
        ),
      );
    }

    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      items.add(
        OiKeyValue(
          label: child.label,
          value: child.value,
          direction: direction ?? child.direction,
          labelWidth: labelWidth ?? child.labelWidth,
          leading: child.leading,
          trailing: child.trailing,
          valueWidget: child.valueWidget,
          labelWidget: child.labelWidget,
          valueAtEnd: child.valueAtEnd,
          crossAxisAlignment: child.crossAxisAlignment,
          valueMaxWidthFraction: child.valueMaxWidthFraction,
          padding: child.padding,
          emptyText: child.emptyText,
          copyable: child.copyable,
          onTap: child.onTap,
          dense: child.dense,
          semanticLabel: child.semanticLabel,
        ),
      );

      if (dividers && i < children.length - 1) {
        items.add(Container(height: 1, color: colors.borderSubtle));
      }
    }

    Widget result = OiColumn(
      breakpoint: breakpoint,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items,
    );

    if (wrapInCard) {
      result = OiCard.flat(child: result);
    }

    return result;
  }
}
