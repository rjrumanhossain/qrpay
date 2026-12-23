import 'package:intl/intl.dart';

import '../../../../../backend/services/api_services.dart';
import '../../../../backend/local_storage/local_storage.dart';
import '../../../../backend/model/categories/virtual_card/strowallet_models/strowallet_card_holder_model.dart';
import '../../../../backend/model/categories/virtual_card/strowallet_models/strowallet_card_model.dart';
import '../../../../backend/model/common/common_success_model.dart';
import '../../../../backend/services/ strowallet_api_services.dart';
import '../../../../backend/services/api_endpoint.dart';
import '../../../../backend/utils/request_process.dart';
import '../../../../routes/routes.dart';
import '../../../../utils/basic_screen_imports.dart';
import '../../../../utils/country_iso.dart';
import '../../../../widgets/others/congratulation_widget.dart';
import '../../../navbar/dashboard_controller.dart';
import '../../../profile/update_profile_controller.dart';

class VirtualStrowalletCardController extends GetxController {
  final dashboardController = Get.find<DashBoardController>();
  final updateProfileController = Get.find<UpdateProfileController>();
  final fundAmountController = TextEditingController();

  final firstNameController = TextEditingController();
  final passportController = TextEditingController();
  final lastNameController = TextEditingController();
  final houseNumberController = TextEditingController();
  final cardHolderNameController = TextEditingController();
  final idNumberController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final dateOfBirthController = TextEditingController();
  final lineController = TextEditingController();
  final stateController = TextEditingController();
  final zipcodeController = TextEditingController();
  final cityController = TextEditingController();
  final countryController = TextEditingController();
  final idTypeController = TextEditingController();

  RxString strowalletCardId = "".obs;

  RxInt activeIndicatorIndex = 0.obs;

  RxDouble totalCharge = 0.00.obs;
  RxDouble totalPay = 0.00.obs;
  RxDouble percentCharge = 0.00.obs;
  // RxDouble amount = 0.00.obs;

  ///
  List<TextEditingController> inputFieldControllers = [];
  RxList inputFields = [].obs;
  List<String> listImagePath = [];
  List<String> listFieldName = [];
  RxBool hasFile = false.obs;
  RxString appBarTitle = "".obs;

  ///
  @override
  void onInit() {
    if (LocalStorages.getCardType() == 'strowallet') {
      // The my-cards response carries `strowallet_customer_info`; its
      // onSuccess triggers the card-holder fetch / profile prefill.
      getStrowalletCardData();
    }

    super.onInit();
  }

  void changeIndicator(int value) {
    activeIndicatorIndex.value = value;
  }

  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  late StrowalletCardModel _strowalletCardModel;
  StrowalletCardModel get strowalletCardModel => _strowalletCardModel;

  /// True once the card API returned data. When the backend rejects the call
  /// (e.g. "Card Holder Not Created Yet"), this stays false and the screen
  /// shows the create-card-holder state instead of crashing on the
  /// uninitialized late model (grey blank screen).
  RxBool hasCardData = false.obs;

  Future<StrowalletCardModel?> getStrowalletCardData() async {
    _isLoading.value = true;
    update();

    await StrowalletApiServices.strowalletCardInfoApi().then((value) {
      if (value != null) {
        _strowalletCardModel = value;
        hasCardData.value = true;
        _syncHolderState();

        if (_strowalletCardModel.data.myCards.isNotEmpty) {
          strowalletCardId.value =
              _strowalletCardModel.data.myCards.first.cardId;
        }
        _calculation();
      }
      update();
    }).catchError((onError) {
      log.e(onError);
    });

    _isLoading.value = false;
    update();
    return hasCardData.value ? _strowalletCardModel : null;
  }

