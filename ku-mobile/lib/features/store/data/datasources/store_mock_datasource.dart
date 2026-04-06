import 'dart:async';
import 'package:mobile_app/core/models/pagination_base.dart';
import 'package:mobile_app/core/models/response_header.dart';
import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/store/data/datasources/store_datasource.dart';
import 'package:mobile_app/features/store/data/models/request/store_create_request.dart';
import 'package:mobile_app/features/store/data/models/request/store_update_request.dart';
import 'package:mobile_app/features/store/data/models/response/open_time_response.dart';
import 'package:mobile_app/features/store/data/models/response/store_categories_response.dart';
import 'package:mobile_app/features/auth/data/models/response/void_response_with_optional_tokens.dart';
import 'package:mobile_app/features/store/data/models/response/store_response.dart';
import 'package:mobile_app/features/store/domain/types/store_status.dart';
import 'package:mobile_app/core/types/store_type.dart';

/// Mock implementation of StoreDatasource for testing and development
class StoreMockDatasource implements StoreDatasource {
  // Simulate network delay
  final Duration _delay = const Duration(milliseconds: 1200);

  // Mock stores data
  List<StoreResponse> _generateMockStores() {
    return [
      StoreResponse(
        storeId: 1,
        storeName: 'ร้านอาหารไทยอร่อย',
        storeType: StoreType.both,
        storeStatus: StoreStatus.open,
        storeImagePath:
            'https://via.placeholder.com/300/FF6B6B/FFFFFF?Text=Store1',
        address: '123 ถนนพหลโยธิน แขวงลาดยาว เขตจตุจักร กรุงเทพมหานคร 10900',
        latitude: 13.7563,
        longitude: 100.5018,
        phoneNumber: '02-123-4567',
        openTimes: [
          OpenTimeResponse(
            dayOfWeek: 1,
            openTime: DateTime(2024, 1, 1, 8, 0),
            closeTime: DateTime(2024, 1, 1, 20, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 2,
            openTime: DateTime(2024, 1, 1, 8, 0),
            closeTime: DateTime(2024, 1, 1, 20, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 3,
            openTime: DateTime(2024, 1, 1, 8, 0),
            closeTime: DateTime(2024, 1, 1, 20, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 4,
            openTime: DateTime(2024, 1, 1, 8, 0),
            closeTime: DateTime(2024, 1, 1, 20, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 5,
            openTime: DateTime(2024, 1, 1, 8, 0),
            closeTime: DateTime(2024, 1, 1, 20, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 6,
            openTime: DateTime(2024, 1, 1, 9, 0),
            closeTime: DateTime(2024, 1, 1, 18, 0),
          ),
          OpenTimeResponse(dayOfWeek: 7, openTime: null, closeTime: null),
        ],
        storeCategories: [
          StoreCategoriesResponse(
            storeCategoryId: 1,
            storeCategoryName: 'อาหารไทย',
            storeCategoryDesc: 'อาหารไทยแท้',
          ),
          StoreCategoriesResponse(
            storeCategoryId: 2,
            storeCategoryName: 'อาหารตามสั่ง',
            storeCategoryDesc: null,
          ),
        ],
        rating: 4.5,
        reviewCount: 128,
        distance: 1.2,
        deliveryPrice: 25.0,
      ),
      StoreResponse(
        storeId: 2,
        storeName: 'พิซซ่าอิตาเลียน',
        storeType: StoreType.deliveryOnly,
        storeStatus: StoreStatus.open,
        storeImagePath:
            'https://via.placeholder.com/300/4ECDC4/FFFFFF?Text=Store2',
        address: '456 ถนนสุขุมวิท แขวงคลองตัน เขตคลองตัน กรุงเทพมหานคร 10110',
        latitude: 13.7300,
        longitude: 100.5413,
        phoneNumber: '02-234-5678',
        openTimes: [
          OpenTimeResponse(
            dayOfWeek: 1,
            openTime: DateTime(2024, 1, 1, 10, 0),
            closeTime: DateTime(2024, 1, 1, 22, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 2,
            openTime: DateTime(2024, 1, 1, 10, 0),
            closeTime: DateTime(2024, 1, 1, 22, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 3,
            openTime: DateTime(2024, 1, 1, 10, 0),
            closeTime: DateTime(2024, 1, 1, 22, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 4,
            openTime: DateTime(2024, 1, 1, 10, 0),
            closeTime: DateTime(2024, 1, 1, 22, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 5,
            openTime: DateTime(2024, 1, 1, 10, 0),
            closeTime: DateTime(2024, 1, 1, 22, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 6,
            openTime: DateTime(2024, 1, 1, 11, 0),
            closeTime: DateTime(2024, 1, 1, 23, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 7,
            openTime: DateTime(2024, 1, 1, 11, 0),
            closeTime: DateTime(2024, 1, 1, 23, 0),
          ),
        ],
        storeCategories: [
          StoreCategoriesResponse(
            storeCategoryId: 3,
            storeCategoryName: 'พิซซ่า',
            storeCategoryDesc: 'พิซซ่าอิตาเลียนแท้',
          ),
          StoreCategoriesResponse(
            storeCategoryId: 4,
            storeCategoryName: 'อาหารอิตาเลียน',
            storeCategoryDesc: null,
          ),
        ],
        rating: 4.8,
        reviewCount: 256,
        distance: 2.5,
        deliveryPrice: 40.0,
      ),
      StoreResponse(
        storeId: 3,
        storeName: 'ร้านกาแฟสไตล์',
        storeType: StoreType.pickupOnly,
        storeStatus: StoreStatus.soon,
        storeImagePath:
            'https://via.placeholder.com/300/95E1D3/FFFFFF?Text=Store3',
        address: '789 ถนนสีลม แขวงสีลม เขตบางรัก กรุงเทพมหานคร 10500',
        latitude: 13.7300,
        longitude: 100.5413,
        phoneNumber: '02-345-6789',
        openTimes: [
          OpenTimeResponse(
            dayOfWeek: 1,
            openTime: DateTime(2024, 1, 1, 7, 0),
            closeTime: DateTime(2024, 1, 1, 18, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 2,
            openTime: DateTime(2024, 1, 1, 7, 0),
            closeTime: DateTime(2024, 1, 1, 18, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 3,
            openTime: DateTime(2024, 1, 1, 7, 0),
            closeTime: DateTime(2024, 1, 1, 18, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 4,
            openTime: DateTime(2024, 1, 1, 7, 0),
            closeTime: DateTime(2024, 1, 1, 18, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 5,
            openTime: DateTime(2024, 1, 1, 7, 0),
            closeTime: DateTime(2024, 1, 1, 18, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 6,
            openTime: DateTime(2024, 1, 1, 8, 0),
            closeTime: DateTime(2024, 1, 1, 17, 0),
          ),
          OpenTimeResponse(dayOfWeek: 7, openTime: null, closeTime: null),
        ],
        storeCategories: [
          StoreCategoriesResponse(
            storeCategoryId: 5,
            storeCategoryName: 'กาแฟ',
            storeCategoryDesc: 'กาแฟสด',
          ),
          StoreCategoriesResponse(
            storeCategoryId: 6,
            storeCategoryName: 'เบเกอรี่',
            storeCategoryDesc: null,
          ),
        ],
        rating: 4.2,
        reviewCount: 89,
        distance: 0.8,
        deliveryPrice: 20.0,
      ),
      StoreResponse(
        storeId: 4,
        storeName: 'ร้านอาหารญี่ปุ่น',
        storeType: StoreType.both,
        storeStatus: StoreStatus.close,
        storeImagePath:
            'https://via.placeholder.com/300/FFD93D/FFFFFF?Text=Store4',
        address:
            '321 ถนนรัชดาภิเษก แขวงห้วยขวาง เขตห้วยขวาง กรุงเทพมหานคร 10310',
        latitude: 13.7700,
        longitude: 100.5700,
        phoneNumber: '02-456-7890',
        openTimes: [
          OpenTimeResponse(
            dayOfWeek: 1,
            openTime: DateTime(2024, 1, 1, 11, 0),
            closeTime: DateTime(2024, 1, 1, 21, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 2,
            openTime: DateTime(2024, 1, 1, 11, 0),
            closeTime: DateTime(2024, 1, 1, 21, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 3,
            openTime: DateTime(2024, 1, 1, 11, 0),
            closeTime: DateTime(2024, 1, 1, 21, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 4,
            openTime: DateTime(2024, 1, 1, 11, 0),
            closeTime: DateTime(2024, 1, 1, 21, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 5,
            openTime: DateTime(2024, 1, 1, 11, 0),
            closeTime: DateTime(2024, 1, 1, 21, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 6,
            openTime: DateTime(2024, 1, 1, 11, 0),
            closeTime: DateTime(2024, 1, 1, 22, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 7,
            openTime: DateTime(2024, 1, 1, 11, 0),
            closeTime: DateTime(2024, 1, 1, 22, 0),
          ),
        ],
        storeCategories: [
          StoreCategoriesResponse(
            storeCategoryId: 7,
            storeCategoryName: 'อาหารญี่ปุ่น',
            storeCategoryDesc: 'ซูชิและราเมน',
          ),
        ],
        rating: 4.7,
        reviewCount: 312,
        distance: 3.0,
        deliveryPrice: 50.0,
      ),
      StoreResponse(
        storeId: 5,
        storeName: 'ร้านไก่ทอด',
        storeType: StoreType.deliveryOnly,
        storeStatus: StoreStatus.open,
        storeImagePath:
            'https://via.placeholder.com/300/F38181/FFFFFF?Text=Store5',
        address: '555 ถนนลาดพร้าว แขวงลาดพร้าว เขตลาดพร้าว กรุงเทพมหานคร 10230',
        latitude: 13.8100,
        longitude: 100.5500,
        phoneNumber: '02-567-8901',
        openTimes: [
          OpenTimeResponse(
            dayOfWeek: 1,
            openTime: DateTime(2024, 1, 1, 9, 0),
            closeTime: DateTime(2024, 1, 1, 21, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 2,
            openTime: DateTime(2024, 1, 1, 9, 0),
            closeTime: DateTime(2024, 1, 1, 21, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 3,
            openTime: DateTime(2024, 1, 1, 9, 0),
            closeTime: DateTime(2024, 1, 1, 21, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 4,
            openTime: DateTime(2024, 1, 1, 9, 0),
            closeTime: DateTime(2024, 1, 1, 21, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 5,
            openTime: DateTime(2024, 1, 1, 9, 0),
            closeTime: DateTime(2024, 1, 1, 21, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 6,
            openTime: DateTime(2024, 1, 1, 10, 0),
            closeTime: DateTime(2024, 1, 1, 22, 0),
          ),
          OpenTimeResponse(
            dayOfWeek: 7,
            openTime: DateTime(2024, 1, 1, 10, 0),
            closeTime: DateTime(2024, 1, 1, 22, 0),
          ),
        ],
        storeCategories: [
          StoreCategoriesResponse(
            storeCategoryId: 8,
            storeCategoryName: 'อาหารฟาสต์ฟู้ด',
            storeCategoryDesc: 'ไก่ทอดกรอบ',
          ),
        ],
        rating: 4.3,
        reviewCount: 445,
        distance: 4.2,
        deliveryPrice: 65.0,
      ),
    ];
  }

  @override
  Future<ResponsePaging<StoreResponse>> findStoresPaging({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
    String? query,
    required double latitude,
    required double longitude,
  }) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Get all mock stores
    var allStores = _generateMockStores();

    // Apply search filter
    if (search.isNotEmpty) {
      allStores = allStores
          .where(
            (store) =>
                store.storeName.toLowerCase().contains(search.toLowerCase()) ||
                store.address.toLowerCase().contains(search.toLowerCase()),
          )
          .toList();
    }

    // Apply sorting
    if (sortField == 'store_name') {
      allStores.sort(
        (a, b) => sortType == 'asc'
            ? a.storeName.compareTo(b.storeName)
            : b.storeName.compareTo(a.storeName),
      );
    } else if (sortField == 'rating') {
      allStores.sort(
        (a, b) => sortType == 'asc'
            ? a.rating.compareTo(b.rating)
            : b.rating.compareTo(a.rating),
      );
    }

    // Calculate pagination (API uses 1-based page: page 1 = first page)
    final totalRows = allStores.length;
    final totalPages = totalRows > 0 ? (totalRows / pageSize).ceil() : 0;
    final startIndex = (page - 1) * pageSize;
    final endIndex = startIndex + pageSize;
    final paginatedStores = allStores.sublist(
      startIndex.clamp(0, allStores.length),
      endIndex.clamp(0, allStores.length),
    );

    // Mock success response
    return ResponsePaging<StoreResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Stores retrieved successfully',
        timestamp: DateTime.now(),
      ),
      data: paginatedStores,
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
  Future<ResponseVo<List<StoreResponse>>> getRecommendations({
    required double latitude,
    required double longitude,
  }) async {
    await Future.delayed(_delay);
    final stores = _generateMockStores().take(5).toList();
    return ResponseVo<List<StoreResponse>>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'success.operation_completed',
        timestamp: DateTime.now(),
      ),
      data: stores,
    );
  }

  @override
  Future<ResponseList<StoreCategoriesResponse>> getStoreCategories() async {
    await Future.delayed(_delay);
    final categories = [
      const StoreCategoriesResponse(
        storeCategoryId: 1,
        storeCategoryName: 'อาหารไทย',
        storeCategoryDesc: null,
      ),
      const StoreCategoriesResponse(
        storeCategoryId: 2,
        storeCategoryName: 'อาหารญี่ปุ่น',
        storeCategoryDesc: null,
      ),
      const StoreCategoriesResponse(
        storeCategoryId: 3,
        storeCategoryName: 'ของหวาน',
        storeCategoryDesc: null,
      ),
    ];
    return ResponseList<StoreCategoriesResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'success.operation_completed',
        timestamp: DateTime.now(),
      ),
      data: categories,
    );
  }

  @override
  Future<VoidResponseWithOptionalTokens> createOwnStore({
    required StoreCreateRequest request,
  }) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock validation
    if (request.name.isEmpty) {
      return VoidResponseWithOptionalTokens(
        response: ResponseVo<void>(
          header: ResponseHeader(
            statusCode: 400,
            message: 'Store name is required',
            timestamp: DateTime.now(),
          ),
          data: null,
        ),
      );
    }

    if (request.address.isEmpty) {
      return VoidResponseWithOptionalTokens(
        response: ResponseVo<void>(
          header: ResponseHeader(
            statusCode: 400,
            message: 'Address is required',
            timestamp: DateTime.now(),
          ),
          data: null,
        ),
      );
    }

    // Mock success response
    return VoidResponseWithOptionalTokens(
      response: ResponseVo<void>(
        header: ResponseHeader(
          statusCode: 201,
          message: 'Store created successfully',
          timestamp: DateTime.now(),
        ),
        data: null,
      ),
    );
  }

  @override
  Future<ResponseVo<StoreResponse>> getOwnStore() async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock success response
    return ResponseVo<StoreResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Store retrieved successfully',
        timestamp: DateTime.now(),
      ),
      data: _generateMockStores().first,
    );
  }

  @override
  Future<ResponseVo<StoreResponse>> getStoreDetail(
    int storeId, {
    double? latitude,
    double? longitude,
  }) async {
    await Future.delayed(_delay);
    final list =
        _generateMockStores().where((s) => s.storeId == storeId).toList();
    if (list.isEmpty) {
      return ResponseVo<StoreResponse>(
        header: ResponseHeader(
          statusCode: 404,
          message: 'Store not found',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }
    return ResponseVo<StoreResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Store retrieved successfully',
        timestamp: DateTime.now(),
      ),
      data: list.first,
    );
  }

  @override
  Future<ResponseVo<void>> updateOwnStore({
    required StoreUpdateRequest request,
  }) async {
    await Future.delayed(_delay);
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Store updated successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponseVo<void>> uploadOwnStoreImage({required String filePath}) async {
    await Future.delayed(_delay);
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Store image updated successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponseVo<void>> deleteOwnStoreImage() async {
    await Future.delayed(_delay);
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Store image removed successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }
}
