import 'package:freezed_annotation/freezed_annotation.dart';
import 'response_header.dart';

part 'response_list.freezed.dart';

@freezed
class ResponseList<T> with _$ResponseList<T> {
  const factory ResponseList({required ResponseHeader header, List<T>? data}) =
      _ResponseList<T>;

  const ResponseList._();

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
  List<T> getDataOrThrow() {
    throwExceptionIfError();
    return data ?? [];
  }

  /// Get data or return empty list if error or no data
  List<T> getDataOrEmpty() {
    return hasError ? [] : (data ?? []);
  }

  /// Get data count
  int get count => data?.length ?? 0;

  /// Check if data is empty
  bool get isEmpty => count == 0;

  /// Check if data is not empty
  bool get isNotEmpty => count > 0;
}
