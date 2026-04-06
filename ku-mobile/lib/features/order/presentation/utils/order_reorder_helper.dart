import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/providers/cart_provider.dart';
import 'package:mobile_app/core/types/payment_type.dart';
import 'package:mobile_app/features/address/data/datasources/address_local_datasource.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/features/cart/domain/repositories/cart_repository.dart'
    show CartRepository, CartItemAttributeValue;
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/entities/order_item.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';
import 'package:mobile_app/features/profile/data/datasources/profile_local_datasource.dart';

enum OrderReorderStatus {
  successAll,
  successPartial,
  noItems,
  missingStore,
  requireAddress,
  allFailed,
  cartNotFound,
  unexpectedError,
}

class OrderReorderResult {
  const OrderReorderResult({
    required this.status,
    this.successCount = 0,
    this.failedCount = 0,
  });

  final OrderReorderStatus status;
  final int successCount;
  final int failedCount;

  String get message {
    switch (status) {
      case OrderReorderStatus.successAll:
        return 'เพิ่มเมนูสำเร็จ $successCount รายการ';
      case OrderReorderStatus.successPartial:
        return 'เพิ่มเมนูสำเร็จ $successCount รายการ และข้าม $failedCount รายการที่เพิ่มไม่ได้';
      case OrderReorderStatus.noItems:
        return 'ไม่พบรายการเมนูในออเดอร์นี้';
      case OrderReorderStatus.missingStore:
        return 'ไม่สามารถระบุร้านค้าเพื่อเปิดตะกร้าได้';
      case OrderReorderStatus.requireAddress:
        return 'กรุณาเพิ่มที่อยู่ก่อน';
      case OrderReorderStatus.allFailed:
        return 'ไม่สามารถเพิ่มเมนูลงตะกร้าได้';
      case OrderReorderStatus.cartNotFound:
        return 'เพิ่มเมนูสำเร็จ $successCount รายการ แต่ไม่พบตะกร้าของร้าน';
      case OrderReorderStatus.unexpectedError:
        return 'เกิดข้อผิดพลาดระหว่างสั่งอีกครั้ง';
    }
  }
}

class OrderReorderHelper {
  static Future<OrderReorderResult> reorder({
    required BuildContext context,
    required WidgetRef ref,
    required Order order,
  }) async {
    try {
      final resolvedOrder = await _resolveOrderWithItems(order);
      final items = resolvedOrder.items ?? const <OrderItem>[];
      if (items.isEmpty) {
        return const OrderReorderResult(status: OrderReorderStatus.noItems);
      }

      final storeId = resolvedOrder.storeId ?? resolvedOrder.storeInfo?.storeId;
      if (storeId == null) {
        return const OrderReorderResult(
          status: OrderReorderStatus.missingStore,
        );
      }

      final payload = await _resolveCartPayload(ref, resolvedOrder);
      if (payload == null) {
        return const OrderReorderResult(
          status: OrderReorderStatus.requireAddress,
        );
      }

      final cartRepo = sl<CartRepository>();
      var successCount = 0;
      var failedCount = 0;
      for (final item in items) {
        final result = await cartRepo.addItemToCart(
          menuId: item.menuId,
          quantity: item.quantity,
          attributeValues: const <CartItemAttributeValue>[],
          additionalRequest: item.additionalRequest,
          orderType: resolvedOrder.orderType,
          paymentType: payload.paymentType,
          contactName: payload.contactName,
          contactPhoneNumber: payload.contactPhoneNumber,
          addressName: payload.addressName,
          addressLine1: payload.addressLine1,
          addressLine2: payload.addressLine2,
          subDistrict: payload.subDistrict,
          district: payload.district,
          province: payload.province,
          zipCode: payload.zipCode,
          latitude: payload.latitude,
          longitude: payload.longitude,
          note: payload.note,
        );

        result.when(
          success: (_) => successCount++,
          error: (_) => failedCount++,
        );
      }

      if (successCount == 0) {
        return const OrderReorderResult(status: OrderReorderStatus.allFailed);
      }

      await ref.read(cartControllerProvider.notifier).getCartItems();
      final refreshedCarts = ref.read(cartControllerProvider).valueOrNull ?? [];
      List<Cart> storeCarts = refreshedCarts
          .where((c) => c.storeId == storeId)
          .toList();
      if (storeCarts.isEmpty) {
        // Fallback to direct repository fetch in case provider state lags.
        final listResult = await cartRepo.listInCart();
        storeCarts = listResult.when(
          success: (carts) => carts.where((c) => c.storeId == storeId).toList(),
          error: (_) => <Cart>[],
        );
      }
      final cartForStore = storeCarts;
      if (cartForStore.isEmpty) {
        return OrderReorderResult(
          status: OrderReorderStatus.cartNotFound,
          successCount: successCount,
          failedCount: failedCount,
        );
      }
      final cartId = cartForStore.first.cartId;

      // Ensure cart-by-id state is fresh before any downstream screen reads it.
      ref.invalidate(cartByIdControllerProvider(cartId));
      await ref
          .read(cartByIdControllerProvider(cartId).notifier)
          .getCartById(cartId: cartId);

      if (context.mounted) {
        final router = GoRouter.of(context);
        router.go('/history');
        Future<void>.microtask(() {
          router.push('/order/checkout/$cartId');
        });
      }

      return OrderReorderResult(
        status: failedCount > 0
            ? OrderReorderStatus.successPartial
            : OrderReorderStatus.successAll,
        successCount: successCount,
        failedCount: failedCount,
      );
    } catch (_) {
      return const OrderReorderResult(
        status: OrderReorderStatus.unexpectedError,
      );
    }
  }

