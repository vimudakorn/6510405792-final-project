import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/cart/data/models/response/cart_item_response.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/core/types/payment_type.dart';

part 'cart_response.freezed.dart';

@freezed
class CartResponse with _$CartResponse {
  const factory CartResponse({
    required int cartId,
    required int storeId,
    required String storeName,
    required StoreType storeType,
    required String storeImageUrl,
    required double storeLatitude,
    required double storeLongitude,
    required String storeAddress,
    required TransportType orderType,
    PaymentType? paymentType,
    required bool isOpen,
    @Default(0.0) double transportPrice,
    required List<CartItemResponse> cartItems,
    // Address snapshot fields
    required String snapshotContactName,
    required String snapshotContactPhoneNumber,
    required String snapshotAddressName,
    required String snapshotAddressLine1,
    String? snapshotAddressLine2,
    required String snapshotSubDistrict,
    required String snapshotDistrict,
    required String snapshotProvince,
    required String snapshotZipCode,
    required double snapshotLatitude,
    required double snapshotLongitude,
    String? snapshotNote,
  }) = _CartResponse;

  const CartResponse._();

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    return CartResponse(
      cartId: json['cart_id'] as int,
      storeId: json['store_id'] as int,
      storeName: json['store_name'] as String,
      storeType:
          StoreType.fromString(json['store_type'] as String?) ?? StoreType.both,
      storeImageUrl: json['store_image_url'] as String,
      storeLatitude: (json['store_latitude'] as num).toDouble(),
      storeLongitude: (json['store_longitude'] as num).toDouble(),
      storeAddress: json['store_address'] as String,
      orderType:
          TransportType.fromString(json['order_type'] as String?) ??
          TransportType.delivery,
      paymentType: PaymentType.fromString(json['payment_type'] as String?),
      isOpen: json['is_open'] as bool,
      transportPrice:
          (json['transport_price'] as num?)?.toDouble() ?? 0.0,
      cartItems:
          (json['cart_items'] as List<dynamic>?)
              ?.map(
                (item) =>
                    CartItemResponse.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      snapshotContactName: json['snapshot_contact_name'] as String,
      snapshotContactPhoneNumber:
          json['snapshot_contact_phone_number'] as String,
      snapshotAddressName: json['snapshot_address_name'] as String,
      snapshotAddressLine1: json['snapshot_address_line_1'] as String,
      snapshotAddressLine2: json['snapshot_address_line_2'] as String?,
      snapshotSubDistrict: json['snapshot_sub_district'] as String,
      snapshotDistrict: json['snapshot_district'] as String,
      snapshotProvince: json['snapshot_province'] as String,
      snapshotZipCode: json['snapshot_zip_code'] as String,
      snapshotLatitude: (json['snapshot_latitude'] as num).toDouble(),
      snapshotLongitude: (json['snapshot_longitude'] as num).toDouble(),
      snapshotNote: json['snapshot_note'] as String?,
    );
  }

  Cart toEntity() {
    return Cart(
      cartId: cartId,
      storeId: storeId,
      storeName: storeName,
      storeType: storeType,
      storeImageUrl: storeImageUrl,
      storeLatitude: storeLatitude,
      storeLongitude: storeLongitude,
      storeAddress: storeAddress,
      isOpen: isOpen,
      orderType: orderType,
      paymentType: paymentType,
      transportPrice: transportPrice,
      snapshotContactName: snapshotContactName,
      snapshotContactPhoneNumber: snapshotContactPhoneNumber,
      snapshotAddressName: snapshotAddressName,
      snapshotAddressLine1: snapshotAddressLine1,
      snapshotAddressLine2: snapshotAddressLine2,
      snapshotSubDistrict: snapshotSubDistrict,
      snapshotDistrict: snapshotDistrict,
      snapshotProvince: snapshotProvince,
      snapshotZipCode: snapshotZipCode,
      snapshotLatitude: snapshotLatitude,
      snapshotLongitude: snapshotLongitude,
      snapshotNote: snapshotNote,
      items: cartItems.map((e) => e.toEntity()).toList(),
    );
  }
}
