class SudoEditCustomerModel {
  Message message;
  Data data;

  SudoEditCustomerModel({
    required this.message,
    required this.data,
  });

  factory SudoEditCustomerModel.fromJson(Map<String, dynamic> json) =>
      SudoEditCustomerModel(
        message: Message.fromJson(json["message"] ?? {}),
        data: Data.fromJson(json["data"] ?? {}),
      );

  Map<String, dynamic> toJson() => {
        "message": message.toJson(),
        "data": data.toJson(),
      };
}

class Data {
  Map<String, dynamic> customer;
  List<SudoInputField> inputFields;

  Data({
    required this.customer,
    required this.inputFields,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        customer: json["customer"] == null
            ? {}
            : Map<String, dynamic>.from(json["customer"]),
        inputFields: json["input_fields"] == null
            ? []
            : List<SudoInputField>.from(
                json["input_fields"].map((x) => SudoInputField.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "customer": customer,
        "input_fields": List<dynamic>.from(inputFields.map((x) => x.toJson())),
      };
}

class SudoInputField {
  int id;
  String type;
  String fieldName;
  String labelName;
  String placeHolder;
  String value;
  bool isRequired;
  List<SudoFieldOption> options;

  SudoInputField({
    required this.id,
    required this.type,
    required this.fieldName,
    required this.labelName,
    required this.placeHolder,
    required this.value,
    required this.isRequired,
    required this.options,
  });

  factory SudoInputField.fromJson(Map<String, dynamic> json) => SudoInputField(
        id: json["id"] ?? 0,
        type: json["type"] ?? 'text',
        fieldName: json["field_name"] ?? '',
        labelName: json["label_name"] ?? '',
        placeHolder: json["place_holder"] ?? '',
        value: json["value"]?.toString() ?? '',
        isRequired: json["required"] == true || json["required"] == 1,
        options: json["options"] == null
            ? []
            : List<SudoFieldOption>.from(
                json["options"].map((x) => SudoFieldOption.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "field_name": fieldName,
        "label_name": labelName,
        "place_holder": placeHolder,
        "value": value,
        "required": isRequired,
        "options": List<dynamic>.from(options.map((x) => x.toJson())),
      };
}

class SudoFieldOption {
  dynamic id;
  String name;
  String value;
  bool selected;

  SudoFieldOption({
    required this.id,
    required this.name,
    required this.value,
    required this.selected,
  });

  factory SudoFieldOption.fromJson(Map<String, dynamic> json) =>
      SudoFieldOption(
        id: json["id"],
        name: json["name"] ?? '',
        value: json["value"]?.toString() ?? '',
        selected: json["selected"] == true || json["selected"] == 1,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "value": value,
        "selected": selected,
      };
}

class Message {
  List<String> success;

  Message({
    required this.success,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        success: json["success"] == null
            ? []
            : List<String>.from(json["success"].map((x) => x.toString())),
      );

  Map<String, dynamic> toJson() => {
        "success": List<dynamic>.from(success.map((x) => x)),
      };
}
