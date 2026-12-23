import 'package:get/get.dart';

import '../../backend/local_storage/local_storage.dart';
import '../../routes/routes.dart';
import '../app_settings/app_settings_controller.dart';
import 'navigator_plug.dart';

class SplashController extends GetxController {
  final navigatorPlug = NavigatorPlug();

  @override
  void onReady() {
    super.onReady();
    navigatorPlug.startListening(
      seconds: 3,
      onChanged: () {
        // Guard against reading appSettingsModel before it exists (offline
        // first launch) — the LateInitializationError here used to freeze
        // the splash screen forever. Without settings, sign-in is the safe
        // default route.
        final appSettings = Get.find<AppSettingsController>();
        final bool hasOnboard = appSettings.settingsLoaded.value &&
            appSettings.onboardScreen.isNotEmpty;
        // Remember me: a stored session (token + logged-in flag) goes
        // straight to the dashboard; logout wipes it so the next launch
        // lands back here on the sign-in screen.
        LocalStorages.isLoggedIn()
            ? Get.offAndToNamed(Routes.bottomNavBarScreen)
            : Get.offAndToNamed(
                LocalStorages.isOnBoardDone() || !hasOnboard
                    ? Routes.signInScreen
                    : Routes.onboardScreen,
              );
      },
    );
  }

  @override
  void onClose() {
    navigatorPlug.stopListening();
    super.onClose();
  }
}
