import 'package:equatable/equatable.dart';

/// Base class for all typed failures in Cafind.
/// Using sealed-class pattern for exhaustive handling.
sealed class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

/// Network/HTTP failures from Dio
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Server responded with an error status code
class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure(super.message, {this.statusCode});

  @override
  List<Object> get props => [message, statusCode ?? 0];
}

/// No internet connection — TC-18: message must be in Indonesian
class ConnectionFailure extends Failure {
  const ConnectionFailure()
      : super('Tidak ada koneksi internet');
}

/// Request timed out — TC-19: message must be in Indonesian
class TimeoutFailure extends Failure {
  const TimeoutFailure()
      : super('Koneksi ke server terputus/timeout, silakan coba lagi');
}

/// Unexpected / unknown error
class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Terjadi kesalahan yang tidak terduga.']);
}

/// Data parsing / deserialization error
class ParseFailure extends Failure {
  const ParseFailure(super.message);
}
