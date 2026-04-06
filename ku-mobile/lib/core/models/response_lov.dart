import 'package:freezed_annotation/freezed_annotation.dart';
import 'response_header.dart';
import 'lov_base.dart';

part 'response_lov.freezed.dart';

@freezed
class ResponseLov with _$ResponseLov {
  const factory ResponseLov({
    required ResponseHeader header,
    List<LovBase>? data,
  }) = _ResponseLov;

  const ResponseLov._();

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
  List<LovBase> getDataOrThrow() {
    throwExceptionIfError();
    return data ?? [];
  }

  /// Get data or return empty list if error or no data
  List<LovBase> getDataOrEmpty() {
    return hasError ? [] : (data ?? []);
  }

  /// Find LOV item by code
  LovBase? findByCode(String code) {
    return data?.firstWhere(
      (item) => item.code == code,
      orElse: () => throw StateError('LOV item with code $code not found'),
    );
  }

  /// Find LOV item by code or return null
  LovBase? findByCodeOrNull(String code) {
    try {
      return findByCode(code);
    } catch (e) {
      return null;
    }
  }

  /// Get all codes
  List<String> get codes => getDataOrEmpty().map((item) => item.code).toList();

  /// Get all names
  List<String> get names => getDataOrEmpty().map((item) => item.name).toList();

  /// Get data count
  int get count => data?.length ?? 0;

  /// Check if data is empty
  bool get isEmpty => count == 0;

  /// Check if data is not empty
  bool get isNotEmpty => count > 0;
}
