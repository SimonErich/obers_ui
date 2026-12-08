import 'package:flutter/widgets.dart';
import 'package:obers_ui/src/foundation/theme/component_themes/oi_otp_theme_data.dart';

/// Theme data for text-input components.
///
/// All fields are nullable; a `null` value instructs the component to use
/// its built-in defaults.
///
/// {@category Foundation}
@immutable
class OiTextInputThemeData {
  /// Creates an [OiTextInputThemeData].
  const OiTextInputThemeData({
    this.borderRadius,
    this.contentPadding,
    this.borderColor,
    this.focusBorderColor,
    this.hoverBorderColor,
    this.borderWidth,
    this.hoverBorderWidth,
    this.focusBorderWidth,
    this.validationErrorColor,
    this.errorAnimationDuration,
    this.otp,
    this.height,
    this.placeholderColor,
    this.backgroundColor,
    this.focusBackgroundColor,
    this.disabledBackgroundColor,
  });

  /// The corner radius applied to the input field border.
  final BorderRadius? borderRadius;

  /// The padding between the border and the input text.
  final EdgeInsets? contentPadding;

  /// The color of the input border in its default (unfocused) state.
  final Color? borderColor;

  /// The color of the input border when the field has keyboard focus.
  final Color? focusBorderColor;

  /// The color of the input border while the pointer is over the field;
  /// [borderColor] when null.
  final Color? hoverBorderColor;

  /// The width of the border at rest; the decoration theme's when null.
  final double? borderWidth;

  /// The width of the border while the pointer is over the field;
  /// [borderWidth] when null.
  final double? hoverBorderWidth;

  /// The width of the border while the field has focus; the decoration
  /// theme's focus border width when null.
  final double? focusBorderWidth;

  /// Border color when validation fails.
  ///
  /// Defaults to `colorScheme.error.base` when null.
  final Color? validationErrorColor;

  /// Animation duration for error text appearance.
  final Duration? errorAnimationDuration;

  /// OTP-specific sub-theme for digit box dimensions and styling.
  final OiOtpThemeData? otp;

  /// Override input field height.
  final double? height;

  /// Color for placeholder / hint text.
  final Color? placeholderColor;

  /// Background color of the input field.
  final Color? backgroundColor;

  /// Background color when the input has keyboard focus.
  final Color? focusBackgroundColor;

  /// Background color when the input is disabled.
  final Color? disabledBackgroundColor;

  /// Creates a copy with optionally overridden values.
  OiTextInputThemeData copyWith({
    BorderRadius? borderRadius,
    EdgeInsets? contentPadding,
    Color? borderColor,
    Color? focusBorderColor,
    Color? hoverBorderColor,
    double? borderWidth,
    double? hoverBorderWidth,
    double? focusBorderWidth,
    Color? validationErrorColor,
    Duration? errorAnimationDuration,
    OiOtpThemeData? otp,
    double? height,
    Color? placeholderColor,
    Color? backgroundColor,
    Color? focusBackgroundColor,
    Color? disabledBackgroundColor,
  }) {
    return OiTextInputThemeData(
      borderRadius: borderRadius ?? this.borderRadius,
      contentPadding: contentPadding ?? this.contentPadding,
      borderColor: borderColor ?? this.borderColor,
      focusBorderColor: focusBorderColor ?? this.focusBorderColor,
      hoverBorderColor: hoverBorderColor ?? this.hoverBorderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      hoverBorderWidth: hoverBorderWidth ?? this.hoverBorderWidth,
      focusBorderWidth: focusBorderWidth ?? this.focusBorderWidth,
      validationErrorColor: validationErrorColor ?? this.validationErrorColor,
      errorAnimationDuration:
          errorAnimationDuration ?? this.errorAnimationDuration,
      otp: otp ?? this.otp,
      height: height ?? this.height,
      placeholderColor: placeholderColor ?? this.placeholderColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      focusBackgroundColor: focusBackgroundColor ?? this.focusBackgroundColor,
      disabledBackgroundColor:
          disabledBackgroundColor ?? this.disabledBackgroundColor,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OiTextInputThemeData &&
        other.borderRadius == borderRadius &&
        other.contentPadding == contentPadding &&
        other.borderColor == borderColor &&
        other.focusBorderColor == focusBorderColor &&
        other.hoverBorderColor == hoverBorderColor &&
        other.borderWidth == borderWidth &&
        other.hoverBorderWidth == hoverBorderWidth &&
        other.focusBorderWidth == focusBorderWidth &&
        other.validationErrorColor == validationErrorColor &&
        other.errorAnimationDuration == errorAnimationDuration &&
        other.otp == otp &&
        other.height == height &&
        other.placeholderColor == placeholderColor &&
        other.backgroundColor == backgroundColor &&
        other.focusBackgroundColor == focusBackgroundColor &&
        other.disabledBackgroundColor == disabledBackgroundColor;
  }

  @override
  int get hashCode => Object.hashAll([
    borderRadius,
    contentPadding,
    borderColor,
    focusBorderColor,
    hoverBorderColor,
    borderWidth,
    hoverBorderWidth,
    focusBorderWidth,
    validationErrorColor,
    errorAnimationDuration,
    otp,
    height,
    placeholderColor,
    backgroundColor,
    focusBackgroundColor,
    disabledBackgroundColor,
  ]);
}
