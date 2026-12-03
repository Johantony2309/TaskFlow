abstract class TaskFailure implements Exception {
  final String message;
  const TaskFailure(this.message);
}

class UnknownFailure extends TaskFailure {
  const UnknownFailure(super.message);
}

class NetworkFailure extends TaskFailure {
  final String? code;
  const NetworkFailure(super.message, {this.code});
}

class ServerFailure extends TaskFailure {
  final String? code;
  const ServerFailure(super.message, {this.code});
}
