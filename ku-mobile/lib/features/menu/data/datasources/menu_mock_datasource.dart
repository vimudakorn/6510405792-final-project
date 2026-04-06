import 'dart:async';

import 'package:mobile_app/core/models/response_header.dart';
import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/menu/data/datasources/menu_datasources.dart';
import 'package:mobile_app/features/menu/data/models/request/menu_upsert_request.dart';
import 'package:mobile_app/features/menu/data/models/response/attribute_response.dart';
import 'package:mobile_app/features/menu/data/models/response/attribute_value_response.dart';
import 'package:mobile_app/features/menu/data/models/response/food_category_response.dart';
import 'package:mobile_app/features/menu/data/models/response/menu_detail_response.dart';
import 'package:mobile_app/features/menu/data/models/response/total_menu_response.dart';

/// Mock implementation of MenuDatasource
class MenuMockDatasource implements MenuDatasource {
  final Duration _delay = const Duration(milliseconds: 1000);

  static FoodCategoryResponse _cat(int id, String name, [String? desc]) {
    return FoodCategoryResponse(
      foodCategoryId: id,
      foodCategoryName: name,
      foodCategoryDescription: desc,
    );
  }

  List<TotalMenuResponse> _generateMockMenus(int storeId) {
    final now = DateTime.now();
    return [
      // --- Sides / Side dishes ---
      TotalMenuResponse(
        menuId: 5,
        imagePath: 'https://via.placeholder.com/300/F39C12/FFFFFF?Text=Side1',
        topic: 'เครื่องเคียง',
        foodCategory: _cat(2, 'เครื่องเคียง', 'ของทานเล่นและเครื่องเคียง'),
        isSale: false,
        name: 'มันฝรั่งทอด',
        description: 'ทอดกรอบ เสิร์ฟกับซอส',
        price: 45,
        discount: 0,
        salePrice: 45,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 95,
      ),
      TotalMenuResponse(
        menuId: 6,
        imagePath: 'https://via.placeholder.com/300/2ECC71/FFFFFF?Text=Side2',
        topic: 'เครื่องเคียง',
        foodCategory: _cat(2, 'เครื่องเคียง', null),
        isSale: false,
        name: 'สลัดผักสด',
        description: 'ผักรวม ผักกาด แครอท น้ำสลัด',
        price: 55,
        discount: 0,
        salePrice: 55,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 70,
      ),
      TotalMenuResponse(
        menuId: 7,
        imagePath: 'https://via.placeholder.com/300/F1C40F/FFFFFF?Text=Side3',
        topic: 'เครื่องเคียง',
        foodCategory: _cat(2, 'เครื่องเคียง', null),
        isSale: true,
        name: 'ไข่ดาว',
        description: 'ไข่ดาว 1 ฟอง',
        price: 15,
        discount: 5,
        salePrice: 10,
        stock: 100,
        startDiscount: now,
        endDiscount: now.add(const Duration(days: 3)),
        totalOrderedQuantity: 200,
      ),
      // --- Single-dish meals ---
      TotalMenuResponse(
        menuId: 8,
        imagePath: 'https://via.placeholder.com/300/FF6B6B/FFFFFF?Text=Main1',
        topic: 'อาหารจานเดียว',
        foodCategory: _cat(3, 'อาหารจานเดียว', 'ข้าวจานเดียว'),
        isSale: true,
        name: 'ผัดกะเพราหมูสับ',
        description: 'เผ็ดกำลังดี เลือกระดับความเผ็ดได้',
        price: 60,
        discount: 10,
        salePrice: 50,
        stock: 100,
        startDiscount: now.subtract(const Duration(days: 1)),
        endDiscount: now.add(const Duration(days: 3)),
        totalOrderedQuantity: 250,
      ),
      TotalMenuResponse(
        menuId: 9,
        imagePath: 'https://via.placeholder.com/300/4ECDC4/FFFFFF?Text=Main2',
        topic: 'อาหารจานเดียว',
        foodCategory: _cat(3, 'อาหารจานเดียว', null),
        isSale: false,
        name: 'ข้าวผัดหมู',
        description: 'ข้าวผัดหมู ผักกาดขาว',
        price: 55,
        discount: 0,
        salePrice: 55,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 180,
      ),
      TotalMenuResponse(
        menuId: 10,
        imagePath: 'https://via.placeholder.com/300/95E1D3/FFFFFF?Text=Main3',
        topic: 'อาหารจานเดียว',
        foodCategory: _cat(3, 'อาหารจานเดียว', null),
        isSale: true,
        name: 'ข้าวหน้าไก่เทริยากิ',
        description: 'ซอสญี่ปุ่นแท้',
        price: 75,
        discount: 15,
        salePrice: 60,
        stock: 50,
        startDiscount: now,
        endDiscount: now.add(const Duration(days: 5)),
        totalOrderedQuantity: 90,
      ),
      TotalMenuResponse(
        menuId: 11,
        imagePath: 'https://via.placeholder.com/300/E74C3C/FFFFFF?Text=Main4',
        topic: 'อาหารจานเดียว',
        foodCategory: _cat(3, 'อาหารจานเดียว', null),
        isSale: false,
        name: 'ข้าวไข่เจียวหมูสับ',
        description: 'ไข่เจียวฟู หมูสับผัดพริกไทย',
        price: 50,
        discount: 0,
        salePrice: 50,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 140,
      ),
      // --- Desserts ---
      TotalMenuResponse(
        menuId: 12,
        imagePath: 'https://via.placeholder.com/300/FADBD8/333333?Text=Sweet1',
        topic: 'ของหวาน',
        foodCategory: _cat(4, 'ของหวาน', 'ของหวานและไอศกรีม'),
        isSale: false,
        name: 'ไอศกรีมวนิลา',
        description: '1 สกูป',
        price: 35,
        discount: 0,
        salePrice: 35,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 85,
      ),
      TotalMenuResponse(
        menuId: 13,
        imagePath: 'https://via.placeholder.com/300/5D4037/FFFFFF?Text=Sweet2',
        topic: 'ของหวาน',
        foodCategory: _cat(4, 'ของหวาน', null),
        isSale: true,
        name: 'บราวนี่',
        description: 'ช็อกโกแลตบราวนี่ 1 ชิ้น',
        price: 55,
        discount: 10,
        salePrice: 45,
        stock: 40,
        startDiscount: now,
        endDiscount: now.add(const Duration(days: 5)),
        totalOrderedQuantity: 60,
      ),
      TotalMenuResponse(
        menuId: 14,
        imagePath: 'https://via.placeholder.com/300/D35400/FFFFFF?Text=Sweet3',
        topic: 'ของหวาน',
        foodCategory: _cat(4, 'ของหวาน', null),
        isSale: false,
        name: 'ขนมครก',
        description: 'ขนมครก 2 ชิ้น',
        price: 30,
        discount: 0,
        salePrice: 30,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 110,
      ),
      // --- Salads ---
      TotalMenuResponse(
        menuId: 15,
        imagePath: 'https://via.placeholder.com/300/1ABC9C/FFFFFF?Text=Salad1',
        topic: 'สลัด',
        foodCategory: _cat(5, 'สลัด', 'สลัดจาน'),
        isSale: false,
        name: 'สลัดซีซาร์',
        description: 'ผักกาดโรเมน ไก่กรอบ แครอท พาร์เมซาน',
        price: 89,
        discount: 0,
        salePrice: 89,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 75,
      ),
      // --- Drinks (at end of list) ---
      TotalMenuResponse(
        menuId: 1,
        imagePath: 'https://via.placeholder.com/300/87CEEB/FFFFFF?Text=Drink1',
        topic: 'เครื่องดื่ม',
        foodCategory: _cat(1, 'เครื่องดื่ม', 'เครื่องดื่มเย็น-ร้อน'),
        isSale: false,
        name: 'น้ำเปล่า',
        description: 'น้ำดื่มบรรจุขวด',
        price: 15,
        discount: 0,
        salePrice: 15,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 320,
      ),
      TotalMenuResponse(
        menuId: 2,
        imagePath: 'https://via.placeholder.com/300/C0392B/FFFFFF?Text=Drink2',
        topic: 'เครื่องดื่ม',
        foodCategory: _cat(1, 'เครื่องดื่ม', null),
        isSale: false,
        name: 'น้ำอัดลม',
        description: 'โค้ก / สไปรท์ / Fanta',
        price: 25,
        discount: 0,
        salePrice: 25,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 180,
      ),
      TotalMenuResponse(
        menuId: 3,
        imagePath: 'https://via.placeholder.com/300/27AE60/FFFFFF?Text=Drink3',
        topic: 'เครื่องดื่ม',
        foodCategory: _cat(1, 'เครื่องดื่ม', null),
        isSale: true,
        name: 'ชาเย็น',
        description: 'ชาแดงเย็น หวานน้อยได้',
        price: 35,
        discount: 5,
        salePrice: 30,
        stock: 80,
        startDiscount: now,
        endDiscount: now.add(const Duration(days: 7)),
        totalOrderedQuantity: 210,
      ),
      TotalMenuResponse(
        menuId: 4,
        imagePath: 'https://via.placeholder.com/300/5D4037/FFFFFF?Text=Drink4',
        topic: 'เครื่องดื่ม',
        foodCategory: _cat(1, 'เครื่องดื่ม', null),
        isSale: false,
        name: 'กาแฟร้อน',
        description: 'Americano / Latte',
        price: 45,
        discount: 0,
        salePrice: 45,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 150,
      ),
    ];
  }