  /// Keeps the create-holder vs buy-card mode in sync with the API's
  /// `strowallet_customer_info` flag and loads/prefills the form data.
  void _syncHolderState() {
    final bool exists = _strowalletCardModel.data.strowalletCustomerInfo;
    holderExists.value = exists;
    appBarTitle.value = exists ? Strings.createCard : Strings.createCardCustomer;
    if (exists) {
      if (cardHolder.value == null) getCardHolder();
    } else {
      prefillFormFromProfile();
    }
  }

  //>> with out loading
  Future<StrowalletCardModel?> getStrowalletCardInfo() async {
    update();

    await StrowalletApiServices.strowalletCardInfoApi().then((value) {
      if (value != null) {
        _strowalletCardModel = value;
        hasCardData.value = true;
        _syncHolderState();

        if (_strowalletCardModel.data.myCards.isNotEmpty) {
          strowalletCardId.value =
              _strowalletCardModel.data.myCards.first.cardId;
        }
        _calculation();
      }
      update();
    }).catchError((onError) {
      log.e(onError);
    });

    update();
    return hasCardData.value ? _strowalletCardModel : null;
  }

  ///  >>>>>> Start buyCard process
  final _isBuyCardLoading = false.obs;
  bool get isBuyCardLoading => _isBuyCardLoading.value;
  late CommonSuccessModel _buyCardModel;
  CommonSuccessModel get buyCardModel => _buyCardModel;

  Future<CommonSuccessModel?> buyCardProcess(context) async {
    _isBuyCardLoading.value = true;
    update();
    // Per the latest backend collection, buy-card only takes the amount and
    // the currency pair (holder details now live on the card holder).
    final data = _strowalletCardModel.data;
    Map<String, dynamic> inputBody = {
      "card_amount": fundAmountController.text,
      "currency": data.supportedCurrency.isNotEmpty
          ? data.supportedCurrency.first.currencyCode
          : data.baseCurr,
      "from_currency": data.userWallet.first.currency.code,
    };
    CommonSuccessModel? result;
    await StrowalletApiServices.strowalletBuyCardApi(body: inputBody)
        .then((value) {
      // null = API rejected (error snackbar already shown) — keep the form.
      if (value == null) return;
      result = value;
      _buyCardModel = value;
      StatusScreen.show(
        context: context,
        subTitle: Strings.yourCardSuccess.tr,
        onPressed: () {
          Get.offAllNamed(Routes.bottomNavBarScreen);
        },
      );
      update();
    }).catchError((onError) {
      log.e(onError);
      update();
    });
    _isBuyCardLoading.value = false;
    update();
    return result;
  }

  void _calculation() {
    CardCharge data = _strowalletCardModel.data.cardCharge;
    double amount = 0.0;

    if (fundAmountController.text.isNotEmpty) {
      try {
        amount = double.parse(fundAmountController.text);
      } catch (e) {
        // print('Error parsing double: $e');
      }
    }

    percentCharge.value = ((amount / 100) * data.percentCharge);
    totalCharge.value =
        double.parse(data.fixedCharge.toString()) + percentCharge.value;
    totalPay.value = amount + totalCharge.value;
  }

  String getDay(String value) {
    DateTime startDate = DateTime.parse(value);
    var date = DateFormat('dd').format(startDate);
    return date.toString();
  }

  String getMonth(String value) {
    DateTime startDate = DateTime.parse(value);
    var date = DateFormat('MMMM').format(startDate);
    return date.toString();
  }

  // flutterwave make card default options
  final _isMakeDefaultLoading = false.obs;

  bool get isMakeDefaultLoading => _isMakeDefaultLoading.value;

  late CommonSuccessModel _cardDefaultModel;

  CommonSuccessModel get cardDefaultModel => _cardDefaultModel;

  // ------------------------------API Function---------------------------------
  //
  Future<CommonSuccessModel> makeCardDefaultProcess(String cardId) async {
    _isMakeDefaultLoading.value = true;
    Map<String, dynamic> inputBody = {'card_id': cardId};

    update();

    await StrowalletApiServices.strowalletCardMakeOrRemoveDefaultApi(
            body: inputBody)
        .then((value) {
      _cardDefaultModel = value!;
      getStrowalletCardData();
      update();
    }).catchError((onError) {
      log.e(onError);
    });

    _isMakeDefaultLoading.value = false;
    update();
    return _cardDefaultModel;
  }

