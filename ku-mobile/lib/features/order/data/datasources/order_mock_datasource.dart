import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/models/pagination_base.dart';
import 'package:mobile_app/core/models/response_header.dart';
import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/order/data/datasources/order_datasource.dart';
import 'package:mobile_app/features/order/data/models/request/order_create_request.dart';
import 'package:mobile_app/features/order/data/models/request/order_status_update_request.dart';
import 'package:mobile_app/features/order/data/models/response/customer_info_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_cancel_behavior_option_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_detail_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_item_response.dart';
import 'package:mobile_app/features/order/data/models/response/store_info_response.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/core/types/payment_type.dart';
import 'package:mobile_app/core/types/transport_type.dart';

/// Mock implementation of OrderDatasource for testing and development
class OrderMockDatasource implements OrderDatasource {
  // Simulate network delay
  final Duration _delay = const Duration(milliseconds: 1200);

  // Mock order histories data
  List<OrderHistoryResponse> _generateMockOrderHistories() {
    return [
      // Pending orders (new orders)
      OrderHistoryResponse(
        orderId: 1,
        orderedAt: DateTime.now()
            .subtract(const Duration(minutes: 5))
            .toIso8601String(),
        storeName: 'ร้านอาหารไทยอร่อย',
        orderType: TransportType.delivery,
        totalPrice: 350.0,
        status: OrderStatus.pending,
        transportPrice: 30.0,
        shippingInfo:
            '123 ถนนพหลโยธิน แขวงลาดยาว เขตจตุจักร กรุงเทพมหานคร 10900',
      ),
      OrderHistoryResponse(
        orderId: 2,
        orderedAt: DateTime.now()
            .subtract(const Duration(minutes: 15))
            .toIso8601String(),
        storeName: 'พิซซ่าอิตาเลียน',
        orderType: TransportType.pickup,
        totalPrice: 450.0,
        status: OrderStatus.pending,
        transportPrice: 0.0,
        shippingInfo: 'สมชาย ใจดี',
      ),
      OrderHistoryResponse(
        orderId: 3,
        orderedAt: DateTime.now()
            .subtract(const Duration(minutes: 30))
            .toIso8601String(),
        storeName: 'ร้านกาแฟสไตล์',
        orderType: TransportType.delivery,
        totalPrice: 200.0,
        status: OrderStatus.pending,
        transportPrice: 25.0,
        shippingInfo:
            '456 ถนนสุขุมวิท แขวงคลองตัน เขตคลองตัน กรุงเทพมหานคร 10110',
      ),
      OrderHistoryResponse(
        orderId: 4,
        orderedAt: DateTime.now()
            .subtract(const Duration(hours: 1))
            .toIso8601String(),
        storeName: 'ร้านข้าวผัด',
        orderType: TransportType.delivery,
        totalPrice: 180.0,
        status: OrderStatus.pending,
        transportPrice: 20.0,
        shippingInfo: '789 ถนนสีลม แขวงสีลม เขตบางรัก กรุงเทพมหานคร 10500',
      ),
      // Finding rider orders (for rider_order_finding_page mock)
      OrderHistoryResponse(
        orderId: 101,
        orderedAt: DateTime.now()
            .subtract(const Duration(minutes: 2))
            .toIso8601String(),
        storeName: 'ร้านอาหารไทยอร่อย',
        orderType: TransportType.delivery,
        totalPrice: 320.0,
        status: OrderStatus.finding,
        transportPrice: 30.0,
        shippingInfo:
            '123 ถนนพหลโยธิน แขวงลาดยาว เขตจตุจักร กรุงเทพมหานคร 10900',
        storeInfo: const StoreInfoResponse(
          storeId: 1,
          storeName: 'ร้านอาหารไทยอร่อย',
          phoneNumber: '02-123-4567',
          address: '88/1 ถนนพหลโยธิน แขวงลาดยาว เขตจตุจักร กรุงเทพมหานคร 10900',
        ),
        customerInfo: const CustomerInfoResponse(
          customerId: 'cust-101',
          customerFullName: 'คุณสมหญิง ใจดี',
          customerPhoneNumber: '081-234-5678',
          shippingAddress:
              '123 ถนนพหลโยธิน แขวงลาดยาว เขตจตุจักร กรุงเทพมหานคร 10900',
          shippingAddressName: 'บ้าน',
        ),
      ),
      OrderHistoryResponse(
        orderId: 102,
        orderedAt: DateTime.now()
            .subtract(const Duration(minutes: 8))
            .toIso8601String(),
        storeName: 'พิซซ่าอิตาเลียน',
        orderType: TransportType.delivery,
        totalPrice: 520.0,
        status: OrderStatus.finding,
        transportPrice: 40.0,
        shippingInfo:
            '456 ถนนสุขุมวิท แขวงคลองตัน เขตคลองตัน กรุงเทพมหานคร 10110',
        storeInfo: const StoreInfoResponse(
          storeId: 2,
          storeName: 'พิซซ่าอิตาเลียน',
          phoneNumber: '02-987-6543',
          address: '199 ถนนสุขุมวิท แขวงคลองตัน เขตคลองตัน กรุงเทพมหานคร 10110',
        ),
        customerInfo: const CustomerInfoResponse(
          customerId: 'cust-102',
          customerFullName: 'คุณวิชัย รักดี',
          customerPhoneNumber: '089-111-2233',
          shippingAddress:
              '456 ถนนสุขุมวิท แขวงคลองตัน เขตคลองตัน กรุงเทพมหานคร 10110',
          shippingAddressName: 'ที่ทำงาน',
        ),
      ),
      OrderHistoryResponse(
        orderId: 103,
        orderedAt: DateTime.now()
            .subtract(const Duration(minutes: 18))
            .toIso8601String(),
        storeName: 'ร้านกาแฟสไตล์',
        orderType: TransportType.delivery,
        totalPrice: 150.0,
        status: OrderStatus.finding,
        transportPrice: 25.0,
        shippingInfo: '789 ถนนพระราม 4 แขวงสีลม เขตบางรัก กรุงเทพมหานคร 10500',
        storeInfo: const StoreInfoResponse(
          storeId: 3,
          storeName: 'ร้านกาแฟสไตล์',
          phoneNumber: '02-555-1234',
          address: '55 ถนนพระราม 4 แขวงสีลม เขตบางรัก กรุงเทพมหานคร 10500',
        ),
        customerInfo: const CustomerInfoResponse(
          customerId: 'cust-103',
          customerFullName: 'คุณมานะ ดี',
          customerPhoneNumber: '082-333-4455',
          shippingAddress:
              '789 ถนนพระราม 4 แขวงสีลม เขตบางรัก กรุงเทพมหานคร 10500',
          shippingAddressName: 'คอนโด',
        ),
      ),
      // Completed orders
      OrderHistoryResponse(
        orderId: 5,
        orderedAt: DateTime.now()
            .subtract(const Duration(days: 1))
            .toIso8601String(),
        storeName: 'ร้านอาหารไทยอร่อย',
        orderType: TransportType.delivery,
        totalPrice: 350.0,
        status: OrderStatus.completed,
        transportPrice: 30.0,
        shippingInfo:
            '123 ถนนพหลโยธิน แขวงลาดยาว เขตจตุจักร กรุงเทพมหานคร 10900',
      ),
      OrderHistoryResponse(
        orderId: 6,
        orderedAt: DateTime.now()
            .subtract(const Duration(days: 2))
            .toIso8601String(),
        storeName: 'พิซซ่าอิตาเลียน',
        orderType: TransportType.pickup,
        totalPrice: 450.0,
        status: OrderStatus.completed,
        transportPrice: 0.0,
        shippingInfo: 'สมชาย ใจดี',
      ),
      // Other status orders
      OrderHistoryResponse(
        orderId: 7,
        orderedAt: DateTime.now()
            .subtract(const Duration(days: 3))
            .toIso8601String(),
        storeName: 'ร้านกาแฟสไตล์',
        orderType: TransportType.delivery,
        totalPrice: 200.0,
        status: OrderStatus.delivering,
        transportPrice: 25.0,
        shippingInfo:
            '456 ถนนสุขุมวิท แขวงคลองตัน เขตคลองตัน กรุงเทพมหานคร 10110',
      ),
      OrderHistoryResponse(
        orderId: 8,
        orderedAt: DateTime.now()
            .subtract(const Duration(days: 4))
            .toIso8601String(),
        storeName: 'ร้านอาหารญี่ปุ่น',
        orderType: TransportType.delivery,
        totalPrice: 550.0,
        status: OrderStatus.preparing,
        transportPrice: 35.0,
        shippingInfo:
            '321 ถนนสุขุมวิท แขวงคลองตัน เขตคลองตัน กรุงเทพมหานคร 10110',
      ),
    ];
  }

