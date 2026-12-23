import 'package:qrpay/widgets/others/app_network_image.dart';

import '../../../utils/basic_screen_imports.dart';

abstract class DropdownModel {
  String get title;
  String? get iso2Used;
  String get flagImg;
}

class CustomCountryDropDown<T extends DropdownModel> extends StatefulWidget {
  final String? hint;
  final String title;
  final String? flag;
  final String? hintTitle;
  final Color? borderColor;
  final List<T> items;
  final void Function(T?) onChanged;
  final BoxBorder? border;
  final double? fieldBorderRadius;
  final Color? dropDownIconColor;
  final Color? titleTextColor;
  final Color dropDownFieldColor;
  final Color? dropDownColor;
  final bool isExpanded;
  final bool? isShowCountryCode;
  final bool? isShowImage;
  final bool borderEnable;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final TextStyle? titleStyle;
  final BorderRadiusGeometry? customBorderRadius;
  final bool? isCurrencyDropDown;
  final double? dropDownHeight;

  const CustomCountryDropDown({
    super.key,
    required this.items,
    this.hintTitle,
    this.flag,
    required this.onChanged,
    this.isShowCountryCode = false,
    this.isShowImage = false,
    this.border,
    this.fieldBorderRadius,
    this.dropDownIconColor,
    this.titleTextColor,
    this.dropDownFieldColor = Colors.transparent,
    this.isExpanded = true,
    this.padding,
    this.margin,
    this.titleStyle,
    this.borderColor,
    this.dropDownColor,
    this.hint,
    this.dropDownHeight,
    this.borderEnable = true,
    this.title = '',
    this.customBorderRadius,
    this.isCurrencyDropDown = false,
  });

  @override
  // ignore: library_private_types_in_public_api
  _CustomCountryDropDownState<T> createState() =>
      _CustomCountryDropDownState<T>();
}

