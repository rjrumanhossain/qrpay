import 'package:qrpay/utils/basic_screen_imports.dart';

import '../../../../backend/model/common/common_success_model.dart';
import 'strowallelt_info_controller.dart';

/// Update Card Holder — a full edit of the stored card holder. The form
/// lives on the shared [VirtualStrowalletCardController] controllers
/// (prefilled by getCardHolder) and submits through the same
/// POST store/card-holder used for creation.
class UpdateCustomerKycController extends GetxController {
  final controller = Get.put(VirtualStrowalletCardController());
  RxString idImage = ''.obs;
  RxString userPhoto = ''.obs;

  @override
  void onInit() {
    // Start from a clean image selection — these lists are shared with the
    // create-holder form via ImageWidget.
    controller.listImagePath.clear();
    controller.listFieldName.clear();
    _loadCardHolder();
    super.onInit();
  }

  bool get isLoading => controller.isCreateCardInfoLoading;
  bool get isConfirmLoading => controller.isCustomerCreateLoading;

  Future<void> _loadCardHolder() async {
    await controller.getCardHolder();
    final holder = controller.cardHolder.value;
    if (holder == null) return;
    idImage.value = holder.idImageUrl;
    userPhoto.value = holder.faceImageUrl;
  }

  Future<CommonSuccessModel?> updateCardHolder() async {
    return controller.customerCreateProcess();
  }
}
