import 'package:qrpay/base/api/endpoint/endpoint.dart';
import 'package:qrpay/base/utils/utils.dart';
import 'package:qrpay/backend/utils/request_process.dart';

import '../../../backend/model/refer/refer_data_model.dart';

class ReferController extends GetxController {
  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  ReferDataModel? _referDataModel;
  ReferDataModel? get referDataModel => _referDataModel;

  @override
  void onInit() {
    getReferData();
    super.onInit();
  }

  Future<void> getReferData() async {
    await RequestProcess().request<ReferDataModel>(
      fromJson: ReferDataModel.fromJson,
      apiEndpoint: ApiEndpoint.referDataURL,
      isLoading: _isLoading,
      onSuccess: (value) {
        _referDataModel = value;
        update();
      },
    );
  }
}
