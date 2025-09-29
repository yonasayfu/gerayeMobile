class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final Map<String, dynamic>? errors;
  final Map<String, dynamic>? meta;
  final Map<String, dynamic> raw;

  const ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.errors,
    this.meta,
    this.raw = const {},
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) {
    final successValue = json['success'];
    final success = successValue is bool ? successValue : true;
    final message = json['message']?.toString();
    final errors = json['errors'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(json['errors'] as Map)
        : null;
    final meta = json['meta'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : null;

    Object? candidate = json.containsKey('data') ? json['data'] : json;
    T? parsed;
    if (candidate != null) {
      parsed = _safeParse(candidate, fromJsonT, fallbackSource: json);
    }

    return ApiResponse<T>(
      success: success,
      message: message,
      data: parsed,
      errors: errors,
      meta: meta,
      raw: Map<String, dynamic>.from(json),
    );
  }

  static T? _safeParse<T>(
    Object? candidate,
    T Function(Object? json) fromJsonT, {
    required Map<String, dynamic> fallbackSource,
  }) {
    try {
      return fromJsonT(candidate);
    } catch (_) {
      try {
        return fromJsonT(fallbackSource);
      } catch (_) {
        return null;
      }
    }
  }

  factory ApiResponse.success({
    required T data,
    String? message,
    Map<String, dynamic>? meta,
  }) {
    return ApiResponse<T>(
      success: true,
      data: data,
      message: message,
      meta: meta,
    );
  }

  factory ApiResponse.error({
    required String message,
    Map<String, dynamic>? errors,
    Map<String, dynamic>? meta,
  }) {
    return ApiResponse<T>(
      success: false,
      message: message,
      errors: errors,
      meta: meta,
    );
  }

  bool get hasData => data != null;
  bool get hasErrors => errors != null && errors!.isNotEmpty;
  String get errorMessage => message ?? 'An error occurred';

  Map<String, List<String>> get validationErrors {
    if (!hasErrors) return {};
    final Map<String, List<String>> result = {};
    errors!.forEach((key, value) {
      if (value is List) {
        result[key] = value.map((item) => item.toString()).toList();
      } else {
        result[key] = [value.toString()];
      }
    });
    return result;
  }

  @override
  String toString() =>
      'ApiResponse{success: $success, message: $message, data: $data, errors: $errors}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApiResponse &&
          runtimeType == other.runtimeType &&
          success == other.success &&
          message == other.message &&
          data == other.data &&
          errors == other.errors;

  @override
  int get hashCode =>
      success.hashCode ^
      (message?.hashCode ?? 0) ^
      (data?.hashCode ?? 0) ^
      (errors?.hashCode ?? 0);
}
