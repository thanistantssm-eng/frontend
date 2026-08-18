class ApiException implements Exception {
  ApiException({
    required this.code,
    required this.message,
    required this.statusCode,
    this.details,
    this.requestId,
  });

  final String code;
  final String message;
  final int statusCode;
  final dynamic details;
  final String? requestId;

  bool get isUnauthorized => statusCode == 401;
  bool get isValidation => statusCode == 422;
  bool get isRateLimited => statusCode == 429;
  bool get isPlanRequired => statusCode == 402 || code == 'PLAN_REQUIRED';

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}