  @override
  Future<ResponseVo<OrderHistoryDetailResponse>> createOrder({
    required OrderCreateRequest request,
  }) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock validation
    if (request.cartId <= 0) {
      return ResponseVo<OrderHistoryDetailResponse>(
        header: ResponseHeader(
          statusCode: 400,
          message: 'Cart ID is required',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Generate a new order ID (use timestamp as ID for uniqueness)
    final newOrderId = DateTime.now().millisecondsSinceEpoch;

    // Create mock order detail response
    final orderDetail = OrderHistoryDetailResponse(
      orderId: newOrderId,
      orderedAt: DateTime.now().toIso8601String(),
      customerInfo: CustomerInfoResponse(
        customerId: '550e8400-e29b-41d4-a716-446655440000',
        customerFullName: 'ผู้ใช้ทดสอบ',
        customerPhoneNumber: '0812345678',
        shippingAddress: '123 ถนนทดสอบ แขวงทดสอบ เขตทดสอบ กรุงเทพมหานคร 10110',
        shippingAddressName: 'ที่อยู่ทดสอบ',
      ),
      storeInfo: StoreInfoResponse(
        storeId: 1,
        storeName: 'ร้านทดสอบ',
        phoneNumber: '02-123-4567',
        address: '456 ถนนร้านทดสอบ',
      ),
      riderInfo: null,
      status: OrderStatus.pending,
      paymentType: PaymentType.cash,
      items: [
        OrderItemResponse(
          orderItemId: 1,
          menuId: 1,
          quantity: 1,
          snapshotMenuName: 'เมนูทดสอบ',
          snapshotMenuPrice: 100.0,
          snapshotMenuAttrValue: null,
          priceAtPurchase: 100.0,
          additionalRequest: null,
        ),
      ],
      transportPrice: 20.0,
      orderType: TransportType.delivery,
      snapshotLatitude: 13.7563,
      snapshotLongitude: 100.5018,
      riderLatitude: null,
      riderLongitude: null,
    );

    // Mock success response
    return ResponseVo<OrderHistoryDetailResponse>(
      header: ResponseHeader(
        statusCode: 201,
        message: 'Order created successfully',
        timestamp: DateTime.now(),
      ),
      data: orderDetail,
    );
  }

  @override
  Future<ResponseVo<void>> updateOrderStatus({
    required OrderStatusUpdateRequest request,
  }) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock validation
    if (request.orderId <= 0) {
      return ResponseVo<void>(
        header: ResponseHeader(
          statusCode: 400,
          message: 'Order ID is required',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Mock success response
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Order status updated successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponseList<OrderCancelBehaviorOptionResponse>>
  getCancelBehaviorOptions({
    required int orderId,
    required String type,
  }) async {
    await Future.delayed(_delay);
    final label = type == 'rider' ? 'ไรเดอร์' : 'ร้าน';
    return ResponseList<OrderCancelBehaviorOptionResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'success.operation_completed',
        timestamp: DateTime.now(),
      ),
      data: [
        OrderCancelBehaviorOptionResponse(
          code: 'mock_${type}_reason_1',
          title: 'เหตุผลทดสอบ ($label) 1',
          description: 'คำอธิบาย mock',
          actorRole: type,
          targetRole: 'user',
        ),
        OrderCancelBehaviorOptionResponse(
          code: 'mock_${type}_reason_2',
          title: 'เหตุผลทดสอบ ($label) 2',
          description: null,
          actorRole: type,
          targetRole: 'user',
        ),
      ],
    );
  }

  @override
  Future<ResponsePaging<OrderHistoryResponse>> findOrderHistoryPagination({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
    bool includeDetail = false,
    String? type,
  }) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Get all mock order histories
    var allOrders = _generateMockOrderHistories();

    // Apply search filter for status
    if (search.isNotEmpty) {
      // Parse search string to extract status
      // Format: "status=pending" or "store_id=1,status=pending"
      final statusMatch = RegExp(r'status=(\w+)').firstMatch(search);
      if (statusMatch != null) {
        final statusValue = statusMatch.group(1);
        final status = OrderStatus.fromString(statusValue);
        if (status != null) {
          allOrders = allOrders
              .where((order) => order.status == status)
              .toList();
        }
      }
      // TODO: Filter by store_id later (skip for now)
    }

    // Apply sorting
    if (sortField == 'created_at' || sortField == 'ordered_at') {
      // Support both 'created_at' and 'ordered_at' for backward compatibility
      allOrders.sort(
        (a, b) => sortType == 'asc'
            ? a.orderedAt.compareTo(b.orderedAt)
            : b.orderedAt.compareTo(a.orderedAt),
      );
    } else if (sortField == 'total_price') {
      allOrders.sort(
        (a, b) => sortType == 'asc'
            ? a.totalPrice.compareTo(b.totalPrice)
            : b.totalPrice.compareTo(a.totalPrice),
      );
    }

    // Calculate pagination (page is 1-based, so convert to 0-based index)
    final totalRows = allOrders.length;
    final totalPages = (totalRows / pageSize).ceil();
    final startIndex = (page - 1) * pageSize; // Convert 1-based to 0-based
    final endIndex = startIndex + pageSize;

    // Handle empty list or invalid pagination
    if (allOrders.isEmpty || startIndex >= allOrders.length) {
      return ResponsePaging<OrderHistoryResponse>(
        header: ResponseHeader(
          statusCode: 200,
          message: 'Order histories retrieved successfully',
          timestamp: DateTime.now(),
        ),
        data: [],
        pagination: PaginationBase(
          page: page,
          pageSize: pageSize,
          totalRow: totalRows,
          totalPage: totalPages,
        ),
      );
    }

    final paginatedOrders = allOrders.sublist(
      startIndex.clamp(0, allOrders.length),
      endIndex.clamp(0, allOrders.length),
    );

    // Mock success response
    return ResponsePaging<OrderHistoryResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Order histories retrieved successfully',
        timestamp: DateTime.now(),
      ),
      data: paginatedOrders,
      pagination: PaginationBase(
        page: page,
        pageSize: pageSize,
        totalRow: totalRows,
        totalAll: totalRows,
        totalPage: totalPages,
        sortField: sortField,
        sortType: sortType,
      ),
    );
  }

