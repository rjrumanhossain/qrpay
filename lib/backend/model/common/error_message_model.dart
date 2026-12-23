class ErrorResponse {
  ErrorResponse({
    required this.message,
  });

  late final Message message;

  ErrorResponse.fromJson(Map<String, dynamic> json) {
    message = Message.fromJson(json['message']);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['message'] = message.toJson();
    return data;
  }
}

class Message {
  Message({
    required this.error,
  });

  late final List<String> error;

  Message.fromJson(Map<String, dynamic> json) {
    // Handle null values gracefully. Provider-forwarded errors can arrive
    // nested (e.g. [["The selected country is invalid."]]) — flatten so the
    // real message reaches the snackbar instead of a parse crash.
    error = _flatten(json['error']);
  }

  static List<String> _flatten(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.expand(_flatten).toList();
    }
    return [value.toString()];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['error'] = error;
    return data;
  }
}
