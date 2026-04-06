import 'package:freezed_annotation/freezed_annotation.dart';

part 'lov_base.freezed.dart';

@freezed
class LovBase with _$LovBase {
  const factory LovBase({required String code, required String name}) =
      _LovBase;

  const LovBase._();

  @override
  String toString() => name;
}
