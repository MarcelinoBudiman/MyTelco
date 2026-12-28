sealed class Result<F, T> {
  const Result();
}

final class Success<F, T> extends Result<F, T> {
  final T value;

  const Success(this.value);
}

final class Failure<F, T> extends Result<F, T> {
  final F error;

  const Failure(this.error);
}