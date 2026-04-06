import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/cart/domain/entities/cart_item.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/core/types/payment_type.dart';

part 'cart.freezed.dart';

@freezed
class Cart with _$Cart {
  const factory Cart({
    required int cartId,
    required int storeId,
    required String storeName,
    required StoreType storeType,
    required String storeImageUrl,
    required double storeLatitude,
    required double storeLongitude,
    required String storeAddress,
    required bool isOpen,
    required TransportType orderType,
    PaymentType? paymentType,
    @Default(0.0) double transportPrice,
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
    required List<CartItem> items,
  }) = _Cart;

  const Cart._();
}
