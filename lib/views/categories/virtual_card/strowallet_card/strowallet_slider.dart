import 'package:carousel_slider/carousel_slider.dart';

import '../../../../controller/categories/virtual_card/strowallet_card/strowallelt_info_controller.dart';
import '../../../../controller/navbar/dashboard_controller.dart';
import '../../../../utils/basic_screen_imports.dart';
import 'card_widget.dart';
import 'empty_virtual_card_widget.dart';

class StrowalletSlider extends StatelessWidget {
  StrowalletSlider({
    super.key,
  });
  final myCardController = Get.put(VirtualStrowalletCardController());
  final controller = Get.find<DashBoardController>();
  @override
  Widget build(BuildContext context) {
    var myCards = myCardController.strowalletCardModel.data.myCards;
    return myCards.isNotEmpty
        ? Obx(() {
            return Column(
              children: [
                CarouselSlider(
                  items: myCards.map((card) {
                    // Processing cards arrive without number/expiry — show
                    // masked placeholders so the card face reads as pending
                    // instead of half-rendered.
                    final data = myCardController.strowalletCardModel.data;
                    final String currency = data.supportedCurrency.isNotEmpty
                        ? data.supportedCurrency.first.currencyCode
                        : data.baseCurr;
                    final double balance =
                        double.tryParse(card.balance.toString()) ?? 0.0;
                    return Builder(
                      builder: (BuildContext context) {
                        return CardWidget(
                          cardNumber: card.cardNumber.isNotEmpty
                              ? card.cardNumber
                              : '••••  ••••  ••••  ••••',
                          expiryDate:
                              card.expiry.isNotEmpty ? card.expiry : '••/••',
                          balance:
                              '${balance.toStringAsFixed(2)} $currency',
                          validAt: card.expiry,
                          cvv: card.cvv,
                          logo: card.siteLogo,
                          status: card.cardStatus,
                          cardBgNetwork: data.cardBasicInfo.cardBg,
                        );
                      },
                    );
                  }).toList(),
                  carouselController: controller.carouselController,
                  options: CarouselOptions(
                    onPageChanged: (index, reason) {
                      controller.current.value = index;
                      myCardController.strowalletCardId.value =
                          myCards[index].cardId;
                      debugPrint(myCardController.strowalletCardId.value);
                      //! Custom Dot indicator State
                    },
                    height: MediaQuery.of(context).size.height * 0.28,
                    viewportFraction: 1,
                    initialPage: 0,
                    enableInfiniteScroll: true,
                    autoPlay: false,
                    aspectRatio: 17 / 9,
                    autoPlayInterval: const Duration(seconds: 5),
                    autoPlayAnimationDuration: const Duration(seconds: 2),
                    autoPlayCurve: Curves.fastOutSlowIn,
                    enlargeCenterPage: true,
                    scrollDirection: Axis.horizontal,
                  ),
                ),
                verticalSpace(Dimensions.heightSize),
                Row(
                  mainAxisAlignment: mainCenter,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.widthSize,
                        vertical: Dimensions.heightSize * 0.25,
                      ),
                      decoration: BoxDecoration(
                        color: Get.isDarkMode
                            ? CustomColor.whiteColor.withValues(alpha: 0.06)
                            : CustomColor.kDarkBlue,
                        borderRadius:
                            BorderRadius.circular(Dimensions.radius * 3),
                      ),
                      child: Row(
                        mainAxisSize: mainMin,
                        children: [
                          TitleHeading3Widget(
                            text: Strings.myCard,
                            fontWeight: FontWeight.w700,
                            color: Get.isDarkMode
                                ? CustomColor.brightGreenColor
                                : CustomColor.primaryLightColor,
                          ),
                          horizontalSpace(Dimensions.widthSize * 0.4),
                          TitleHeading3Widget(
                            text:
                                '${myCardController.strowalletCardModel.data.myCards.length}/${myCardController.strowalletCardModel.data.cardBasicInfo.cardCreateLimit}',
                            fontWeight: FontWeight.w700,
                            color: Get.isDarkMode
                                ? CustomColor.brightGreenColor
                                : CustomColor.primaryLightColor,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: myCardController.strowalletCardModel.data.myCards
                      .asMap()
                      .entries
                      .map((entry) {
                    return controller.current.value == entry.key
                        ? Container(
                            width: Dimensions.widthSize * 1,
                            height: Dimensions.heightSize * 0.6,
                            margin: EdgeInsets.only(
                              bottom: Dimensions.marginSizeVertical * 0.2,
                              left: Dimensions.marginSizeHorizontal * 0.2,
                              right: Dimensions.marginSizeHorizontal * 0.2,
                            ),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: CustomColor.primaryLightColor,
                            ))
                        : Container(
                            width: Dimensions.widthSize * 0.7,
                            height: Dimensions.heightSize * 0.5,
                            margin: EdgeInsets.only(
                              bottom: Dimensions.marginSizeVertical * 0.2,
                              left: Dimensions.marginSizeHorizontal * 0.2,
                              right: Dimensions.marginSizeHorizontal * 0.2,
                            ),
                            decoration: const BoxDecoration(
                              color: CustomColor.borderLightColor,
                              shape: BoxShape.circle,
                            ),
                          );
                  }).toList(),
                ),
              ],
            );
          })
        : Column(
            children: [
              EmptyVirtualCardWidget(
                cardBgNetwork: myCardController
                    .strowalletCardModel.data.cardBasicInfo.cardBg,
                siteLogo: myCardController
                    .strowalletCardModel.data.cardBasicInfo.siteLogo,
              ),
              verticalSpace(Dimensions.heightSize * 0.5),
              Row(
                mainAxisAlignment: mainCenter,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimensions.widthSize,
                      vertical: Dimensions.heightSize * 0.25,
                    ),
                    decoration: BoxDecoration(
                      color: Get.isDarkMode
                          ? CustomColor.whiteColor.withValues(alpha: 0.06)
                          : CustomColor.kDarkBlue,
                      borderRadius:
                          BorderRadius.circular(Dimensions.radius * 3),
                    ),
                    child: Row(
                      mainAxisSize: mainMin,
                      children: [
                        TitleHeading3Widget(
                          text: Strings.myCard,
                          fontWeight: FontWeight.w700,
                          color: Get.isDarkMode
                              ? CustomColor.brightGreenColor
                              : CustomColor.primaryLightColor,
                        ),
                        horizontalSpace(Dimensions.widthSize * 0.4),
                        TitleHeading3Widget(
                          text:
                              '${myCardController.strowalletCardModel.data.myCards.length}/${myCardController.strowalletCardModel.data.cardBasicInfo.cardCreateLimit}',
                          fontWeight: FontWeight.w700,
                          color: Get.isDarkMode
                              ? CustomColor.brightGreenColor
                              : CustomColor.primaryLightColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
  }
}