class _CustomCountryDropDownState<T extends DropdownModel>
    extends State<CustomCountryDropDown<T>> {
  T? _selectedItem;

  bool get _isDark => Get.isDarkMode;

  @override
  Widget build(BuildContext context) {
    return widget.title != ''
        ? Visibility(
            visible: widget.title != '',
            child: Column(
              crossAxisAlignment: crossStart,
              mainAxisSize: mainMin,
              children: [
                TitleHeading4Widget(
                  text: widget.title,
                  fontWeight: FontWeight.w600,
                  fontSize: Dimensions.headingTextSize3,
                ).paddingOnly(bottom: Dimensions.marginBetweenInputTitleAndBox),
                _dropDown(),
              ],
            ),
          )
        : _dropDown();
  }

  Widget _dropDown() {
    final bool hasSelection = _selectedItem != null;
    // Flag/code + title to render in the resting field: the selected item when
    // present, otherwise the hint values passed by the caller.
    final String? iso =
        hasSelection ? _selectedItem!.iso2Used : widget.flag;
    final String flagText =
        hasSelection ? _selectedItem!.flagImg : (widget.flag ?? '');
    final String label = hasSelection
        ? _selectedItem!.title
        : (widget.hintTitle ?? '');

    return GestureDetector(
      onTap: _openPicker,
      child: Container(
        height: widget.dropDownHeight ?? Dimensions.inputBoxHeight * 0.69,
        padding: widget.padding ??
            EdgeInsets.symmetric(horizontal: Dimensions.widthSize),
        margin: widget.margin,
        decoration: BoxDecoration(
          color: _isDark
              ? CustomColor.whiteColor.withValues(alpha: 0.05)
              : CustomColor.whiteColor,
          border: widget.borderEnable
              ? widget.border ??
                  Border.all(
                    color: widget.borderColor ??
                        (_isDark
                            ? CustomColor.whiteColor.withValues(alpha: 0.12)
                            : CustomColor.borderLightColor),
                    width: 1.5,
                  )
              : null,
          borderRadius: widget.customBorderRadius ??
              BorderRadius.circular(
                widget.fieldBorderRadius ?? Dimensions.radius * 1.2,
              ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                spacing: 14,
                children: [
                  if (widget.isShowImage == true && flagText.isNotEmpty)
                    TitleHeading4Widget(text: flagText),
                  if (widget.isShowCountryCode == true &&
                      (iso ?? '').isNotEmpty)
                    AppNetworkImage(
                      url: 'https://flagcdn.com/w320/$iso.png',
                      height: 20.h,
                      width: 20.w,
                      fit: BoxFit.contain,
                    ),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: widget.titleStyle ??
                          TextStyle(
                            color: widget.titleTextColor ??
                                CustomColor.primaryLightColor,
                            fontSize: Dimensions.headingTextSize3,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_drop_down_rounded,
              color: widget.dropDownIconColor ?? CustomColor.primaryLightColor,
            ),
          ],
        ),
      ),
    );
  }

  void _openPicker() {
    final TextEditingController searchController = TextEditingController();
    List<T> filtered = List<T>.from(widget.items);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CustomColor.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            void onSearch(String value) {
              final query = value.toLowerCase();
              setSheetState(() {
                filtered = widget.items
                    .where((item) =>
                        item.title.toLowerCase().contains(query))
                    .toList();
              });
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                ),
                decoration: BoxDecoration(
                  color: _isDark
                      ? CustomColor.primaryBGDarkColor
                      : CustomColor.whiteColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDragHandle(),
                    _buildSheetTitle(),
                    _buildSearchField(searchController, onSearch),
                    Flexible(
                      child: filtered.isEmpty
                          ? Padding(
                              padding: EdgeInsets.all(Dimensions.paddingSize),
                              child: Text(
                                'No data found',
                                style: CustomStyle.lightHeading4TextStyle,
                              ),
                            )
                          : ListView.builder(
                              padding: EdgeInsets.only(
                                bottom: Dimensions.heightSize,
                              ),
                              shrinkWrap: true,
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                return _buildRow(sheetContext, filtered[index]);
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(searchController.dispose);
  }

  Widget _buildDragHandle() {
    return Container(
      margin: EdgeInsets.only(top: Dimensions.heightSize),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: _isDark
            ? CustomColor.whiteColor.withValues(alpha: 0.2)
            : CustomColor.borderLightColor,
        borderRadius: BorderRadius.circular(Dimensions.radius),
      ),
    );
  }

  Widget _buildSheetTitle() {
    final String sheetTitle = widget.hintTitle?.isNotEmpty == true
        ? widget.hintTitle!
        : (widget.title.isNotEmpty ? widget.title : 'Select');
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Dimensions.paddingSize,
        Dimensions.heightSize * 1.4,
        Dimensions.paddingSize,
        Dimensions.heightSize * 0.6,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          sheetTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: (_isDark
                  ? CustomStyle.darkHeading3TextStyle
                  : CustomStyle.lightHeading3TextStyle)
              .copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildSearchField(
    TextEditingController controller,
    void Function(String) onChanged,
  ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Dimensions.paddingSize,
        Dimensions.heightSize * 0.4,
        Dimensions.paddingSize,
        Dimensions.heightSize * 0.8,
      ),
      child: TextField(
        controller: controller,
        autofocus: true,
        onChanged: onChanged,
        cursorColor: CustomColor.primaryLightColor,
        style: _isDark
            ? CustomStyle.darkHeading4TextStyle
            : CustomStyle.lightHeading4TextStyle,
        decoration: InputDecoration(
          isDense: true,
          hintText: 'Search',
          hintStyle: CustomStyle.lightHeading4TextStyle.copyWith(
            color: CustomColor.primaryLightTextColor.withValues(alpha: 0.4),
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: Dimensions.iconSizeDefault * 1.2,
            color: CustomColor.primaryLightTextColor.withValues(alpha: 0.5),
          ),
          filled: true,
          fillColor: _isDark
              ? CustomColor.whiteColor.withValues(alpha: 0.05)
              : CustomColor.primaryLightScaffoldBackgroundColor,
          contentPadding:
              EdgeInsets.symmetric(vertical: Dimensions.heightSize),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Dimensions.radius),
            borderSide: const BorderSide(color: CustomColor.transparent),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Dimensions.radius),
            borderSide: BorderSide(
              color: _isDark
                  ? CustomColor.whiteColor.withValues(alpha: 0.12)
                  : CustomColor.borderLightColor,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Dimensions.radius),
            borderSide:
                BorderSide(width: 1.4, color: CustomColor.primaryLightColor),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext sheetContext, T value) {
    final bool selected = _selectedItem?.title == value.title;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          _selectedItem = value;
        });
        widget.onChanged(value);
        Navigator.of(sheetContext).pop();
      },
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: Dimensions.widthSize * 1.4,
          vertical: 2,
        ),
        padding: EdgeInsets.symmetric(
          vertical: Dimensions.heightSize,
          horizontal: Dimensions.widthSize,
        ),
        decoration: BoxDecoration(
          color: selected
              ? (_isDark
                  ? CustomColor.whiteColor.withValues(alpha: 0.06)
                  : CustomColor.kDarkBlue)
              : CustomColor.transparent,
          borderRadius: BorderRadius.circular(Dimensions.radius),
        ),
        child: Row(
          spacing: 14,
          children: [
            if (widget.isShowImage == true && value.flagImg.isNotEmpty)
              TitleHeading4Widget(text: value.flagImg),
            if (widget.isShowCountryCode == true &&
                (value.iso2Used ?? '').isNotEmpty)
              AppNetworkImage(
                url: 'https://flagcdn.com/w320/${value.iso2Used}.png',
                height: 22.h,
                width: 22.w,
                shape: BoxShape.circle,
                fit: BoxFit.cover,
              ),
            Expanded(
              child: Text(
                value.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CustomStyle.lightHeading4TextStyle.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? (_isDark
                          ? CustomColor.brightGreenColor
                          : CustomColor.primaryLightColor)
                      : (_isDark
                          ? CustomColor.primaryDarkTextColor
                          : CustomColor.primaryTextColor),
                ),
              ),
            ),
            if (selected)
              Icon(
                Icons.check_rounded,
                size: Dimensions.iconSizeDefault * 1.1,
                color: _isDark
                    ? CustomColor.brightGreenColor
                    : CustomColor.primaryLightColor,
              ),
          ],
        ),
      ),
    );
  }
}
