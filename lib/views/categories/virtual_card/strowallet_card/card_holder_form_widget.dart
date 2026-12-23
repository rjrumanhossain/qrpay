import '../../../../controller/categories/virtual_card/strowallet_card/strowallelt_info_controller.dart';
import '../../../../utils/basic_screen_imports.dart';
import '../../../../utils/country_iso.dart';
import '../../../../widgets/inputs/country_picker_input_widget.dart';
import '../../../../widgets/inputs/image_widget.dart';
import '../cardyfie_card/cardyfie_create_card_screen/widget/kyc_dynamic_dropdown.dart';

/// The static card-holder field set shared by the create flow and the
/// update-card-holder screen — POST store/card-holder takes exactly these
/// fields (the old dynamic customer_create_fields endpoint no longer exists).
class CardHolderFormFields extends StatelessWidget {
  const CardHolderFormFields({super.key, required this.controller});

  final VirtualStrowalletCardController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: crossStart,
      children: [
        _formField(
          label: Strings.firstName,
          hint: Strings.enterFirstName,
          controller: controller.firstNameController,
        ),
        _formField(
          label: Strings.lastName,
          hint: Strings.enterLastName,
          controller: controller.lastNameController,
        ),
        _formField(
          label: Strings.emailAddress,
          hint: Strings.enterEmailAddress,
          controller: controller.emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        _formField(
          label: Strings.phoneNumber,
          hint: Strings.enterPhoneNumber,
          controller: controller.phoneController,
          keyboardType: TextInputType.phone,
        ),
        _dateOfBirthField(context),
        _idTypeField(context),
        _formField(
          label: Strings.idNumber,
          hint: Strings.enterIdNumber,
          controller: controller.idNumberController,
        ),
        _formField(
          label: Strings.line1,
          hint: Strings.enterLine1,
          controller: controller.lineController,
        ),
        _formField(
          label: Strings.city,
          hint: Strings.city,
          controller: controller.cityController,
        ),
        _formField(
          label: Strings.state,
          hint: Strings.state,
          controller: controller.stateController,
        ),
        _formField(
          label: Strings.postalCode,
          hint: Strings.postalCode,
          controller: controller.zipcodeController,
        ),
        _countryField(context),
        verticalSpace(Dimensions.heightSize * 0.5),
        const ImageWidget(
          labelName: Strings.idImage,
          fieldName: 'id_image',
        ),
        verticalSpace(Dimensions.heightSize * 0.5),
        const ImageWidget(
          labelName: Strings.faceImage,
          fieldName: 'face_image',
        ),
      ],
    );
  }

  Widget _formField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.heightSize * 0.8),
      child: PrimaryInputWidget(
        controller: controller,
        label: label,
        hint: hint,
        keyboardType: keyboardType,
        isValidator: true,
      ),
    );
  }

  Widget _dateOfBirthField(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.heightSize * 0.8),
      child: GestureDetector(
        onTap: () async {
          final DateTime now = DateTime.now();
          DateTime? pickedDate = await showDatePicker(
            context: context,
            initialDate: DateTime(now.year - 20),
            firstDate: DateTime(1900),
            lastDate: now,
          );
          if (pickedDate != null) {
            // POST store/card-holder validates a plain yyyy-MM-dd date.
            controller.dateOfBirthController.text =
                "${pickedDate.year.toString().padLeft(4, '0')}-"
                "${pickedDate.month.toString().padLeft(2, '0')}-"
                "${pickedDate.day.toString().padLeft(2, '0')}";
          }
        },
        child: AbsorbPointer(
          child: PrimaryInputWidget(
            controller: controller.dateOfBirthController,
            label: Strings.dateOfBirth,
            hint: Strings.enterDateOfBirth,
            isValidator: true,
          ),
        ),
      ),
    );
  }

  // Searchable all-countries picker (same widget the profile screen uses);
  // the picked country lands in countryController as ISO3 — the only value
  // POST store/card-holder accepts (names/ISO2 fail card creation with
  // "The selected country is invalid.").
  Widget _countryField(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.heightSize * 0.8),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          const TitleHeading4Widget(
            text: Strings.country,
            fontWeight: FontWeight.w600,
          ),
          verticalSpace(Dimensions.marginBetweenInputTitleAndBox),
          Obx(
            () => ProfileCountryCodePickerWidget(
              // Re-create the picker whenever the prefilled country changes,
              // so initialSelection reflects the stored card holder.
              key: ValueKey(
                'card-holder-country-${controller.selectedCountryName.value}',
              ),
              initialSelection: controller.selectedCountryName.value.isNotEmpty
                  ? controller.selectedCountryName.value
                  : 'US',
              onChanged: (value) {
                final String iso2 = (value.code ?? '').toString();
                controller.countryController.text =
                    CountryIso.iso3FromIso2(iso2) ?? iso2;
                controller.selectedCountryName.value = value.name.toString();
              },
              controller: controller.countryController,
            ),
          ),
        ],
      ),
    );
  }

  Widget _idTypeField(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.heightSize * 0.8),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          const TitleHeading4Widget(
            text: Strings.idType,
            fontWeight: FontWeight.w600,
          ),
          verticalSpace(Dimensions.marginBetweenInputTitleAndBox),
          KycDynamicDropDown(
            selectMethod: controller.selectedIdTypeName,
            itemsList: controller.idTypeList.map((e) => e['name']!).toList(),
            onChanged: (value) {
              controller.selectedIdTypeName.value = value!;
              final selectedItem = controller.idTypeList.firstWhere(
                (item) => item['name'] == value,
              );
              controller.selectedIdTypeSlug.value = selectedItem['slug']!;
            },
          ),
        ],
      ),
    );
  }
}
