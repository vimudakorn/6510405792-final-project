import 'package:freezed_annotation/freezed_annotation.dart';
import 'response_header.dart';

part 'response_vo.freezed.dart';

@freezed
class ResponseVo<T> with _$ResponseVo<T> {
  const factory ResponseVo({required ResponseHeader header, T? data}) =
      _ResponseVo<T>;

  const ResponseVo._();

  /// Check if response is successful
  bool get isSuccess => header.isSuccess;

  /// Check if response has error
  bool get hasError => header.hasError;

  /// Get error message if any
  String? get errorMessage => hasError ? header.message : null;

  /// Throw exception if response has error
  void throwExceptionIfError() {
    if (hasError) {
      throw Exception(header.message ?? 'Unknown error');
    }
  }

  /// Get data or throw exception if response has error
  T getDataOrThrow() {
    throwExceptionIfError();
    if (data == null) {
      throw Exception('Response data is null');
    }
    return data!;
  }

  /// Get data or return null if error or no data
  T? getDataOrNull() {
    return hasError ? null : data;
  }
}
