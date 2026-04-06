import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_create_request.freezed.dart';

@freezed
class OrderCreateRequest with _$OrderCreateRequest {
  const factory OrderCreateRequest({
    required int cartId,
  }) = _OrderCreateRequest;

  const OrderCreateRequest._();

  Map<String, dynamic> toJson() {
    return {};
  }
}