  static Future<Order> _resolveOrderWithItems(Order order) async {
    final hasItems = (order.items ?? const <OrderItem>[]).isNotEmpty;
    if (hasItems) return order;

    final orderRepo = sl<OrderRepository>();
    final detail = await orderRepo.findOrderDetail(orderId: order.orderId);
    return detail.when(success: (data) => data, error: (_) => order);
  }

  static Future<_ReorderPayload?> _resolveCartPayload(
    WidgetRef ref,
    Order order,
  ) async {
    final carts = ref.read(cartControllerProvider).valueOrNull;
    final storeId = order.storeId ?? order.storeInfo?.storeId;
    final storeCarts = storeId != null && carts != null
        ? carts.where((c) => c.storeId == storeId).toList()
        : <Cart>[];
    final cartForStore = storeCarts.isNotEmpty ? storeCarts.first : null;

    PaymentType? paymentType;
    String contactName;
    String contactPhoneNumber;
    String addressName;
    String addressLine1;
    String? addressLine2;
    String subDistrict;
    String district;
    String province;
    String zipCode;
    double latitude;
    double longitude;
    String? note;

    if (cartForStore != null) {
      paymentType = cartForStore.paymentType;
      contactName = cartForStore.snapshotContactName;
      contactPhoneNumber = cartForStore.snapshotContactPhoneNumber;
      addressName = cartForStore.snapshotAddressName;
      addressLine1 = cartForStore.snapshotAddressLine1;
      addressLine2 = cartForStore.snapshotAddressLine2;
      subDistrict = cartForStore.snapshotSubDistrict;
      district = cartForStore.snapshotDistrict;
      province = cartForStore.snapshotProvince;
      zipCode = cartForStore.snapshotZipCode;
      latitude = cartForStore.snapshotLatitude;
      longitude = cartForStore.snapshotLongitude;
      note = cartForStore.snapshotNote;
    } else {
      final orderRepo = sl<OrderRepository>();
      final orderResult = await orderRepo.findOrderHistoryPagination(
        page: 1,
        pageSize: 1,
        search: '',
        sortField: 'ordered_at',
        sortType: 'desc',
      );
      final latestOrder = orderResult.when(
        success: (paged) => paged.items.isNotEmpty ? paged.items.first : null,
        error: (_) => null,
      );
      paymentType = latestOrder?.paymentType ?? PaymentType.cash;

      final addressLocalDataSource = sl<AddressLocalDataSource>();
      final currentLocationAddress = await addressLocalDataSource
          .getCurrentLocationAddress();
      if (currentLocationAddress == null) {
        return null;
      }
      contactName = currentLocationAddress.contactName;
      contactPhoneNumber = currentLocationAddress.contactPhoneNumber;
      addressName = currentLocationAddress.addressName;
      addressLine1 = currentLocationAddress.addressLine1;
      addressLine2 = currentLocationAddress.addressLine2;
      subDistrict = currentLocationAddress.subDistrict;
      district = currentLocationAddress.district;
      province = currentLocationAddress.province;
      zipCode = currentLocationAddress.zipCode;
      latitude = currentLocationAddress.latitude;
      longitude = currentLocationAddress.longitude;
      note = currentLocationAddress.savedAddress?.note;
    }

    if (contactName.trim().isEmpty || contactPhoneNumber.trim().isEmpty) {
      final profileLocalDataSource = sl<ProfileLocalDataSource>();
      final profile = await profileLocalDataSource.getProfile();
      contactName = contactName.trim().isNotEmpty
          ? contactName
          : (profile?.fullName ?? '');
      contactPhoneNumber = contactPhoneNumber.trim().isNotEmpty
          ? contactPhoneNumber
          : (profile?.phoneNumber ?? '');
    }

    return _ReorderPayload(
      paymentType: paymentType,
      contactName: contactName,
      contactPhoneNumber: contactPhoneNumber,
      addressName: addressName,
      addressLine1: addressLine1,
      addressLine2: addressLine2,
      subDistrict: subDistrict,
      district: district,
      province: province,
      zipCode: zipCode,
      latitude: latitude,
      longitude: longitude,
      note: note,
    );
  }
}

class _ReorderPayload {
  const _ReorderPayload({
    required this.paymentType,
    required this.contactName,
    required this.contactPhoneNumber,
    required this.addressName,
    required this.addressLine1,
    required this.addressLine2,
    required this.subDistrict,
    required this.district,
    required this.province,
    required this.zipCode,
    required this.latitude,
    required this.longitude,
    required this.note,
  });

  final PaymentType? paymentType;
  final String contactName;
  final String contactPhoneNumber;
  final String addressName;
  final String addressLine1;
  final String? addressLine2;
  final String subDistrict;
  final String district;
  final String province;
  final String zipCode;
  final double latitude;
  final double longitude;
  final String? note;
}
