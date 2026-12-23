import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:get_storage/get_storage.dart';

// Re-add `import 'package:qrpay/extentions/custom_extentions.dart';` (HexColor)
// if the backend base_color override below is re-enabled.
import '../../backend/model/app_settings/app_settings_model.dart';
import '../../backend/services/api_services.dart';
import '../../utils/basic_screen_imports.dart';

class AppSettingsController extends GetxController {
  final List<OnboardScreen> onboardScreen = [];
  RxString splashImagePath = ''.obs;
  RxString appBasicLogoWhite = ''.obs;
  RxString appBasicLogoDark = ''.obs;
  RxString privacyPolicy = ''.obs;
  RxString contactUs = ''.obs;
  RxString aboutUs = ''.obs;
  RxString path = ''.obs;
  RxString baseUrl = ''.obs;

  /// Store link for this platform (admin-configured `app_url`) — used in
  /// outward-facing messages like the referral share text.
  RxString appDownloadUrl = ''.obs;
  RxBool isVisible = false.obs;

  /// Email & Phone auth are a standing backend contract (login/register
  /// APIs take `login_type`/`register_type` = 'Email' | 'Phone'), so the
  /// dual-auth UI is always on — there is no app-settings toggle for it.
  RxBool isPhoneAuth = true.obs;

  @override
  void onInit() {
    getSplashAndOnboardData().then((value) {
      Timer(const Duration(seconds: 4), () {
        isVisible.value = true;
      });
    });
    super.onInit();
  }

  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;
  late AppSettingsModel _appSettingsModel;
  AppSettingsModel get appSettingsModel => _appSettingsModel;

  /// True once settings are available (from the API or the offline cache).
  /// Guards `appSettingsModel` reads against LateInitializationError.
  RxBool settingsLoaded = false.obs;

  static const String _cachedSettingsKey = 'cachedAppSettings';

  Future<AppSettingsModel?> getSplashAndOnboardData() async {
    _isLoading.value = true;
    update();

    final box = GetStorage();
    AppSettingsModel? model;
    try {
      model = await ApiServices.appSettingsApi();
    } catch (e) {
      log.e(e);
    }

    if (model != null) {
      // Cache the successful payload so later launches survive API outages.
      try {
        box.write(_cachedSettingsKey, jsonEncode(model.toJson()));
      } catch (e) {
        log.e(e);
      }
    } else {
      // Offline / server-down fallback: last successfully fetched settings.
      try {
        final dynamic raw = box.read(_cachedSettingsKey);
        if (raw != null) {
          model = AppSettingsModel.fromJson(jsonDecode(raw.toString()));
          log.i('App settings loaded from offline cache');
        }
      } catch (e) {
        log.e(e);
      }
    }

    if (model != null) {
      _applySettings(model);
    }

    _isLoading.value = false;
    update();
    return model;
  }

  void _applySettings(AppSettingsModel value) {
    _appSettingsModel = value;
    baseUrl.value = _appSettingsModel.data.baseUrl;
    splashImagePath.value =
        "${baseUrl.value}${_appSettingsModel.data.screenImagePath}/${_appSettingsModel.data.appSettings.user.splashScreen.splashScreenImage}";
    onboardScreen.clear();
    for (var element
        in _appSettingsModel.data.appSettings.user.onboardScreen) {
      onboardScreen.add(
        OnboardScreen(
          id: element.id,
          title: element.title,
          subTitle: element.subTitle,
          image: element.image,
          status: element.status,
          createdAt: element.createdAt,
          updatedAt: element.updatedAt,
        ),
      );
    }
    path.value = "${baseUrl.value}${_appSettingsModel.data.logoImagePath}/";
    if (_appSettingsModel.data.appSettings.user.basicSettings.siteLogo == '') {
      appBasicLogoWhite.value =
          "${baseUrl.value}${_appSettingsModel.data.defaultImage}";
      appBasicLogoDark.value = appBasicLogoWhite.value;
    } else {
      appBasicLogoWhite.value =
          "${baseUrl.value}${_appSettingsModel.data.logoImagePath}/${_appSettingsModel.data.appSettings.user.basicSettings.siteLogo}";
      appBasicLogoDark.value =
          "${baseUrl.value}${_appSettingsModel.data.logoImagePath}/${_appSettingsModel.data.appSettings.user.basicSettings.siteLogoDark}";
    }
    BasicSettings basicSettings =
        _appSettingsModel.data.appSettings.user.basicSettings;
    Strings.appName = basicSettings.siteName;
    appDownloadUrl.value = Platform.isIOS
        ? _appSettingsModel.data.appUrl.isoUrl
        : _appSettingsModel.data.appUrl.androidUrl;
    // Backend base_color override disabled: the app now ships the local
    // Wise-style palette (forest green + bright green) defined in
    // CustomColor. Re-enable these two lines to hand color control back
    // to the admin panel.
    // CustomColor.primaryDarkColor = HexColor(basicSettings.baseColor);
    // CustomColor.primaryLightColor = HexColor(basicSettings.baseColor);
    settingsLoaded.value = true;
    update();
  }
}
