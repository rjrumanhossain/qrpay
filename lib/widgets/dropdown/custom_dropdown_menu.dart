// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../utils/custom_color.dart';
import '../../utils/custom_style.dart';
import '../../utils/dimensions.dart';

/// When the list has more than this many items, a search box is shown
/// automatically (callers no longer need to pass showSearchField).
const int kDropdownSearchThreshold = 7;

abstract class DropdownMenuModel {
  String get title;
}

class CustomDropdownMenu<T> extends StatefulWidget {
  final RxString selectMethod;
  final List<T> itemsList;
  final void Function(T?)? onChanged;
  final bool showSearchField; // Control visibility of the search field
  final Decoration? decoration;
  final Color? labelColor;
  final Color? dropdownIconColor;
  final Widget? leading;
  const CustomDropdownMenu({
    required this.itemsList,
    required this.selectMethod,
    this.onChanged,
    this.decoration,
    this.labelColor,
    this.dropdownIconColor,
    this.leading,
    this.showSearchField = false, // Default is false (no search field)
    super.key,
  });

  @override
  _CustomDropdownMenuState<T> createState() => _CustomDropdownMenuState<T>();
}

class _CustomDropdownMenuState<T> extends State<CustomDropdownMenu<T>>
    with SingleTickerProviderStateMixin {
  bool isDropdownOpened = false;
  final LayerLink _layerLink = LayerLink();
  TextEditingController searchController = TextEditingController();
  List<T> filteredItems = [];
  OverlayEntry? _overlayEntry;

  /// Search shows automatically for long lists, or when explicitly requested.
  bool get _searchEnabled =>
      widget.showSearchField ||
      widget.itemsList.length > kDropdownSearchThreshold;

  @override
  void initState() {
    super.initState();
    filteredItems = widget.itemsList;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _toggleDropdown() {
    if (isDropdownOpened) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var size = renderBox.size;
    var screenHeight = MediaQuery.of(context).size.height;
    var spaceBelow =
        screenHeight - renderBox.localToGlobal(Offset.zero).dy - size.height;
    var spaceAbove = renderBox.localToGlobal(Offset.zero).dy;

    double itemHeight = 52.0;
    int maxVisibleItems = 6;
    double dropdownHeight =
        _calculateDropdownHeight(itemHeight, maxVisibleItems);

    double spaceThresholdAbove = dropdownHeight - 20.0;
    bool openUpwards =
        spaceBelow < dropdownHeight && spaceAbove > spaceThresholdAbove;

    if (openUpwards && spaceAbove < dropdownHeight) {
      dropdownHeight = spaceAbove - 10.0;
    }

    _overlayEntry = _createOverlayEntry(
        openUpwards: openUpwards, dropdownHeight: dropdownHeight);
    Overlay.of(context).insert(_overlayEntry!);

    setState(() {
      isDropdownOpened = true;
    });
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    setState(() {
      isDropdownOpened = false;
      searchController.clear();
      filteredItems = widget.itemsList;
    });
  }

  OverlayEntry _createOverlayEntry(
      {bool openUpwards = false, double dropdownHeight = 200.0}) {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var size = renderBox.size;

    return OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _closeDropdown,
        child: Stack(
          children: [
            Positioned(
              width: size.width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: Offset(
                  0.0,
                  openUpwards
                      ? -dropdownHeight - size.height * 0.08
                      : size.height,
                ),
                child: _buildDropdownList(dropdownHeight),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateDropdownHeight(double itemHeight, int maxVisibleItems) {
    final listHeight = filteredItems.length <= maxVisibleItems
        ? filteredItems.length * itemHeight
        : maxVisibleItems * itemHeight;
    // Reserve room for the search box when it's shown.
    return listHeight + (_searchEnabled ? 64.0 : 0.0);
  }

  Color get _surface => Get.isDarkMode
      ? CustomColor.primaryBGDarkColor
      : CustomColor.whiteColor;

  Widget _buildDropdownList(double dropdownHeight) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: CustomColor.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(Dimensions.radius * 1.2),
            border: Border.all(
              color: Get.isDarkMode
                  ? CustomColor.whiteColor.withValues(alpha: 0.12)
                  : CustomColor.borderLightColor,
            ),
            boxShadow: [
              BoxShadow(
                color: CustomColor.blackColor.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(vertical: Dimensions.heightSize * 0.5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_searchEnabled) _buildSearchField(),
              if (filteredItems.isNotEmpty)
                _buildFilteredItemsList(dropdownHeight)
              else
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'No data found',
                    style: CustomStyle.lightHeading4TextStyle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Dimensions.paddingHorizontalSize * 0.5,
        Dimensions.heightSize * 0.4,
        Dimensions.paddingHorizontalSize * 0.5,
        Dimensions.heightSize * 0.6,
      ),
      child: TextField(
        controller: searchController,
        autofocus: true,
        style: Get.isDarkMode
            ? CustomStyle.darkHeading4TextStyle
            : CustomStyle.lightHeading4TextStyle,
        onChanged: (value) {
          setState(() {
            filteredItems = widget.itemsList
                .where((item) => _getItemTitle(item)
                    .toLowerCase()
                    .contains(value.toLowerCase()))
                .toList();
          });
        },
        cursorColor: CustomColor.primaryLightColor,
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
          fillColor: Get.isDarkMode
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
              color: Get.isDarkMode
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

  Widget _buildFilteredItemsList(double dropdownHeight) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: dropdownHeight),
      child: ListView.builder(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        itemCount: filteredItems.length,
        itemBuilder: (context, index) {
          final value = filteredItems[index];
          return _buildDropdownItem(value);
        },
      ),
    );
  }

  Widget _buildDropdownItem(T value) {
    final itemTitle = _getItemTitle(value);
    final bool selected = widget.selectMethod.value == itemTitle;

    return GestureDetector(
      onTap: () {
        widget.onChanged?.call(value);
        widget.selectMethod.value = itemTitle;
        _closeDropdown();
      },
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: Dimensions.widthSize * 0.6,
          vertical: 2,
        ),
        padding: EdgeInsets.symmetric(
          vertical: Dimensions.heightSize,
          horizontal: Dimensions.widthSize,
        ),
        decoration: BoxDecoration(
          color: selected
              ? (Get.isDarkMode
                  ? CustomColor.whiteColor.withValues(alpha: 0.06)
                  : CustomColor.kDarkBlue)
              : CustomColor.transparent,
          borderRadius: BorderRadius.circular(Dimensions.radius),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                itemTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CustomStyle.lightHeading4TextStyle.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? (Get.isDarkMode
                          ? CustomColor.brightGreenColor
                          : CustomColor.primaryLightColor)
                      : (Get.isDarkMode
                          ? CustomColor.primaryDarkTextColor
                          : CustomColor.primaryTextColor),
                ),
              ),
            ),
            if (selected)
              Icon(
                Icons.check_rounded,
                size: Dimensions.iconSizeDefault * 1.1,
                color: Get.isDarkMode
                    ? CustomColor.brightGreenColor
                    : CustomColor.primaryLightColor,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownButton(BuildContext context) {
    var screenSize = MediaQuery.of(context).size;
    return GestureDetector(
      onTap: _toggleDropdown,
      child: Container(
        height: Dimensions.inputBoxHeight * 0.75,
        decoration: widget.decoration ??
            BoxDecoration(
              color: Get.isDarkMode
                  ? CustomColor.whiteColor.withValues(alpha: 0.05)
                  : CustomColor.whiteColor,
              border: Border.all(
                color: isDropdownOpened
                    ? CustomColor.primaryLightColor
                    : Get.isDarkMode
                        ? CustomColor.whiteColor.withValues(alpha: 0.12)
                        : CustomColor.borderLightColor,
                width: isDropdownOpened ? 1.6 : 1,
              ),
              borderRadius: BorderRadius.circular(Dimensions.radius * 1.2),
            ),
        child: Padding(
          padding: const EdgeInsets.only(left: 5, right: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Leading widget (e.g. a circular country flag) is grouped with
              // the label so the pair reads as one unit on the left.
              Expanded(
                child: Row(
                  children: [
                    if (widget.leading != null) widget.leading!,
                    Flexible(
                      child: Padding(
                        padding: EdgeInsets.only(
                            left: widget.leading == null
                                ? Dimensions.paddingSize * 0.4
                                : Dimensions.paddingSize * 0.3),
                        child: Text(
                          widget.selectMethod.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: screenSize.width * 0.04,
                            fontWeight: FontWeight.w600,
                            color: widget.labelColor ??
                                (isDropdownOpened
                                    ? CustomColor.primaryLightColor
                                    : null),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isDropdownOpened ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                color: widget.dropdownIconColor ??
                    (isDropdownOpened
                        ? CustomColor.primaryLightColor
                        : CustomColor.primaryTextColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getItemTitle(T item) {
    if (item is DropdownMenuModel) {
      return item.title;
    } else if (item is String) {
      return item;
    } else {
      throw ArgumentError('Unsupported item type: ${item.runtimeType}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: _buildDropdownButton(context),
    );
  }
}
