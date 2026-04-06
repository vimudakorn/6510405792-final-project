import 'package:freezed_annotation/freezed_annotation.dart';
import 'response_header.dart';

part 'response_base.freezed.dart';

@freezed
class ResponseBase with _$ResponseBase {
  const factory ResponseBase({required ResponseHeader header}) = _ResponseBase;

  const ResponseBase._();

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
}
