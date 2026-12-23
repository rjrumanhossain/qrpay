
class CommonSuccessModel {
  CommonSuccessModel({
    required this.message,
    this.existUser,
  });

  Message message;

  /// Recipient details parsed defensively from `data.exist_user` when the
  /// response carries them (e.g. POST /user/send-money/exist). Stays null
  /// for every other endpoint that reuses this common model.
  ExistUser? existUser;

  factory CommonSuccessModel.fromJson(Map<String, dynamic> json) =>
      CommonSuccessModel(
        message: Message.fromJson(json["message"]),
        existUser: (json["data"] is Map && json["data"]["exist_user"] is Map)
            ? ExistUser.fromJson(
                Map<String, dynamic>.from(json["data"]["exist_user"]))
            : null,
      );

  Map<String, dynamic> toJson() => {
        "message": message.toJson(),
        if (existUser != null) "data": {"exist_user": existUser!.toJson()},
      };
}

class ExistUser {
  ExistUser({
    required this.fullname,
    required this.username,
    required this.email,
    required this.userImage,
    required this.kycVerified,
  });

  final String fullname;
  final String username;
  final String email;
  final String userImage;
  final dynamic kycVerified;

  factory ExistUser.fromJson(Map<String, dynamic> json) => ExistUser(
        fullname: json["fullname"] ?? '',
        username: json["username"] ?? '',
        email: json["email"] ?? '',
        userImage: json["userImage"] ?? '',
        kycVerified: json["kyc_verified"] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        "fullname": fullname,
        "username": username,
        "email": email,
        "userImage": userImage,
        "kyc_verified": kycVerified,
      };
}

class Message {
  Message({
    required this.success,
  });

  List<String> success;

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        success: List<String>.from(json["success"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "success": List<dynamic>.from(success.map((x) => x)),
      };
}
