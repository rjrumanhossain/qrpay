import 'package:carousel_slider/carousel_slider.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pusher_beams/pusher_beams.dart';
import 'package:qrpay/backend/local_storage/local_storage.dart';
import 'package:qrpay/backend/model/pusher/pusher_beams_model.dart';
import 'package:qrpay/backend/services/api_endpoint.dart';
import 'package:qrpay/backend/services/pusher/pusher_api_services.dart';
import 'package:qrpay/utils/basic_screen_imports.dart';

import '../../backend/model/bottom_navbar_model/dashboard_model.dart';
import '../../backend/services/api_services.dart';
import '../../custom_assets/assets.gen.dart';
import '../../model/categories_model.dart';
import '../../routes/routes.dart';
import '../app_settings/app_settings_controller.dart';

class DashBoardController extends GetxController {
  List<CategoriesModel> categoriesData = [];
  final CarouselSliderController carouselController =
      CarouselSliderController();
  RxInt current = 0.obs;

  RxDouble percentCharge = 0.0.obs;
  RxDouble fixedCharge = 0.0.obs;
  RxDouble rate = 0.0.obs;
  RxDouble limitMin = 0.0.obs;
  RxDouble limitMax = 0.0.obs;

  RxBool isFirst = true.obs;
  RxBool isLoggedIn = true.obs;

  /// True when the last dashboard poll failed AND no data has been loaded
  /// yet — the screen shows a recoverable error state instead of crashing.
  RxBool dashboardStreamError = false.obs;
  bool _hasDashboardData = false;

  Stream<DashboardModel> getDashboardDataStream() async* {
    while (isLoggedIn.value) {
      await Future.delayed(Duration(seconds: isFirst.value ? 0 : 2));
      if (isLoggedIn.value) {
        // One failed poll must not kill the stream: an uncaught error here
        // terminates the async* generator, leaving the dashboard stuck on
        // the error state even after connectivity returns.
        try {
          DashboardModel data = await getDashboardData();
          Get.find<AppSettingsController>().getSplashAndOnboardData();
          isFirst.value = false;
          dashboardStreamError.value = false;
          yield data;
        } catch (e) {
          log.e(e);
          if (_hasDashboardData) {
            // Keep showing the last good data during flaky polls.
            yield _dashboardModel;
          } else {
            dashboardStreamError.value = true;
          }
        }
      }
    }
  }

  RxString pinCode = "".obs;
  RxBool pinStatus = false.obs;
  RxBool pinVerification = false.obs;

  /// Balance visibility toggle (eye icon on the dashboard). Persisted so the
  /// preference survives app restarts.
  static const String _balanceVisibleKey = 'balanceVisible';
  RxBool balanceVisible =
      ((GetStorage().read(_balanceVisibleKey) as bool?) ?? true).obs;

  void toggleBalanceVisibility() {
    balanceVisible.value = !balanceVisible.value;
    GetStorage().write(_balanceVisibleKey, balanceVisible.value);
  }

  final _isLoading = false.obs;

  bool get isLoading => _isLoading.value;
  late DashboardModel _dashboardModel;

  DashboardModel get dashBoardModel => _dashboardModel;