  /// Card holder (per latest backend collection the create form is static:
  /// POST store/card-holder with fixed fields; GET get/card-holder returns
  /// the stored holder for prefill/edit and 400s until one exists).
  final _isCreateCardInfoLoading = false.obs;
  bool get isCreateCardInfoLoading => _isCreateCardInfoLoading.value;

  /// Whether a card holder exists — mirrors `strowallet_customer_info`
  /// from the my-cards API and drives create-holder vs buy-card mode.
  RxBool holderExists = false.obs;

  Rxn<StrowalletCardHolder> cardHolder = Rxn<StrowalletCardHolder>();

  /// id_type values accepted by POST store/card-holder.
  final List<Map<String, String>> idTypeList = [
    {'name': 'Passport', 'slug': 'passport'},
    {'name': 'National ID', 'slug': 'national_id'},
  ];
  final RxString selectedIdTypeName = 'Passport'.obs;
  final RxString selectedIdTypeSlug = 'passport'.obs;

  /// Country shown in the searchable picker; kept in sync with
  /// [countryController], which holds the value POSTed to the backend.
  final RxString selectedCountryName = ''.obs;

  Future<StrowalletCardHolderModel?> getCardHolder() async {
    return RequestProcess().request<StrowalletCardHolderModel>(
      fromJson: StrowalletCardHolderModel.fromJson,
      apiEndpoint: ApiEndpoint.strowalletCardInfo,
      isLoading: _isCreateCardInfoLoading,
      onSuccess: (value) {
        if (value == null) return;
        cardHolder.value = value.cardHolder;
        _prefillFormFrom(value.cardHolder);
      },
    );
  }

  void _prefillFormFrom(StrowalletCardHolder holder) {
    cardHolderNameController.text = holder.name;
    firstNameController.text = holder.firstName;
    lastNameController.text = holder.lastName;
    dateOfBirthController.text = holder.dob;
    idNumberController.text = holder.idNumber;
    emailController.text = holder.email;
    lineController.text = holder.line1;
    cityController.text = holder.city;
    stateController.text = holder.state;
    zipcodeController.text = holder.postalCode;
    // Stored holders hold ISO3 (the only value store/card-holder accepts —
    // the provider rejects names with "The selected country is invalid."),
    // but legacy rows may still hold a plain name — normalize either way.
    final String holderIso3 =
        CountryIso.toIso3(holder.country) ?? holder.country;
    countryController.text = holderIso3;
    if (holder.country.isNotEmpty) {
      // The picker resolves initialSelection by ISO2 or name, not ISO3.
      selectedCountryName.value =
          CountryIso.iso2FromIso3(holderIso3) ?? holder.country;
    }
    phoneController.text = holder.phone;
    final match = idTypeList.firstWhereOrNull(
      (item) => item['slug'] == holder.idType,
    );
    if (match != null) {
      selectedIdTypeName.value = match['name']!;
      selectedIdTypeSlug.value = match['slug']!;
    }
  }

