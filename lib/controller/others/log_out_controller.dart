import 'package:get/get.dart';
import 'package:qrpay/backend/model/common/common_success_model.dart';

import '../../backend/local_storage/local_storage.dart';
import '../../backend/services/api_services.dart';
import '../../routes/routes.dart';

class LogOutController extends GetxController {
  final _isLoading = false.obs;

  bool get isLoading => _isLoading.value;
  late CommonSuccessModel _logOutModel;

  CommonSuccessModel get dashBoardModel => _logOutModel;

  Future<CommonSuccessModel?> logOutProcess() async {
    _isLoading.value = true;
    update();

    CommonSuccessModel? result;
    // Revoke the token server-side, but never let an API failure trap the
    // user in a session — the local wipe below is what "remember me"
    // reverses, so it must always run.
    try {
      result = await ApiServices.logOut();
      if (result != null) _logOutModel = result;
    } catch (onError) {
      log.e(onError);
    }
    await LocalStorages.logout();
    _isLoading.value = false;
    update();
    Get.offNamedUntil(Routes.signInScreen, (route) => false);
    return result;
  }
}
