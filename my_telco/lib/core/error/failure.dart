sealed class Failure {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Network Connection Failed.',
    String? code,
  ]) : super(code: code);
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'Session may be expired or unauthorized.',
    String? code,
  ]) : super(code: code);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([
    super.message = 'Resource not found.',
    String? code,
  ]) : super(code: code);
}

final class ConflictFailure extends Failure {

  final int? balanceIdr;
  final int? priceIdr;

  const ConflictFailure(
    super.message, {
      super.code,
      this.balanceIdr,
      this.priceIdr,
    });

}

final class ValidationFailure extends Failure {
  const ValidationFailure([
    super.message = 'Invalid Request.',
    String? code,
  ]) : super(code: code);
}

final class ServerFailure extends Failure {

final int? statusCode;

  const ServerFailure(
    super.message, {
    String? code,
    this.statusCode,
});
}

final class UnknownFailure extends Failure {
  const UnknownFailure([
    super.message = 'Something Went Wrong.',
    String? code,
  ]) : super(code: code);
}