  Future<DashboardModel> getDashboardData() async {
    _isLoading.value = true;

    update();
    // calling  from api service
    await ApiServices.dashboardApi()
        .then((value) async {
          // Null (failed request) must reach the stream's catch — assigning
          // `value!` here would blow up with LateInitializationError later.
          if (value == null) {
            throw Exception('dashboard fetch failed');
          }
          _dashboardModel = value;
          _hasDashboardData = true;

          pinStatus.value = _dashboardModel.data.user.pinStatus;
          pinVerification.value = _dashboardModel.data.pinVerification;
          pinCode.value = _dashboardModel.data.user.pinCode.toString();
          final data = _dashboardModel.data.moduleAccess;
          if (LocalStorages.isPusherAuthentication() == false) {
            // Push setup must never block the dashboard (e.g. missing Firebase config).
            try {
              await PusherBeams.instance.start(
                _dashboardModel.data.pusherCredentials.instanceId,
              );
              LocalStorages.savePusherInstanceId(
                key: _dashboardModel.data.pusherCredentials.instanceId,
              );
              getPusherAuth();
            } catch (e) {
              debugPrint('Pusher Beams init skipped: $e');
            }
          }

          LocalStorages.saveCardType(
            cardName: _dashboardModel.data.activeVirtualSystem ?? '',
          );

          categoriesData.clear();

          if (data.sendMoney) {
            categoriesData.add(
              CategoriesModel(Assets.icon.send, Strings.send, () {
                Get.toNamed(Routes.moneyTransferScreen);
              }),
            );
          }

          if (data.receiveMoney) {
            categoriesData.add(
              CategoriesModel(Assets.icon.receive, Strings.receive, () {
                Get.toNamed(Routes.moneyReceiveScreen);
              }),
            );
          }

          if (data.remittanceMoney) {
            categoriesData.add(
              CategoriesModel(Assets.icon.remittance, Strings.remittance, () {
                Get.toNamed(Routes.remittanceScreen);
              }),
            );
          }

          if (data.addMoney) {
            categoriesData.add(
              CategoriesModel(Assets.icon.deposit, Strings.addMoney, () {
                Get.toNamed(Routes.addMoneyScreen);
              }),
            );
          }

          if (data.withdrawMoney) {
            categoriesData.add(
              CategoriesModel(Assets.icon.withdraw, Strings.withdraw, () {
                Get.toNamed(Routes.withdrawScreen);
              }),
            );
          }

          if (data.makePayment) {
            categoriesData.add(
              CategoriesModel(Assets.icon.receipt, Strings.makePayment, () {
                Get.toNamed(Routes.makePaymentScreen);
              }),
            );
          }

          if (data.virtualCard) {
            categoriesData.add(
              CategoriesModel(Assets.icon.virtualCard, Strings.virtualCard, () {
                Get.toNamed(Routes.virtualCardScreen);
              }),
            );
          }

          if (data.billPay) {
            categoriesData.add(
              CategoriesModel(Assets.icon.billPay, Strings.billPay, () {
                Get.toNamed(Routes.billPayScreen);
              }),
            );
          }

          if (data.mobileTopUp) {
            categoriesData.add(
              CategoriesModel(Assets.icon.mobileTopUp, Strings.mobileTopUp, () {
                Get.toNamed(Routes.mobileToUpScreen);
              }),
            );
          }

          if (data.payLink) {
            categoriesData.add(
              CategoriesModel(Assets.icon.paylink, Strings.payLink, () {
                Get.toNamed(Routes.paymentLogScreen);
              }),
            );
          }

          if (data.requestMoney) {
            categoriesData.add(
              CategoriesModel(
                Assets.icon.requestMoney2,
                Strings.requestMoney,
                () {
                  Get.toNamed(Routes.requestMoneyScreen);
                },
              ),
            );
          }

          // per latest backend collection agent money-out is gated by its own
          // money_out flag (was wrongly reusing request_money)
          if (data.moneyOut) {
            categoriesData.add(
              CategoriesModel(Assets.icon.agent, Strings.agentMoneyOut, () {
                Get.toNamed(Routes.agentMoneyOutScreen);
              }),
            );
          }

          if (data.giftCards) {
            categoriesData.add(
              CategoriesModel(Assets.icon.giftLog, Strings.giftCard, () {
                Get.toNamed(Routes.giftCardScreen);
              }),
            );
          }
          _isLoading.value = false;
          limitMin.value = _dashboardModel.data.cardReloadCharge.minLimit;
          limitMax.value = _dashboardModel.data.cardReloadCharge.maxLimit;
          percentCharge.value =
              _dashboardModel.data.cardReloadCharge.percentCharge;
          fixedCharge.value = _dashboardModel.data.cardReloadCharge.fixedCharge;
          _isLoading.value = false;
          update();
        })
        .catchError((onError) {
          log.e(onError);
        });
    update();
    return _dashboardModel;
  }

  // Register Pusher Beams
  final _isPusherBeamsLoading = false.obs;
  bool get isPusherBeamsLoading => _isPusherBeamsLoading.value;
  late PusherBeamsModel _pusherBeamsModel;

  PusherBeamsModel get pusherBeamsModel => _pusherBeamsModel;

  Future<PusherBeamsModel> getPusherAuth() async {
    _isPusherBeamsLoading.value = true;

    update();
    await PusherApiServices.getPusherBeamsAuth(LocalStorages.getId()!)
        .then((value) {
          _pusherBeamsModel = value!;
          getSecure();
          LocalStorages.savePusherAuthenticationKey(
            pusherAuthenticationKey: true,
          );
          _isPusherBeamsLoading.value = false;
          update();
        })
        .catchError((onError) {
          log.e(onError);
        });
    update();
    return _pusherBeamsModel;
  }

  Future<void> getSecure() async {
    final BeamsAuthProvider provider = BeamsAuthProvider()
      ..authUrl = ApiEndpoint.pusherBeamsAuthMain
      ..headers = {'Content-Type': 'application/json'}
      ..queryParams = {'user_id': LocalStorages.getId() ?? ""}
      ..credentials = 'omit';

    await PusherBeams.instance.setUserId(
      LocalStorages.getId() ?? "",
      provider,
      (error) => {if (error != null) {}},
    );
  }
}