  @override
  Future<ResponseList<TotalMenuResponse>> findMenusList({
    required int storeId,
  }) async {
    await Future.delayed(_delay);

    final menus = _generateMockMenus(storeId);

    return ResponseList<TotalMenuResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Menus retrieved successfully',
        timestamp: DateTime.now(),
      ),
      data: menus,
    );
  }

  @override
  Future<ResponseList<TotalMenuResponse>> findOwnMenusList() async {
    await Future.delayed(_delay);
    final menus = _generateMockMenus(1);
    return ResponseList<TotalMenuResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Own menus retrieved successfully',
        timestamp: DateTime.now(),
      ),
      data: menus,
    );
  }

  @override
  Future<ResponseVo<MenuDetailResponse>> findMenuDetail({
    required int menuId,
  }) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock menu detail
    final menuDetail = MenuDetailResponse(
      menuId: menuId,
      storeId: 1,
      imagePath:
          'https://via.placeholder.com/300/FF6B6B/FFFFFF?Text=MenuDetail',
      topic: 'เมนูแนะนำ',
      foodCategory: FoodCategoryResponse(
        foodCategoryId: 1,
        foodCategoryName: 'อาหารไทย',
        foodCategoryDescription: 'อาหารไทยต้นตำรับ',
      ),
      isSale: true,
      name: 'ผัดกะเพราหมูสับ',
      description: 'เผ็ดกำลังดี เลือกระดับความเผ็ดได้',
      price: 60,
      discount: 10,
      salePrice: 50,
      stock: 120,
      startDiscount: DateTime.now().subtract(const Duration(days: 1)),
      endDiscount: DateTime.now().add(const Duration(days: 3)),
      totalOrderedQuantity: 350,
      attributes: [
        AttributeResponse(
          attributeId: 1,
          topic: 'ระดับความเผ็ด',
          isRequired: true,
          isMultiple: false,
          selectedCount: 1,
          totalCount: 3,
          attributeValues: [
            AttributeValueResponse(
              attributeValueId: 1,
              topic: 'ไม่เผ็ด',
              price: 0,
            ),
            AttributeValueResponse(
              attributeValueId: 2,
              topic: 'เผ็ดน้อย',
              price: 0,
            ),
            AttributeValueResponse(
              attributeValueId: 3,
              topic: 'เผ็ดมาก',
              price: 0,
            ),
          ],
        ),
        AttributeResponse(
          attributeId: 2,
          topic: 'เพิ่มท็อปปิ้ง',
          isRequired: false,
          isMultiple: true,
          selectedCount: 0,
          totalCount: 3,
          attributeValues: [
            AttributeValueResponse(
              attributeValueId: 4,
              topic: 'ไข่ดาว',
              price: 10,
            ),
            AttributeValueResponse(
              attributeValueId: 5,
              topic: 'ไข่เจียว',
              price: 10,
            ),
            AttributeValueResponse(
              attributeValueId: 6,
              topic: 'หมูกรอบ',
              price: 20,
            ),
          ],
        ),
      ],
    );

    // Mock success response
    return ResponseVo<MenuDetailResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Menu detail retrieved successfully',
        timestamp: DateTime.now(),
      ),
      data: menuDetail,
    );
  }

  @override
  Future<ResponseVo<List<MenuDetailResponse>>> getMenuRecommendations({
    required double latitude,
    required double longitude,
    int k = 10,
  }) async {
    await Future.delayed(_delay);
    final now = DateTime.now();
    final list = [
      MenuDetailResponse(
        menuId: 1,
        storeId: 1,
        imagePath: '',
        topic: 'แนะนำ',
        foodCategory: _cat(1, 'ข้าว'),
        isSale: false,
        name: 'ข้าวผัดกะเพรา',
        description: null,
        price: 50,
        discount: 0,
        salePrice: 50,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 100,
        attributes: [],
      ),
      MenuDetailResponse(
        menuId: 2,
        storeId: 1,
        imagePath: '',
        topic: 'แนะนำ',
        foodCategory: _cat(2, 'ก๋วยเตี๋ยว'),
        isSale: true,
        name: 'ก๋วยเตี๋ยวเรือ',
        description: null,
        price: 45,
        discount: 5,
        salePrice: 40,
        stock: null,
        startDiscount: now,
        endDiscount: now.add(const Duration(days: 7)),
        totalOrderedQuantity: 80,
        attributes: [],
      ),
      MenuDetailResponse(
        menuId: 3,
        storeId: 1,
        imagePath: '',
        topic: 'แนะนำ',
        foodCategory: _cat(3, 'เครื่องดื่ม'),
        isSale: false,
        name: 'ชาเขียว',
        description: null,
        price: 35,
        discount: 0,
        salePrice: 35,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 120,
        attributes: [],
      ),
      MenuDetailResponse(
        menuId: 4,
        storeId: 1,
        imagePath: '',
        topic: 'แนะนำ',
        foodCategory: _cat(1, 'ข้าว'),
        isSale: false,
        name: 'ข้าวขาหมู',
        description: null,
        price: 55,
        discount: 0,
        salePrice: 55,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 90,
        attributes: [],
      ),
      MenuDetailResponse(
        menuId: 5,
        storeId: 1,
        imagePath: '',
        topic: 'แนะนำ',
        foodCategory: _cat(2, 'ก๋วยเตี๋ยว'),
        isSale: false,
        name: 'บะหมี่แห้ง',
        description: null,
        price: 45,
        discount: 0,
        salePrice: 45,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 70,
        attributes: [],
      ),
      MenuDetailResponse(
        menuId: 6,
        storeId: 1,
        imagePath: '',
        topic: 'แนะนำ',
        foodCategory: _cat(4, 'ของหวาน'),
        isSale: true,
        name: 'ขนมครก',
        description: null,
        price: 30,
        discount: 5,
        salePrice: 25,
        stock: null,
        startDiscount: now,
        endDiscount: now.add(const Duration(days: 5)),
        totalOrderedQuantity: 150,
        attributes: [],
      ),
      MenuDetailResponse(
        menuId: 7,
        storeId: 1,
        imagePath: '',
        topic: 'แนะนำ',
        foodCategory: _cat(3, 'เครื่องดื่ม'),
        isSale: false,
        name: 'น้ำเปล่า',
        description: null,
        price: 10,
        discount: 0,
        salePrice: 10,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 200,
        attributes: [],
      ),
      MenuDetailResponse(
        menuId: 8,
        storeId: 1,
        imagePath: '',
        topic: 'แนะนำ',
        foodCategory: _cat(1, 'ข้าว'),
        isSale: false,
        name: 'ผัดไทย',
        description: null,
        price: 50,
        discount: 0,
        salePrice: 50,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 85,
        attributes: [],
      ),
      MenuDetailResponse(
        menuId: 9,
        storeId: 1,
        imagePath: '',
        topic: 'แนะนำ',
        foodCategory: _cat(5, 'สลัด'),
        isSale: false,
        name: 'สลัดซีฟู้ด',
        description: null,
        price: 89,
        discount: 0,
        salePrice: 89,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 60,
        attributes: [],
      ),
      MenuDetailResponse(
        menuId: 10,
        storeId: 1,
        imagePath: '',
        topic: 'แนะนำ',
        foodCategory: _cat(2, 'ก๋วยเตี๋ยว'),
        isSale: false,
        name: 'ส้มตำ',
        description: null,
        price: 45,
        discount: 0,
        salePrice: 45,
        stock: null,
        startDiscount: null,
        endDiscount: null,
        totalOrderedQuantity: 95,
        attributes: [],
      ),
    ];
    return ResponseVo<List<MenuDetailResponse>>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'success.operation_completed',
        timestamp: DateTime.now(),
      ),
      data: list.take(k).toList(),
    );
  }

  @override
  Future<ResponseVo<int>> createMenu({required MenuCreateRequest request}) async {
    await Future.delayed(_delay);
    return ResponseVo<int>(
      header: ResponseHeader(
        statusCode: 201,
        message: 'Menu created successfully',
        timestamp: DateTime.now(),
      ),
      data: DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Future<ResponseVo<void>> updateMenu({required MenuUpdateRequest request}) async {
    await Future.delayed(_delay);
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Menu updated successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponseVo<void>> deleteMenu({required int menuId}) async {
    await Future.delayed(_delay);
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Menu deleted successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponseVo<void>> uploadMenuImage({
    required int menuId,
    required String filePath,
  }) async {
    await Future.delayed(_delay);
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Menu image updated successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }
}
