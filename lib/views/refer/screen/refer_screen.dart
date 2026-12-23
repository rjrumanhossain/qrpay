import 'package:qrpay/base/utils/utils.dart';
import 'package:qrpay/base/widgets/widgets.dart';

import '../controller/refer_controller.dart';
import '../widget/account_level_card_widget.dart';
import '../widget/refer_code_card_widget.dart';
import '../widget/refer_stats_widget.dart';
import '../widget/referred_user_tile_widget.dart';

class ReferScreen extends StatelessWidget {
  ReferScreen({super.key});

  final controller = Get.put(ReferController());

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        appBar: const AppBarWidget(text: Strings.referral),
        body: Obx(
          () => controller.isLoading
              ? const ShimmerLoadingList()
              : RefreshIndicator(
                  onRefresh: () => controller.getReferData(),
                  child: _bodyWidget(context),
                ),
        ),
      ),
    );
  }

  ListView _bodyWidget(BuildContext context) {
    if (controller.referDataModel == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        children: [
          SizedBox(
            height: Dimensions.heightSize * 30,
            child: const NoDataWidget(),
          ),
        ],
      );
    }
    final data = controller.referDataModel!.data;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.marginSizeHorizontal * 0.9,
      ),
      children: [
        verticalSpace(Dimensions.marginSizeVertical * 0.8),
        ReferCodeCardWidget(referCode: data.basic.referCode),
        verticalSpace(Dimensions.marginSizeVertical * 0.7),
        ReferStatsWidget(
          totalRefers: data.basic.totalRefers,
          totalDeposit:
              '${data.basic.totalDeposit} ${data.basic.currencyCode}',
        ),
        verticalSpace(Dimensions.marginSizeVertical * 0.9),
        TitleHeading3Widget(
          text: Strings.accountLevels,
          fontWeight: FontWeight.w600,
        ),
        verticalSpace(Dimensions.heightSize * 0.8),
        ...data.accountLevels.map(
          (level) => AccountLevelCardWidget(
            level: level,
            currencyCode: data.basic.currencyCode,
          ),
        ),
        verticalSpace(Dimensions.marginSizeVertical * 0.5),
        TitleHeading3Widget(
          text: Strings.referredUsers,
          fontWeight: FontWeight.w600,
        ),
        verticalSpace(Dimensions.heightSize * 0.8),
        if (data.referUsers.isEmpty)
          SizedBox(
            height: Dimensions.heightSize * 15,
            child: const NoDataWidget(title: Strings.noReferredUsersYet),
          )
        else
          ...data.referUsers.map(
            (user) => ReferredUserTileWidget(user: user),
          ),
        verticalSpace(Dimensions.marginSizeVertical),
      ],
    );
  }
}
