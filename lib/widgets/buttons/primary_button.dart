import 'package:flutter/material.dart';
import 'package:qrpay/utils/custom_color.dart';

import '../../utils/dimensions.dart';
import '../text_labels/title_heading3_widget.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.borderColor,
    this.borderWidth = 0,
    this.height,
    this.buttonColor,
    this.buttonTextColor = Colors.white,
    this.shape,
    this.icon,
    this.fontSize,
    this.fontWeight,
    this.disable = false,
  });
  final String title;
  final VoidCallback onPressed;
  final Color? borderColor;
  final double borderWidth;
  final double? height;
  final Color? buttonColor;
  final Color buttonTextColor;
  final OutlinedBorder? shape;
  final Widget? icon;
  final double? fontSize;
  final FontWeight? fontWeight;
  final bool disable;

  @override
  Widget build(BuildContext context) {
    // Brand CTA (no explicit buttonColor): logo blue -> violet gradient pill
    // with a white bold label. Callers that pass an explicit buttonColor keep
    // their solid color and label (legacy behaviour).
    final bool isBrandCta = buttonColor == null;
    final OutlinedBorder btnShape = shape ?? const StadiumBorder();
    final Color label = isBrandCta ? Colors.white : buttonTextColor;
    final Color bg = isBrandCta
        ? CustomColor.transparent
        : (disable ? buttonColor!.withValues(alpha: 0.45) : buttonColor!);
    final Widget button = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        elevation: 0,
        shape: btnShape,
        backgroundColor: bg,
        shadowColor: CustomColor.transparent,
        side: BorderSide(
          width: borderWidth,
          color: disable || isBrandCta
              ? (borderColor ?? CustomColor.transparent)
              : borderColor ?? bg,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon ?? const SizedBox(),
          // Flexible + FittedBox so long labels shrink instead of
          // overflowing on narrow (half-width) buttons.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: TitleHeading3Widget(
                text: title,
                fontSize: fontSize,
                fontWeight: fontWeight ?? FontWeight.w700,
                color: label,
              ),
            ),
          ),
        ],
      ),
    );
    return SizedBox(
      height: height ?? Dimensions.buttonHeight * 0.8,
      width: double.infinity,
      child: isBrandCta
          ? Opacity(
              opacity: disable ? 0.45 : 1,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: btnShape,
                  gradient: CustomColor.brandGradient,
                ),
                child: button,
              ),
            )
          : button,
    );
  }
}
