import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/routes/routes.dart';
import 'package:qrpay/utils/custom_color.dart';
import 'package:qrpay/utils/dimensions.dart';
import 'package:qrpay/utils/responsive_layout.dart';
import 'package:qrpay/widgets/appbar/appbar_widget.dart';
import 'package:qrpay/widgets/drawer/save_recipients_widget.dart';

import '../../backend/utils/status_data_widget.dart';
import '../../controller/drawer/all_recipient_controller.dart';
import '../../language/strings.dart';
import 'package:qrpay/widgets/shimmer/app_shimmer.dart';

class SaveRecipientScreen extends StatelessWidget {
  SaveRecipientScreen({super.key});

  final controller = Get.put(AllRecipientController());

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        floatingActionButton: FloatingActionButton(
            backgroundColor: CustomColor.primaryLightColor,
            elevation: 2,
            child: const Icon(
              Icons.add,
              color: CustomColor.whiteColor,
              size: 30,
            ),
            onPressed: () {
              Get.toNamed(Routes.addRecipientScreen);
            }),
        appBar: const AppBarWidget(
          text: Strings.savedReceipients,
        ),
        body: Obx(() => controller.isLoading
            ? const ShimmerLoadingList()
            : _bodyWidget(context)),
      ),
    );
  }

  Widget _bodyWidget(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => controller.getAllRecipientData(),
      child: controller.allRecepientData.data.recipients.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics()),
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: InkWell(
                    onTap: () {
                      Get.toNamed(Routes.addRecipientScreen);
                    },
                    child: const StatusDataWidget(
                      text: "No Recipient Found! Please Add First",
                      icon: Icons.person_add_alt,
                    ),
                  ),
                )
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics()),
              padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSize * 0.76),
              itemCount: controller.allRecepientData.data.recipients.length,
              itemBuilder: (context, index) {
                var data =
                    controller.allRecepientData.data.recipients[index].obs;
                return SaveRecipientWidget(
                  title: "${data.value.firstname} ${data.value.lastname}",
                  subTitle: data.value.mobile,
                  type: data.value.trxTypeName,
                  onTap: (value) {
                    Get.back();
                    if (value == "Remove Recipient") {
                      controller
                          .recipientDeleteApiProcess(
                              id: data.value.id.toString())
                          .then((value) =>
                              Get.offAllNamed(Routes.bottomNavBarScreen));
                    } else if (value == "Edit Recipient") {
                      controller.recipientEditApiProcess(
                          id: data.value.id.toString());
                    } else if (value == "Send") {
                    } else {}
                  },
                );
              },
            ),
    );
  }
}