  /// First-time defaults for the create-holder form, taken from the profile
  /// so the user only fills in what the backend can't already know.
  void prefillFormFromProfile() {
    final user = _hasDashboardUser ? _strowalletCardModel.data.user : null;
    if (firstNameController.text.isEmpty) {
      firstNameController.text =
          user?.firstname ?? updateProfileController.firstNameController.text;
    }
    if (lastNameController.text.isEmpty) {
      lastNameController.text =
          user?.lastname ?? updateProfileController.lastNameController.text;
    }
    if (emailController.text.isEmpty) {
      emailController.text =
          user?.email ?? updateProfileController.emailController.text;
    }
    if (phoneController.text.isEmpty) {
      phoneController.text = (user?.mobile ?? '').toString().isNotEmpty
          ? user!.mobile.toString()
          : updateProfileController.phoneController.text;
    }
    if (user != null) {
      if (cityController.text.isEmpty) {
        cityController.text = user.address.city;
      }
      if (stateController.text.isEmpty) {
        stateController.text = user.address.state;
      }
      if (countryController.text.isEmpty) {
        countryController.text = user.address.country;
      }
      if (zipcodeController.text.isEmpty) {
        zipcodeController.text = user.address.zip;
      }
      if (lineController.text.isEmpty) {
        lineController.text = user.address.address;
      }
    }
    // The picker needs a concrete selection, and the POST needs ISO3 (the
    // profile address holds a plain name) — resolve, defaulting to the US.
    final String? profileIso3 = CountryIso.toIso3(countryController.text);
    if (profileIso3 != null) {
      selectedCountryName.value = CountryIso.iso2FromIso3(profileIso3) ?? 'US';
      countryController.text = profileIso3;
    } else {
      selectedCountryName.value = 'US';
      countryController.text = 'USA';
    }
  }

  bool get _hasDashboardUser => hasCardData.value;

  String get _phoneCode {
    if (_hasDashboardUser &&
        _strowalletCardModel.data.user.mobileCode.toString().isNotEmpty) {
      return _strowalletCardModel.data.user.mobileCode.toString();
    }
    return updateProfileController.phoneCode.value;
  }

  /// Customer (card holder) create/update — POST store/card-holder.
  final _isCustomerCreateLoading = false.obs;
  bool get isCustomerCreateLoading => _isCustomerCreateLoading.value;

  late CommonSuccessModel _commonSuccessModel;
  CommonSuccessModel get commonSuccessModel => _commonSuccessModel;

  Future<CommonSuccessModel?> customerCreateProcess() async {
    final String fullName =
        '${firstNameController.text.trim()} ${lastNameController.text.trim()}'
            .trim();
    Map<String, dynamic> inputBody = {
      'name': cardHolderNameController.text.trim().isNotEmpty
          ? cardHolderNameController.text.trim()
          : fullName,
      'first_name': firstNameController.text.trim(),
      'last_name': lastNameController.text.trim(),
      'dob': dateOfBirthController.text.trim(),
      'id_type': selectedIdTypeSlug.value,
      'id_number': idNumberController.text.trim(),
      'email': emailController.text.trim(),
      'line1': lineController.text.trim(),
      'city': cityController.text.trim(),
      'state': stateController.text.trim(),
      'postal_code': zipcodeController.text.trim(),
      'country': countryController.text.trim(),
      'phone_code': _phoneCode,
      'phone': phoneController.text.trim(),
    };
    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.strowalletCreateCustomerURL,
      isLoading: _isCustomerCreateLoading,
      method: HttpMethod.POST,
      fieldList: listFieldName,
      pathList: listImagePath,
      showSuccessMessage: true,
      body: inputBody,
      onSuccess: (value) {
        if (value == null) return;
        _commonSuccessModel = value;
        // Newly picked images are uploaded — reset the selection.
        listFieldName.clear();
        listImagePath.clear();
        // Refresh both the card data (flips create → buy-card mode) and the
        // stored holder (so the summary tile / edit form show the new data).
        getStrowalletCardData();
        getCardHolder();
      },
    );
  }

  //
  void updateImageData(String fieldName, String imagePath) {
    if (listFieldName.contains(fieldName)) {
      int itemIndex = listFieldName.indexOf(fieldName);
      listImagePath[itemIndex] = imagePath;
    } else {
      listFieldName.add(fieldName);
      listImagePath.add(imagePath);
    }
    update();
  }

  String? getImagePath(String fieldName) {
    if (listFieldName.contains(fieldName)) {
      int itemIndex = listFieldName.indexOf(fieldName);
      return listImagePath[itemIndex];
    }
    return null;
  }
}
