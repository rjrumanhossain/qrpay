import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';

import 'custom_color.dart';

class Themes {
  final _box = GetStorage();
  final _key = 'isDarkMode';

  Future<void> _saveThemeToBox(bool isDarkMode) => _box.write(_key, isDarkMode);

  bool _loadThemeFromBox() => _box.read(_key) ?? false;

  ThemeMode get theme => _loadThemeFromBox() ? ThemeMode.dark : ThemeMode.light;

  void switchTheme() {
    Get.changeThemeMode(_loadThemeFromBox() ? ThemeMode.light : ThemeMode.dark);
    _saveThemeToBox(!_loadThemeFromBox());
  }

  // Inter is the app's type family (all CustomStyle text styles use it) —
  // the theme must match so Material defaults don't render in a second font.
  static ThemeData light = ThemeData.light().copyWith(
    primaryColor: CustomColor.primaryLightColor,
    scaffoldBackgroundColor: CustomColor.primaryLightScaffoldBackgroundColor,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: CustomColor.primaryLightColor,
      brightness: Brightness.light,
      surface: CustomColor.whiteColor,
    ),
    textTheme: ThemeData.light().textTheme.apply(
          fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
          bodyColor: CustomColor.primaryTextColor,
          displayColor: CustomColor.primaryTextColor,
        ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    cardColor: CustomColor.whiteColor,
    dividerColor: CustomColor.borderLightColor,
    splashFactory: InkSparkle.splashFactory,
  );
  static ThemeData dark = ThemeData.dark().copyWith(
    primaryColor: CustomColor.primaryDarkColor,
    scaffoldBackgroundColor: CustomColor.primaryDarkScaffoldBackgroundColor,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: CustomColor.primaryDarkColor,
      brightness: Brightness.dark,
      surface: CustomColor.primaryBGDarkColor,
    ),
    textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
          bodyColor: CustomColor.primaryDarkTextColor,
          displayColor: CustomColor.primaryDarkTextColor,
        ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    cardColor: CustomColor.primaryBGDarkColor,
    dividerColor: Colors.white12,
    splashFactory: InkSparkle.splashFactory,
  );

  static void init({required ColorMode primary, }) {
    dark = ThemeData.dark().copyWith(
      primaryColor: primary.dark,
    );
    light = ThemeData.light().copyWith(
      primaryColor: primary.light,
    );
  }
}

class ColorMode {
  final Color light, dark;
  ColorMode({required this.light, required this.dark});
}