  @override
  Future<ResponseVo<OrderHistoryDetailResponse>> findOrderDetail({
    required int orderId,
    String? type,
  }) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock validation
    if (orderId <= 0) {
      return ResponseVo<OrderHistoryDetailResponse>(
        header: ResponseHeader(
          statusCode: 400,
          message: 'Order ID is required',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Mock order detail
    final orderDetail = OrderHistoryDetailResponse(
      orderId: orderId,
      orderedAt: DateTime.now()
          .subtract(const Duration(days: 1))
          .toIso8601String(),
      customerInfo: CustomerInfoResponse(
        customerId: '550e8400-e29b-41d4-a716-446655440000',
        customerFullName: 'สมชาย ใจดี',
        customerPhoneNumber: '0812345678',
        shippingAddress:
            '123 ถนนพหลโยธิน แขวงลาดยาว เขตจตุจักร กรุงเทพมหานคร 10900',
        shippingAddressName: 'บ้าน',
      ),
      storeInfo: StoreInfoResponse(
        storeId: 1,
        storeName: 'ร้านอาหารไทยอร่อย',
        phoneNumber: '02-123-4567',
        address: '123 ถนนพหลโยธิน แขวงลาดยาว เขตจตุจักร กรุงเทพมหานคร 10900',
      ),
      status: OrderStatus.completed,
      paymentType: PaymentType.cash,
      items: [
        OrderItemResponse(
          orderItemId: 1,
          menuId: 1,
          quantity: 2,
          snapshotMenuName: 'ข้าวผัดกุ้ง',
          snapshotMenuPrice: 120.0,
          snapshotMenuAttrValue: 'เผ็ดน้อย',
          priceAtPurchase: 120.0,
          additionalRequest: 'ไม่ใส่ผักชี',
        ),
        OrderItemResponse(
          orderItemId: 2,
          menuId: 2,
          quantity: 1,
          snapshotMenuName: 'ต้มยำกุ้ง',
          snapshotMenuPrice: 150.0,
          snapshotMenuAttrValue: null,
          priceAtPurchase: 150.0,
          additionalRequest: null,
        ),
      ],
      transportPrice: 30.0,
      orderType: TransportType.delivery,
      snapshotLatitude: 13.7563,
      snapshotLongitude: 100.5018,
      riderLatitude: null,
      riderLongitude: null,
    );

    // Mock success response
    return ResponseVo<OrderHistoryDetailResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Order detail retrieved successfully',
        timestamp: DateTime.now(),
      ),
      data: orderDetail,
    );
  }

  @override
  Future<ResponseVo<void>> updateRiderLocation({
    required String orderId,
    required double latitude,
    required double longitude,
  }) async {
    await Future.delayed(_delay);
    debugPrint(
      'Mock updateRiderLocation: orderId=$orderId lat=$latitude lng=$longitude',
    );
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Rider location updated',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }
}
