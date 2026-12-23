import 'package:intl/intl.dart';
import 'package:qrpay/utils/basic_screen_imports.dart';

import '../../../../backend/model/categories/virtual_card/virtual_card_sudo/sudo_edit_customer_model.dart';
import '../../../../backend/model/common/common_success_model.dart';
import '../../../../backend/services/api_endpoint.dart';
import '../../../../backend/utils/request_process.dart';
import '../../../../language/language_controller.dart';
import '../../../../widgets/dropdown/custom_dropdown_menu.dart';
import '../../../../widgets/inputs/image_widget.dart';
import '../strowallet_card/strowallelt_info_controller.dart';

class SudoUpdateCustomerController extends GetxController {
  // ImageWidget stores picked files inside VirtualStrowalletCardController's
  // listFieldName / listImagePath, so reuse the same holder (same pattern as
  // UpdateCustomerKycController).
  final controller = Get.put(VirtualStrowalletCardController());

  List<TextEditingController> inputFieldControllers = [];
  RxList inputFields = [].obs;

  @override
  void onInit() {
    getEditCustomerData();
    super.onInit();
  }

  /// Get Sudo Edit Customer Info
  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  late SudoEditCustomerModel _editCustomerModel;
  SudoEditCustomerModel get editCustomerModel => _editCustomerModel;

  Future<SudoEditCustomerModel?> getEditCustomerData() async {
    controller.listImagePath.clear();
    controller.listFieldName.clear();
    inputFieldControllers.clear();
    inputFields.clear();
    return RequestProcess().request<SudoEditCustomerModel>(
      fromJson: SudoEditCustomerModel.fromJson,
      apiEndpoint: ApiEndpoint.sudoEditCustomerURL,
      isLoading: _isLoading,
      onSuccess: (value) {
        _editCustomerModel = value!;
        _buildInputFields();
      },
    );
  }

  void _buildInputFields() {
    final data = _editCustomerModel.data.inputFields;

    for (int item = 0; item < data.length; item++) {
      var textEditingController = TextEditingController();
      textEditingController.text = data[item].value;
      inputFieldControllers.add(textEditingController);

      if (data[item].type.contains('file')) {
        inputFields.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: ImageWidget(
              labelName: data[item].labelName,
              fieldName: data[item].fieldName,
            ),
          ),
        );
      } else if (data[item].type.contains('select')) {
        final options = data[item].options;
        RxString selectedName = ''.obs;

        SudoFieldOption? initialOption;
        for (final option in options) {
          if (option.selected || option.value == data[item].value) {
            initialOption = option;
            break;
          }
        }
        if (initialOption == null && options.isNotEmpty) {
          initialOption = options.first;
        }
        if (initialOption != null) {
          selectedName.value = initialOption.name;
          inputFieldControllers[item].text = initialOption.value;
        }

        inputFields.add(
          Padding(
            padding: EdgeInsets.symmetric(
              vertical: Dimensions.heightSize * 0.5,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleHeading4Widget(
                  text: data[item].labelName,
                  fontWeight: FontWeight.w600,
                ),
                verticalSpace(Dimensions.marginBetweenInputTitleAndBox),
                CustomDropdownMenu<String>(
                  itemsList: options.map((e) => e.name).toList(),
                  selectMethod: selectedName,
                  onChanged: (name) {
                    for (final option in options) {
                      if (option.name == name) {
                        inputFieldControllers[item].text = option.value;
                        break;
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        );
      } else if (data[item].type.contains('date')) {
        inputFields.add(
          Padding(
            padding: EdgeInsets.symmetric(
              vertical: Dimensions.heightSize * 0.5,
            ),
            child: GestureDetector(
              onTap: () async {
                DateTime? pickedDate = await showDatePicker(
                  context: Get.context!,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(1900),
                  lastDate: DateTime(2100),
                );
                if (pickedDate != null) {
                  final DateFormat formatter = DateFormat('yyyy-MM-dd');
                  final String formattedDate = formatter.format(pickedDate);
                  inputFieldControllers[item].text = formattedDate;
                }
              },
              child: AbsorbPointer(
                child: PrimaryInputWidget(
                  controller: inputFieldControllers[item],
                  label: data[item].labelName,
                  hint: data[item].placeHolder != ''
                      ? data[item].placeHolder
                      : "${Get.find<LanguageController>().getTranslation(Strings.enter)} ${data[item].labelName}",
                  isValidator: data[item].isRequired,
                ),
              ),
            ),
          ),
        );
      } else {
        inputFields.add(
          Column(
            children: [
              PrimaryInputWidget(
                paddings: EdgeInsets.only(
                  left: Dimensions.widthSize,
                  right: Dimensions.widthSize,
                  top: Dimensions.heightSize * 0.5,
                ),
                controller: inputFieldControllers[item],
                label: data[item].labelName,
                hint: data[item].placeHolder != ''
                    ? data[item].placeHolder
                    : "${Get.find<LanguageController>().getTranslation(Strings.enter)} ${data[item].labelName}",
                isValidator: data[item].isRequired,
              ),
              verticalSpace(Dimensions.heightSize * 0.8),
            ],
          ),
        );
      }
    }
    update();
  }

  /// Update Sudo Customer
  final _isConfirmLoading = false.obs;
  bool get isConfirmLoading => _isConfirmLoading.value;

  late CommonSuccessModel _commonSuccessModel;
  CommonSuccessModel get commonSuccessModel => _commonSuccessModel;

  Future<CommonSuccessModel?> updateCustomerProcess() async {
    Map<String, dynamic> inputBody = {};
    final data = _editCustomerModel.data.inputFields;

    for (int i = 0; i < data.length; i += 1) {
      if (data[i].type != 'file') {
        inputBody[data[i].fieldName] = inputFieldControllers[i].text;
      }
    }
    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.sudoUpdateCustomerURL,
      isLoading: _isConfirmLoading,
      method: HttpMethod.POST,
      body: inputBody,
      fieldList: controller.listFieldName,
      pathList: controller.listImagePath,
      showSuccessMessage: true,
      onSuccess: (value) {
        _commonSuccessModel = value!;
      },
    );
  }
}
