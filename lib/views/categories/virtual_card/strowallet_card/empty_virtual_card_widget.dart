import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../utils/basic_screen_imports.dart';
import '../../../../widgets/others/app_network_image.dart';

/// Placeholder card shown before the user owns a virtual card — a clean,
/// on-brand mock card (chip, contactless mark, masked PAN, ghost values)
/// instead of raw "xxxx" strings in the live card layout.
class EmptyVirtualCardWidget extends StatelessWidget {
  const EmptyVirtualCardWidget({
    super.key,
    this.cardBgNetwork,
    this.siteLogo,
  });

  /// Branded card background from the backend; falls back to a forest
  /// gradient when missing.
  final String? cardBgNetwork;

  /// Site logo url shown top-right (falls back to nothing).
  final String? siteLogo;

  @override
  Widget build(BuildContext context) {
    final bool hasBg = (cardBgNetwork ?? '').isNotEmpty;
    return Container(
      height: MediaQuery.of(context).size.height * 0.22,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize,
        vertical: Dimensions.paddingSize * 0.7,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.3),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1D3FC7), Color(0xFF050A1F)],
        ),
        image: hasBg
            ? DecorationImage(
                image: CachedNetworkImageProvider(cardBgNetwork!),
                fit: BoxFit.cover,
                // Keep the branded texture but soften it so the ghost
                // content reads clearly.
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: 0.25),
                  BlendMode.darken,
                ),
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _chipWidget(),
              horizontalSpace(Dimensions.widthSize * 0.8),
              Icon(
                Icons.contactless_outlined,
                color: CustomColor.whiteColor.withValues(alpha: 0.75),
                size: Dimensions.iconSizeDefault * 1.1,
              ),
              const Spacer(),
              if ((siteLogo ?? '').isNotEmpty)
                AppNetworkImage(
                  url: siteLogo!,
                  color: CustomColor.whiteColor,
                  height: Dimensions.heightSize * 1.4,
                  fit: BoxFit.contain,
                ),
            ],
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '••••   ••••   ••••   ••••',
              maxLines: 1,
              style: GoogleFonts.plusJakartaSans(
                fontSize: Dimensions.headingTextSize3,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
                color: CustomColor.whiteColor.withValues(alpha: 0.9),
              ),
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: _ghostValueWidget(
                  value: '••/••',
                  label: Strings.expiryDate,
                ),
              ),
              Expanded(
                child: _ghostValueWidget(
                  value: '•••••',
                  label: Strings.availabeBlance,
                  alignEnd: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // The gold EMV chip — a simple two-tone rounded rectangle reads as a
  // real card without needing an asset.
  Widget _chipWidget() {
    return Container(
      width: Dimensions.widthSize * 3.4,
      height: Dimensions.heightSize * 1.5,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE8C976), Color(0xFFB98F3E)],
        ),
        borderRadius: BorderRadius.circular(Dimensions.radius * 0.6),
      ),
      child: Center(
        child: Container(
          width: Dimensions.widthSize * 2.1,
          height: Dimensions.heightSize * 0.8,
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFF8A6A2C),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(Dimensions.radius * 0.4),
          ),
        ),
      ),
    );
  }

  Widget _ghostValueWidget({
    required String value,
    required String label,
    bool alignEnd = false,
  }) {
    return Column(
      crossAxisAlignment: alignEnd ? crossEnd : crossStart,
      children: [
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: Dimensions.headingTextSize4,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: CustomColor.whiteColor.withValues(alpha: 0.85),
          ),
        ),
        verticalSpace(Dimensions.heightSize * 0.15),
        TitleHeading4Widget(
          color: CustomColor.whiteColor.withValues(alpha: 0.55),
          fontWeight: FontWeight.w500,
          fontSize: Dimensions.headingTextSize5,
          text: label,
          maxLines: 1,
        ),
      ],
    );
  }
}
