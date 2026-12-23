/// GET /user/strowallet-card/get/card-holder
///
/// Success shape (per latest backend collection — "Edit Card-Holder Info"):
/// { "message": {...}, "data": { "card_holder": { ... } } }
/// The endpoint returns 400 ("Card Holder Not Created Yet...") until a card
/// holder has been stored via POST /user/strowallet-card/store/card-holder.
class StrowalletCardHolderModel {
  final StrowalletCardHolder cardHolder;

  StrowalletCardHolderModel({required this.cardHolder});

  factory StrowalletCardHolderModel.fromJson(Map<String, dynamic> json) =>
      StrowalletCardHolderModel(
        cardHolder: StrowalletCardHolder.fromJson(json["data"]["card_holder"]),
      );

  Map<String, dynamic> toJson() => {
        "data": {"card_holder": cardHolder.toJson()},
      };
}

class StrowalletCardHolder {
  final String name;
  final String firstName;
  final String lastName;

  /// Normalized to `yyyy-MM-dd` — the format POST store/card-holder accepts.
  final String dob;
  final String idType;
  final String idNumber;
  final String email;
  final String line1;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final String phoneCode;
  final String phone;

  /// Resolved image URLs (fall back to a default avatar server-side).
  final String idImageUrl;
  final String faceImageUrl;

  StrowalletCardHolder({
    required this.name,
    required this.firstName,
    required this.lastName,
    required this.dob,
    required this.idType,
    required this.idNumber,
    required this.email,
    required this.line1,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    required this.phoneCode,
    required this.phone,
    required this.idImageUrl,
    required this.faceImageUrl,
  });

  factory StrowalletCardHolder.fromJson(Map<String, dynamic> json) =>
      StrowalletCardHolder(
        name: json["name"] ?? '',
        firstName: json["first_name"] ?? '',
        lastName: json["last_name"] ?? '',
        dob: _normalizeDate(json["dob"]),
        idType: json["id_type"] ?? '',
        idNumber: json["id_number"] ?? '',
        email: json["email"] ?? '',
        line1: json["line1"] ?? '',
        city: json["city"] ?? '',
        state: json["state"] ?? '',
        postalCode: json["postal_code"] ?? '',
        country: json["country"] ?? '',
        phoneCode: json["phone_code"] ?? '',
        phone: json["phone"] ?? '',
        idImageUrl: json["idImageData"] ?? '',
        faceImageUrl: json["faceImageData"] ?? '',
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "first_name": firstName,
        "last_name": lastName,
        "dob": dob,
        "id_type": idType,
        "id_number": idNumber,
        "email": email,
        "line1": line1,
        "city": city,
        "state": state,
        "postal_code": postalCode,
        "country": country,
        "phone_code": phoneCode,
        "phone": phone,
      };

  // Backend sends dob as an ISO timestamp ("1995-05-09T18:00:00.000000Z");
  // the store API validates a plain date.
  static String _normalizeDate(dynamic value) {
    if (value == null) return '';
    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) return value.toString();
    return "${parsed.year.toString().padLeft(4, '0')}-"
        "${parsed.month.toString().padLeft(2, '0')}-"
        "${parsed.day.toString().padLeft(2, '0')}";
  }
}
