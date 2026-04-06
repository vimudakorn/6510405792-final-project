import 'dart:async';
import 'package:mobile_app/core/models/response_header.dart';
import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/cart/data/datasources/cart_datasource.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_item_create_request.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_item_update_request.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_update_request.dart';
import 'package:mobile_app/features/cart/data/models/response/cart_item_attribute_value_response.dart';
import 'package:mobile_app/features/cart/data/models/response/cart_item_response.dart';
import 'package:mobile_app/features/cart/data/models/response/cart_response.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/core/types/payment_type.dart';

/// Mock implementation of CartDatasource for testing and development
class CartMockDatasource implements CartDatasource {
  // Simulate network delay
  final Duration _delay = const Duration(milliseconds: 800);

  // Mock cart data storage
  final List<CartItemResponse> _mockCartItems = [];

  // Generate mock cart items for store 1
  List<CartItemResponse> _generateMockCartItemsForStore1() {
    return [
      CartItemResponse(
        cartItemId: 1,
        menuId: 1,
        menuName: 'ข้าวผัดกุ้ง',
        menuPrice: 80.0,
        quantity: 2,
        cartItemAttributeValues: [
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 1,
            attributeValueId: 1,
            attributeValueTopic: 'เผ็ดน้อย',
            attributeValuePrice: 0.0,
            isActive: true,
          ),
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 2,
            attributeValueId: 2,
            attributeValueTopic: 'ไข่ดาว',
            attributeValuePrice: 20.0,
            isActive: true,
          ),
        ],
        additionalRequest: 'ไม่ใส่ผักชี',
      ),
      CartItemResponse(
        cartItemId: 2,
        menuId: 2,
        menuName: 'ต้มยำกุ้ง',
        menuPrice: 120.0,
        quantity: 1,
        cartItemAttributeValues: [
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 3,
            attributeValueId: 3,
            attributeValueTopic: 'เผ็ดมาก',
            attributeValuePrice: 0.0,
            isActive: true,
          ),
        ],
        additionalRequest: null,
      ),
      CartItemResponse(
        cartItemId: 3,
        menuId: 3,
        menuName: 'ผัดไทย',
        menuPrice: 90.0,
        quantity: 1,
        cartItemAttributeValues: [
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 4,
            attributeValueId: 4,
            attributeValueTopic: 'กุ้งสด',
            attributeValuePrice: 30.0,
            isActive: true,
          ),
        ],
        additionalRequest: 'ไม่ใส่ถั่วงอก',
      ),
    ];
  }

  // Generate mock cart items for store 2
  List<CartItemResponse> _generateMockCartItemsForStore2() {
    return [
      CartItemResponse(
        cartItemId: 4,
        menuId: 10,
        menuName: 'พิซซ่ามาร์เกอริต้า',
        menuPrice: 250.0,
        quantity: 1,
        cartItemAttributeValues: [
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 5,
            attributeValueId: 5,
            attributeValueTopic: 'ขนาดใหญ่',
            attributeValuePrice: 50.0,
            isActive: true,
          ),
        ],
        additionalRequest: 'เพิ่มชีส',
      ),
      CartItemResponse(
        cartItemId: 5,
        menuId: 11,
        menuName: 'สปาเก็ตตี้คาร์โบนารา',
        menuPrice: 180.0,
        quantity: 2,
        cartItemAttributeValues: [
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 6,
            attributeValueId: 6,
            attributeValueTopic: 'เส้นปกติ',
            attributeValuePrice: 0.0,
            isActive: true,
          ),
        ],
        additionalRequest: null,
      ),
    ];
  }

  // Generate mock cart items for store 3
  List<CartItemResponse> _generateMockCartItemsForStore3() {
    return [
      CartItemResponse(
        cartItemId: 6,
        menuId: 20,
        menuName: 'ลาเต้',
        menuPrice: 60.0,
        quantity: 2,
        cartItemAttributeValues: [
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 7,
            attributeValueId: 7,
            attributeValueTopic: 'ร้อน',
            attributeValuePrice: 0.0,
            isActive: true,
          ),
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 8,
            attributeValueId: 8,
            attributeValueTopic: 'หวานน้อย',
            attributeValuePrice: 0.0,
            isActive: true,
          ),
        ],
        additionalRequest: null,
      ),
      CartItemResponse(
        cartItemId: 7,
        menuId: 21,
        menuName: 'คาปูชิโน่',
        menuPrice: 65.0,
        quantity: 1,
        cartItemAttributeValues: [
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 9,
            attributeValueId: 9,
            attributeValueTopic: 'เย็น',
            attributeValuePrice: 0.0,
            isActive: true,
          ),
        ],
        additionalRequest: 'เพิ่มวิปครีม',
      ),
      CartItemResponse(
        cartItemId: 8,
        menuId: 22,
        menuName: 'เค้กช็อกโกแลต',
        menuPrice: 120.0,
        quantity: 1,
        cartItemAttributeValues: [],
        additionalRequest: null,
      ),
    ];
  }

  // Generate mock cart items for store 4 (many items)
  List<CartItemResponse> _generateMockCartItemsForStore4() {
    return [
      CartItemResponse(
        cartItemId: 9,
        menuId: 30,
        menuName: 'เบอร์เกอร์ชีส',
        menuPrice: 150.0,
        quantity: 3,
        cartItemAttributeValues: [
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 10,
            attributeValueId: 10,
            attributeValueTopic: 'ชุดใหญ่',
            attributeValuePrice: 50.0,
            isActive: true,
          ),
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 11,
            attributeValueId: 11,
            attributeValueTopic: 'เพิ่มเบคอน',
            attributeValuePrice: 30.0,
            isActive: true,
          ),
        ],
        additionalRequest: 'ไม่ใส่หัวหอม',
      ),
      CartItemResponse(
        cartItemId: 10,
        menuId: 31,
        menuName: 'เฟรนช์ฟรายส์',
        menuPrice: 80.0,
        quantity: 2,
        cartItemAttributeValues: [
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 12,
            attributeValueId: 12,
            attributeValueTopic: 'ขนาดใหญ่',
            attributeValuePrice: 40.0,
            isActive: true,
          ),
        ],
        additionalRequest: 'เพิ่มชีส',
      ),
      CartItemResponse(
        cartItemId: 11,
        menuId: 32,
        menuName: 'ไก่ทอด',
        menuPrice: 100.0,
        quantity: 5,
        cartItemAttributeValues: [
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 13,
            attributeValueId: 13,
            attributeValueTopic: 'เผ็ด',
            attributeValuePrice: 0.0,
            isActive: true,
          ),
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 14,
            attributeValueId: 14,
            attributeValueTopic: 'ไม่เผ็ด',
            attributeValuePrice: 0.0,
            isActive: false, // Inactive attribute
          ),
        ],
        additionalRequest: null,
      ),
      CartItemResponse(
        cartItemId: 12,
        menuId: 33,
        menuName: 'โค้ก',
        menuPrice: 40.0,
        quantity: 2,
        cartItemAttributeValues: [
          CartItemAttributeValueResponse(
            cartItemAttributeValueId: 15,
            attributeValueId: 15,
            attributeValueTopic: 'ขนาดใหญ่',
            attributeValuePrice: 20.0,
            isActive: true,
          ),
        ],
        additionalRequest: 'ใส่น้ำแข็งเยอะๆ',
      ),
      CartItemResponse(
        cartItemId: 13,
        menuId: 34,
        menuName: 'สลัดซีซาร์',
        menuPrice: 130.0,
        quantity: 1,
        cartItemAttributeValues: [],
        additionalRequest: 'ไม่ใส่แอนโชวี่',
      ),
    ];
  }

  @override
  Future<ResponseVo<void>> addItemToCart({
    required CartItemCreateRequest request,
  }) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock validation
    if (request.menuId <= 0) {
      return ResponseVo<void>(
        header: ResponseHeader(
          statusCode: 400,
          message: 'Menu ID is required',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    if (request.quantity <= 0) {
      return ResponseVo<void>(
        header: ResponseHeader(
          statusCode: 400,
          message: 'Quantity must be greater than 0',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Mock validation: check if attribute values are provided for required attributes
    if (request.attributeValues.isEmpty) {
      return ResponseVo<void>(
        header: ResponseHeader(
          statusCode: 400,
          message: 'Attribute values are required',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Simulate adding item to cart
    // In real implementation, this would add to the mock cart items list
    final newCartItem = CartItemResponse(
      cartItemId: _mockCartItems.length + 1,
      menuId: request.menuId,
      menuName: 'Menu ${request.menuId}', // Mock menu name
      menuPrice: 100.0, // Mock menu price
      quantity: request.quantity,
      cartItemAttributeValues: request.attributeValues
          .map(
            (attr) => CartItemAttributeValueResponse(
              cartItemAttributeValueId: attr.attributeValueId,
              attributeValueId: attr.attributeValueId,
              attributeValueTopic: 'Attribute ${attr.attributeValueId}',
              attributeValuePrice: 0.0,
              isActive: true,
            ),
          )
          .toList(),
      additionalRequest: request.additionalRequest,
    );

    _mockCartItems.add(newCartItem);

    // Mock success response
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 201,
        message: 'Item added to cart successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponseList<CartResponse>> listInCart() async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock success response - return list of carts with multiple stores
    // In real scenario, there might be multiple carts (one per store)
    final carts = [
      // Case 1: Normal cart with multiple items, delivery, both store type, with address line 2 and note
      CartResponse(
        cartId: 1,
        storeId: 1,
        storeName: 'ร้านอาหารไทยอร่อย',
        storeType: StoreType.both,
        storeImageUrl: 'https://example.com/store1.jpg',
        storeLatitude: 13.7563,
        storeLongitude: 100.5018,
        storeAddress:
            '123 ถนนสุขุมวิท แขวงคลองตัน เขตคลองตัน กรุงเทพมหานคร 10110',
        orderType: TransportType.delivery,
        paymentType: PaymentType.cash,
        isOpen: true,
        transportPrice: 25.0,
        cartItems: _mockCartItems.isNotEmpty
            ? _mockCartItems
            : _generateMockCartItemsForStore1(),
        snapshotContactName: 'สมชาย ใจดี',
        snapshotContactPhoneNumber: '0812345678',
        snapshotAddressName: 'บ้าน',
        snapshotAddressLine1: '123 ถนนสุขุมวิท',
        snapshotAddressLine2: 'หมู่บ้านสุขุมวิท 2',
        snapshotSubDistrict: 'คลองตัน',
        snapshotDistrict: 'คลองตัน',
        snapshotProvince: 'กรุงเทพมหานคร',
        snapshotZipCode: '10110',
        snapshotLatitude: 13.7563,
        snapshotLongitude: 100.5018,
        snapshotNote: 'กรุณาโทรก่อนมาถึง',
      ),
      // Case 2: Pickup order, pickup only store, with address line 2 and note
      CartResponse(
        cartId: 2,
        storeId: 2,
        storeName: 'พิซซ่าอิตาเลียน',
        storeType: StoreType.pickupOnly,
        storeImageUrl: 'https://example.com/store2.jpg',
        storeLatitude: 13.7563,
        storeLongitude: 100.5018,
        storeAddress: '456 ถนนสีลม แขวงสีลม เขตบางรัก กรุงเทพมหานคร 10500',
        orderType: TransportType.pickup,
        paymentType: PaymentType.promptPay,
        isOpen: true,
        transportPrice: 0.0,
        cartItems: _generateMockCartItemsForStore2(),
        snapshotContactName: 'สมหญิง รักดี',
        snapshotContactPhoneNumber: '0823456789',
        snapshotAddressName: 'ออฟฟิศ',
        snapshotAddressLine1: '456 ถนนสีลม',
        snapshotAddressLine2: 'ชั้น 10 ห้อง 1001',
        snapshotSubDistrict: 'สีลม',
        snapshotDistrict: 'บางรัก',
        snapshotProvince: 'กรุงเทพมหานคร',
        snapshotZipCode: '10500',
        snapshotLatitude: 13.7300,
        snapshotLongitude: 100.5233,
        snapshotNote: 'กรุณาโทรก่อนมาถึง',
      ),
      // Case 3: Delivery only store, without address line 2 and note
      CartResponse(
        cartId: 3,
        storeId: 3,
        storeName: 'ร้านกาแฟสไตล์',
        storeType: StoreType.deliveryOnly,
        storeImageUrl: 'https://example.com/store3.jpg',
        storeLatitude: 13.7563,
        storeLongitude: 100.5018,
        storeAddress:
            '789 ถนนพหลโยธิน แขวงจตุจักร เขตจตุจักร กรุงเทพมหานคร 10900',
        orderType: TransportType.delivery,
        paymentType: PaymentType.creditCard,
        isOpen: true,
        transportPrice: 30.0,
        cartItems: _generateMockCartItemsForStore3(),
        snapshotContactName: 'สมศักดิ์ ดีใจ',
        snapshotContactPhoneNumber: '0834567890',
        snapshotAddressName: 'บ้าน',
        snapshotAddressLine1: '789 ถนนพหลโยธิน',
        snapshotAddressLine2: null,
        snapshotSubDistrict: 'จตุจักร',
        snapshotDistrict: 'จตุจักร',
        snapshotProvince: 'กรุงเทพมหานคร',
        snapshotZipCode: '10900',
        snapshotLatitude: 13.8028,
        snapshotLongitude: 100.5544,
        snapshotNote: null,
      ),
      // Case 4: Store is closed, many items
      CartResponse(
        cartId: 4,
        storeId: 4,
        storeName: 'ร้านเบอร์เกอร์อร่อย',
        storeType: StoreType.both,
        storeImageUrl: 'https://example.com/store4.jpg',
        storeLatitude: 13.7563,
        storeLongitude: 100.5018,
        storeAddress:
            '999 ถนนรัชดาภิเษก แขวงห้วยขวาง เขตห้วยขวาง กรุงเทพมหานคร 10320',
        orderType: TransportType.delivery,
        paymentType: PaymentType.cash,
        isOpen: false, // Store is closed
        transportPrice: 35.0,
        cartItems: _generateMockCartItemsForStore4(),
        snapshotContactName: 'สมปอง รักงาน',
        snapshotContactPhoneNumber: '0845678901',
        snapshotAddressName: 'คอนโด',
        snapshotAddressLine1: '999 ถนนรัชดาภิเษก',
        snapshotAddressLine2: 'ตึก A ห้อง 1505',
        snapshotSubDistrict: 'ห้วยขวาง',
        snapshotDistrict: 'ห้วยขวาง',
        snapshotProvince: 'กรุงเทพมหานคร',
        snapshotZipCode: '10320',
        snapshotLatitude: 13.7784,
        snapshotLongitude: 100.5744,
        snapshotNote: 'กรุณาโทรก่อนมาถึง หลัง 18:00',
      ),
    ];

    return ResponseList<CartResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Cart items retrieved successfully',
        timestamp: DateTime.now(),
      ),
      data: carts,
    );
  }

  @override
  Future<ResponseVo<CartResponse>> getCartById({required int cartId}) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock validation
    if (cartId <= 0) {
      return ResponseVo<CartResponse>(
        header: ResponseHeader(
          statusCode: 400,
          message: 'Cart ID is required',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Mock cart response
    final cart = CartResponse(
      cartId: cartId,
      storeId: 1,
      storeName: 'ร้านอาหารไทยอร่อย',
      storeType: StoreType.both,
      storeImageUrl: 'https://example.com/store1.jpg',
      storeLatitude: 13.7563,
      storeLongitude: 100.5018,
      storeAddress:
          '123 ถนนสุขุมวิท แขวงคลองตัน เขตคลองตัน กรุงเทพมหานคร 10110',
      orderType: TransportType.delivery,
      paymentType: PaymentType.cash,
      isOpen: true,
      transportPrice: 25.0,
      cartItems: _mockCartItems.isNotEmpty
          ? _mockCartItems
          : _generateMockCartItemsForStore1(),
      snapshotContactName: 'John Doe',
      snapshotContactPhoneNumber: '0812345678',
      snapshotAddressName: 'บ้าน',
      snapshotAddressLine1: '123 ถนนสุขุมวิท',
      snapshotAddressLine2: null,
      snapshotSubDistrict: 'คลองตัน',
      snapshotDistrict: 'คลองตัน',
      snapshotProvince: 'กรุงเทพมหานคร',
      snapshotZipCode: '10110',
      snapshotLatitude: 13.7563,
      snapshotLongitude: 100.5018,
      snapshotNote: null,
    );

    return ResponseVo<CartResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Cart retrieved successfully',
        timestamp: DateTime.now(),
      ),
      data: cart,
    );
  }

  @override
  Future<ResponseVo<void>> updateCart({
    required int cartId,
    required CartUpdateRequest request,
  }) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock validation
    if (cartId <= 0) {
      return ResponseVo<void>(
        header: ResponseHeader(
          statusCode: 400,
          message: 'Cart ID is required',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Mock success response
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Cart updated successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponseVo<void>> deleteCart({required int cartId}) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock validation
    if (cartId <= 0) {
      return ResponseVo<void>(
        header: ResponseHeader(
          statusCode: 400,
          message: 'Cart ID is required',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Simulate deleting cart - clear mock cart items
    _mockCartItems.clear();

    // Mock success response
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Cart deleted successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponseVo<void>> updateCartItem({
    required int cartItemId,
    required CartItemUpdateRequest request,
  }) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock validation
    if (cartItemId <= 0) {
      return ResponseVo<void>(
        header: ResponseHeader(
          statusCode: 400,
          message: 'Cart Item ID is required',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Mock success response
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Cart item updated successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponseVo<void>> deleteCartItem({required int cartItemId}) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock validation
    if (cartItemId <= 0) {
      return ResponseVo<void>(
        header: ResponseHeader(
          statusCode: 400,
          message: 'Cart Item ID is required',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Simulate deleting cart item
    _mockCartItems.removeWhere((item) => item.cartItemId == cartItemId);

    // Mock success response
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Cart item deleted successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }
}
