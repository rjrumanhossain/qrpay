import 'package:flutter/services.dart';

import '../../language/language_controller.dart';
import '../../utils/basic_screen_imports.dart';

class PrimaryTextInputWidget extends StatelessWidget {
  final TextEditingController controller;
  final String labelText, optional, hint;
  final TextInputType? keyboardType;
  final bool? readOnly;
  final Color? color;
  final int maxLine;
  final bool? showEnter;
  final List<TextInputFormatter>? formList;
  final double focusedBorderWidth;
  final double enabledBorderWidth;
  final Widget? suffixIcon, prefixIcon;
  final VoidCallback? onTap;
  final Function(String)? onChanged;

  const PrimaryTextInputWidget({
    this.showEnter = true,
    super.key,
    this.formList,
    required this.controller,
    required this.labelText,
    this.keyboardType,
    this.readOnly = false,
    this.focusedBorderWidth = 1.6,
    this.enabledBorderWidth = 1,
    this.maxLine = 1,
    this.color = Colors.transparent,
    this.suffixIcon,
    this.onTap,
    this.optional = "",
    this.hint = "",
    this.prefixIcon,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            TitleHeading4Widget(text: labelText, fontWeight: FontWeight.w600),
            horizontalSpace(Dimensions.widthSize * 0.5),
            Visibility(
              visible: optional.isNotEmpty,
              child: TitleHeading4Widget(
                text: optional,
                opacity: .4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        verticalSpace(Dimensions.marginBetweenInputTitleAndBox * 1),
        TextFormField(
          inputFormatters: formList,
          cursorColor: Theme.of(context).primaryColor,
          maxLines: maxLine,
          style: CustomStyle.lightHeading4TextStyle.copyWith(
            color: Theme.of(context).primaryColor,
          ),
          readOnly: readOnly!,
          // style: CustomStyle.textStyle,
          controller: controller,
          keyboardType: keyboardType,
          validator: (String? value) {
            if (value!.isEmpty && maxLine == 1) {
              return Get.find<LanguageController>().isLoading
                  ? ""
                  : Get.find<LanguageController>().getTranslation(
                      Strings.pleaseFillOutTheField,
                    );
            } else {
              return null;
            }
          },
          onFieldSubmitted: onChanged,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Dimensions.radius * 1.2),
              borderSide: const BorderSide(color: CustomColor.transparent),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Dimensions.radius * 1.2),
              borderSide: BorderSide(
                color: Get.isDarkMode
                    ? CustomColor.whiteColor.withValues(alpha: 0.12)
                    : CustomColor.borderLightColor,
                width: enabledBorderWidth,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Dimensions.radius * 1.2),
              borderSide: BorderSide(
                color: CustomColor.primaryLightColor,
                width: focusedBorderWidth,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Dimensions.radius * 1.2),
              borderSide: const BorderSide(color: Colors.red, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Dimensions.radius * 1.2),
              borderSide: const BorderSide(color: Colors.red, width: 1),
            ),
            filled: true,
            fillColor: color == Colors.transparent
                ? (Get.isDarkMode
                    ? CustomColor.whiteColor.withValues(alpha: 0.05)
                    : CustomColor.whiteColor)
                : color,

            contentPadding: EdgeInsets.symmetric(
              horizontal: Dimensions.widthSize * 1.7,
              vertical: Dimensions.heightSize * 1.2,
            ),
            hintText: Get.find<LanguageController>().isLoading
                ? ""
                : "${showEnter == true ? Get.find<LanguageController>().getTranslation(Strings.enter) : ""} ${Get.find<LanguageController>().getTranslation(hint)}",
            hintStyle: Get.isDarkMode
                ? CustomStyle.darkHeading3TextStyle.copyWith(
                    color: CustomColor.primaryDarkTextColor.withValues(
                      alpha: 0.35,
                    ),
                    fontWeight: FontWeight.w400,
                    fontSize: Dimensions.headingTextSize3,
                  )
                : CustomStyle.lightHeading3TextStyle.copyWith(
                    color: CustomColor.primaryLightTextColor.withValues(
                      alpha: 0.35,
                    ),
                    fontWeight: FontWeight.w400,
                    fontSize: Dimensions.headingTextSize3,
                  ),
            suffixIcon: suffixIcon,
            prefixIcon: prefixIcon,
          ),
        ),
      ],
    );
  }
}
