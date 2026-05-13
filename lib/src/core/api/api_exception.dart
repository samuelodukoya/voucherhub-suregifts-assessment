class AppException implements Exception {
  const AppException({required this.message, this.code, this.statusCode});

  final String message;
  final String? code;
  final int? statusCode;

  @override
  String toString() => message;
}

class UnauthorizedException extends AppException {
  const UnauthorizedException()
    : super(
        message: 'Your session has expired. Please sign in again.',
        code: 'unauthorized',
        statusCode: 401,
      );
}
