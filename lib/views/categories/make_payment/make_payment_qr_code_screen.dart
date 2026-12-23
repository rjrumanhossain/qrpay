import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

import '../../../controller/categories/make_payment/make_payment_controller.dart';
import '../../../custom_assets/assets.gen.dart';
import '../../../language/strings.dart';
import '../../../routes/routes.dart';
import '../../../utils/custom_color.dart';
import '../../../utils/dimensions.dart';
import '../../../utils/responsive_layout.dart';
import '../../../widgets/appbar/appbar_widget.dart';
import '../../others/custom_image_widget.dart';

class MakePaymentQRCodeScreen extends StatefulWidget {
  const MakePaymentQRCodeScreen({
    super.key,
  });

  @override
  ScanScreenState createState() => ScanScreenState();
}

class ScanScreenState extends State<MakePaymentQRCodeScreen> {
  final qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  Barcode? barcode;
  RxBool isVisible = true.obs;
  // The scan stream can fire several times before the camera pauses —
  // navigate on the first valid read only.
  bool _navigated = false;
  final makePaymentController = Get.put(MakePaymentController());

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  // In order to get hot reload to work we need to pause the camera if the platform
  // is android, or resume the camera if the platform is iOS.
  @override
  void reassemble() async {
    super.reassemble();
    if (Platform.isAndroid) {
      await controller!.pauseCamera();
    } else if (Platform.isIOS) {
      controller!.resumeCamera();
    }
  }

  void readQr() async {
    if (barcode != null) {
      controller!.pauseCamera();
      controller!.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
          statusBarColor: CustomColor.primaryLightScaffoldBackgroundColor),
    );
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        appBar: const AppBarWidget(
          text: Strings.scanQR,
        ),
        body: _bodyWidget(context),
      ),
    );
  }

  // body widget containing all widget elements
  Center _bodyWidget(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 40,
            child: _scanQrCodeWidget(context),
          ),
          Positioned(
            bottom: 20,
            right: 5,
            left: 5,
            child: _iconButtonWidget(context),
          ),
        ],
      ),
    );
  }

  SizedBox _scanQrCodeWidget(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      child: _buildQrViewWidget(context),
    );
  }

  QRView _buildQrViewWidget(BuildContext context) {
    return QRView(
      key: qrKey,
      onQRViewCreated: onQRViewCreated,
      overlay: QrScannerOverlayShape(
          cutOutSize: MediaQuery.of(context).size.width * 0.6,
          borderWidth: 8,
          borderLength: 20,
          borderRadius: 10,
          borderColor: CustomColor.primaryLightColor),
    );
  }

  void onQRViewCreated(QRViewController? controller) {
    setState(() => this.controller = controller);
    // this.controller = controller;
    controller!.scannedDataStream.listen(_onScanned);
  }

  Future<void> _onScanned(Barcode barcode) async {
    if (_navigated) return;
    _navigated = true;
    this.barcode = barcode;
    await controller?.pauseCamera();

    // Resolve the QR server-side BEFORE navigating: a valid code carries the
    // merchant identity into the recreated make-payment screen; an invalid
    // one keeps the scanner open for a rescan (error snackbar already shown).
    final result = await makePaymentController
        .getCheckMerchantWithQrCodeData(barcode.code.toString());
    if (!mounted) return;
    if (result == null) {
      _navigated = false;
      await controller?.resumeCamera();
      return;
    }
    // Successful scan: rebuild the stack as dashboard > make payment so back
    // from the transaction page goes straight to the dashboard — the
    // scanner and the original entry page must not linger behind.
    Get.offAllNamed(Routes.bottomNavBarScreen);
    Get.toNamed(
      Routes.makePaymentScreen,
      arguments: {'qrCredentials': result.data.merchantMobile},
    );
  }

  Container _iconButtonWidget(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSize * 0.8),
      margin: EdgeInsets.only(
        bottom: Dimensions.marginSizeVertical,
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        GestureDetector(
          onTap: () {
            // Get.toNamed(Routes.moneyTransferScreen);
          },
          child: CircleAvatar(
            radius: 30,
            backgroundColor: CustomColor.primaryLightColor,
            child: CustomImageWidget(path: Assets.icon.scan),
          ),
        ),
      ]),
    );
  }
}
