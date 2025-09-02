import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

class ServerFailure extends Failure {
  const ServerFailure(String message, {int? code}) : super(message, code: code);
}

class NetworkFailure extends Failure {
  const NetworkFailure(String message, {int? code}) : super(message, code: code);
}

class CacheFailure extends Failure {
  const CacheFailure(String message, {int? code}) : super(message, code: code);
}

class ValidationFailure extends Failure {
  const ValidationFailure(String message, {int? code}) : super(message, code: code);
}

class AuthenticationFailure extends Failure {
  const AuthenticationFailure(String message, {int? code}) : super(message, code: code);
}

class AuthorizationFailure extends Failure {
  const AuthorizationFailure(String message, {int? code}) : super(message, code: code);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(String message, {int? code}) : super(message, code: code);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure(String message, {int? code}) : super(message, code: code);
}

class UnknownFailure extends Failure {
  const UnknownFailure(String message, {int? code}) : super(message, code: code);
}

// Extension to convert exceptions to failures
extension ExceptionToFailure on Exception {
  Failure toFailure() {
    if (this is NetworkException) {
      return NetworkFailure(toString());
    } else if (this is ServerException) {
      return ServerFailure(toString());
    } else if (this is CacheException) {
      return CacheFailure(toString());
    } else if (this is ValidationException) {
      return ValidationFailure(toString());
    } else if (this is AuthenticationException) {
      return AuthenticationFailure(toString());
    } else if (this is AuthorizationException) {
      return AuthorizationFailure(toString());
    } else if (this is NotFoundException) {
      return NotFoundFailure(toString());
    } else if (this is TimeoutException) {
      return TimeoutFailure(toString());
    } else {
      return UnknownFailure(toString());
    }
  }
}

// Custom exceptions
class NetworkException implements Exception {
  final String message;
  const NetworkException(this.message);
  
  @override
  String toString() => 'NetworkException: $message';
}

class ServerException implements Exception {
  final String message;
  final int? statusCode;
  const ServerException(this.message, {this.statusCode});
  
  @override
  String toString() => 'ServerException: $message${statusCode != null ? ' (Status: $statusCode)' : ''}';
}

class CacheException implements Exception {
  final String message;
  const CacheException(this.message);
  
  @override
  String toString() => 'CacheException: $message';
}

class ValidationException implements Exception {
  final String message;
  final Map<String, List<String>>? errors;
  const ValidationException(this.message, {this.errors});
  
  @override
  String toString() => 'ValidationException: $message';
}

class AuthenticationException implements Exception {
  final String message;
  const AuthenticationException(this.message);
  
  @override
  String toString() => 'AuthenticationException: $message';
}

class AuthorizationException implements Exception {
  final String message;
  const AuthorizationException(this.message);
  
  @override
  String toString() => 'AuthorizationException: $message';
}

class NotFoundException implements Exception {
  final String message;
  const NotFoundException(this.message);
  
  @override
  String toString() => 'NotFoundException: $message';
}

class TimeoutException implements Exception {
  final String message;
  const TimeoutException(this.message);
  
  @override
  String toString() => 'TimeoutException: $message';
}
