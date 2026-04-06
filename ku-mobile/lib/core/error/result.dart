import 'failures.dart';

/// Result type for handling success and failure cases
class Result<T> {
  final T? _data;
  final Failure? _failure;

  const Result.success(T data) : _data = data, _failure = null;

  const Result.failure(Failure failure) : _failure = failure, _data = null;

  bool get isSuccess => _failure == null;
  bool get isFailure => _failure != null;

  T get data => _data as T;
  Failure get failure => _failure!;

  /// Pattern matching with fold (legacy support)
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onFailure,
  }) {
    if (isSuccess) {
      return onSuccess(_data as T);
    } else {
      return onFailure(_failure!);
    }
  }

  /// Pattern matching with when (freezed-style)
  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) error,
  }) {
    if (isSuccess) {
      return success(_data as T);
    } else {
      return error(_failure!);
    }
  }

  /// Maybe pattern matching
  R maybeWhen<R>({
    R Function(T data)? success,
    R Function(Failure failure)? error,
    required R Function() orElse,
  }) {
    if (isSuccess && success != null) {
      return success(_data as T);
    } else if (isFailure && error != null) {
      return error(_failure!);
    } else {
      return orElse();
    }
  }
}
