import 'dart:convert';

ReferDataModel referDataModelFromJson(String str) =>
    ReferDataModel.fromJson(json.decode(str));

String referDataModelToJson(ReferDataModel data) => json.encode(data.toJson());

class ReferDataModel {
  final Message message;
  final Data data;

  ReferDataModel({
    required this.message,
    required this.data,
  });

  factory ReferDataModel.fromJson(Map<String, dynamic> json) => ReferDataModel(
        message: Message.fromJson(json["message"]),
        data: Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message.toJson(),
        "data": data.toJson(),
      };
}

class Message {
  final List<String> success;

  Message({
    required this.success,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        success: List<String>.from(json["success"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "success": List<dynamic>.from(success.map((x) => x)),
      };
}

class Data {
  final Basic basic;
  final List<AccountLevel> accountLevels;
  final List<Map<String, dynamic>> referUsers;

  Data({
    required this.basic,
    required this.accountLevels,
    required this.referUsers,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        basic: Basic.fromJson(json["basic"]),
        accountLevels: List<AccountLevel>.from((json["account_levels"] ?? [])
            .map((x) => AccountLevel.fromJson(x))),
        referUsers: List<Map<String, dynamic>>.from((json["refer_users"] ?? [])
            .map((x) => Map<String, dynamic>.from(x))),
      );

  Map<String, dynamic> toJson() => {
        "basic": basic.toJson(),
        "account_levels":
            List<dynamic>.from(accountLevels.map((x) => x.toJson())),
        "refer_users": List<dynamic>.from(referUsers.map((x) => x)),
      };
}

class Basic {
  final String totalDeposit;
  final String totalRefers;
  final String currencyCode;
  final String referCode;

  Basic({
    required this.totalDeposit,
    required this.totalRefers,
    required this.currencyCode,
    required this.referCode,
  });

  factory Basic.fromJson(Map<String, dynamic> json) => Basic(
        totalDeposit: json["total_deposit"]?.toString() ?? "0.00",
        totalRefers: json["total_refers"]?.toString() ?? "0",
        currencyCode: json["currency_code"]?.toString() ?? "",
        referCode: json["refer_code"]?.toString() ?? "",
      );

  Map<String, dynamic> toJson() => {
        "total_deposit": totalDeposit,
        "total_refers": totalRefers,
        "currency_code": currencyCode,
        "refer_code": referCode,
      };
}

class AccountLevel {
  final int id;
  final String title;
  final num referUser;
  final num depositAmount;
  final num commission;
  final bool isDefault;
  final bool active;

  AccountLevel({
    required this.id,
    required this.title,
    required this.referUser,
    required this.depositAmount,
    required this.commission,
    required this.isDefault,
    required this.active,
  });

  factory AccountLevel.fromJson(Map<String, dynamic> json) => AccountLevel(
        id: num.tryParse(json["id"]?.toString() ?? '')?.toInt() ?? 0,
        title: json["title"]?.toString() ?? "",
        referUser: num.tryParse(json["refer_user"]?.toString() ?? '') ?? 0,
        depositAmount:
            num.tryParse(json["deposit_amount"]?.toString() ?? '') ?? 0,
        commission: num.tryParse(json["commission"]?.toString() ?? '') ?? 0,
        isDefault: json["default"] == true || json["default"] == 1,
        active: json["active"] == true || json["active"] == 1,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "refer_user": referUser,
        "deposit_amount": depositAmount,
        "commission": commission,
        "default": isDefault,
        "active": active,
      };
}
