import 'dart:convert';

import 'package:get_storage/get_storage.dart';

import '../utils/basic_screen_imports.dart';
import 'language_model.dart';
import 'language_service.dart';

class LanguageController extends GetxController {
  RxString selectedLanguage = "".obs; // Selected language is English
  RxString defLangKey = "".obs; // Default language is English

  @override
  void onInit() {
    fetchLanguages().then((value) => getDefaultKey());
    super.onInit();
  }

  List<Language> languages = [];
  var isLoadingValue = false.obs;

  bool get isLoading => isLoadingValue.value;
  static const String selectedLanguageKey = 'selectedLanguage';
  static const String cachedLanguagesKey = 'cachedLanguages';

  /// Built-in safety net: with an empty translation map, [getTranslation]
  /// returns the key itself — English keys render readably and the app
  /// keeps working instead of hanging on a blank loading state.
  static Language get _fallbackEnglish => Language(
        name: 'English',
        code: 'en',
        dir: 'ltr',
        status: true,
        translateKeyValues: const {},
      );

  Future<void> fetchLanguages() async {
    isLoadingValue.value = true;
    final box = GetStorage();
    try {
      final languageService = LanguageService();
      languages = await languageService.fetchLanguages();
      // Cache the successful payload so later launches survive API outages.
      box.write(
        cachedLanguagesKey,
        jsonEncode(languages.map((l) => l.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('Error fetching language data: $e');
      // 1st fallback: last successfully fetched languages from cache.
      languages = _loadCachedLanguages(box);
      // 2nd fallback: built-in English so the UI always renders.
      if (languages.isEmpty) {
        languages = [_fallbackEnglish];
      }
    } finally {
      // Never leave the whole app stuck on the text-widgets' loading state.
      isLoadingValue.value = false;
    }
  }

  List<Language> _loadCachedLanguages(GetStorage box) {
    try {
      final dynamic raw = box.read(cachedLanguagesKey);
      if (raw == null) return [];
      final List<dynamic> decoded = jsonDecode(raw.toString());
      return decoded
          .map((json) => Language.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    } catch (e) {
      debugPrint('Error reading cached language data: $e');
      return [];
    }
  }

  // >> get default language key
  String getDefaultKey() {
    final box = GetStorage();
    if (languages.isEmpty) {
      // Should not happen (fetchLanguages guarantees at least the English
      // fallback), but guard anyway.
      languages = [_fallbackEnglish];
    }
    final selectedLang = languages.firstWhere(
      (lang) => lang.status == true,
      orElse: () => languages.first,
    );
    defLangKey.value = selectedLang.code;

    // Load selected language from cache.
    selectedLanguage.value = box.read(selectedLanguageKey) ?? defLangKey.value;
    // Persist it so `.addBaseURl()` never reads a missing value (lang=null).
    box.write(selectedLanguageKey, selectedLanguage.value);
    isLoadingValue.value = false;
    return selectedLang.code;
  }

  void changeLanguage(String newLanguage) {
    selectedLanguage.value = newLanguage;
    final box = GetStorage();
    box.write(selectedLanguageKey, newLanguage);
    update();
  }

  String getTranslation(String key) {
    // Hard fallback: without language data, render a humanized English
    // version of the key instead of crashing every text widget.
    if (languages.isEmpty) return _humanizeKey(key);

    final selectedLang = languages.firstWhere(
      (lang) => lang.code == selectedLanguage.value,
      orElse: () => languages.firstWhere(
        (lang) => lang.code == defLangKey.value,
        orElse: () => languages.first,
      ),
    );

    final defaultLanguage = languages.firstWhere(
      (lang) => lang.code == 'en',
      orElse: () => languages.first,
    );

    String value;
    if (selectedLang.translateKeyValues[key] == '' ||
        selectedLang.translateKeyValues[key] == null) {
      value = defaultLanguage.translateKeyValues[key] ?? _humanizeKey(key);
    } else {
      value = selectedLang.translateKeyValues[key] ?? _humanizeKey(key);
    }

    return value;
  }

  /// English readable fallback for untranslated keys:
  /// 'somethingWentWrong' -> 'Something Went Wrong', 'appLSearch' -> 'Search'.
  /// Keys that are already plain text (contain spaces) pass through as-is,
  /// and so does dynamic data (emails, ids — anything with symbols/digits
  /// mixed in a non-key shape must never be reformatted).
  String _humanizeKey(String key) {
    if (key.contains(' ')) return key;
    if (RegExp(r'[^a-zA-Z]').hasMatch(key)) return key;
    String k = key.startsWith('appL') ? key.substring(4) : key;
    if (k.isEmpty) return key;
    final String spaced = k.replaceAllMapped(
      RegExp(r'(?<=[a-z0-9])(?=[A-Z])'),
      (m) => ' ',
    );
    return spaced[0].toUpperCase() + spaced.substring(1);
  }

  /// Get text direction [ when selected language null return default direction ]
  TextDirection get languageDirection {
    try {
      final selectedLang = languages.firstWhere(
        (lang) => lang.code == selectedLanguage.value,
        orElse: () => languages.firstWhere(
          (lang) => lang.code == defLangKey.value,
          orElse: () => languages.first,
        ),
      );
      return selectedLang.dir == 'rtl' ? TextDirection.rtl : TextDirection.ltr;
    } catch (e) {
      return TextDirection.ltr; // Fallback to left-to-right (LTR)
    }
  }
}
