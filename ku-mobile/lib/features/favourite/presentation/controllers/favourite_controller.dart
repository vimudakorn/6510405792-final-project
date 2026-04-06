// import 'package:flutter/rendering.dart';
// import 'package:mobile_app/core/di/service_locator.dart';
// import 'package:mobile_app/features/favourite/domain/repositories/favourite_store_repository.dart';
// // เปลี่ยน Entity และ UseCases เป็นของ Store/Favorite
// import 'package:mobile_app/features/store/domain/entities/store.dart';
// import 'package:mobile_app/features/favorite/domain/repositories/favorite_store_repository.dart';
// import 'package:mobile_app/features/favorite/domain/usecases/get_favorite_shops_usecase.dart';
// import 'package:mobile_app/features/favorite/domain/usecases/toggle_favorite_usecase.dart';
// import 'package:riverpod_annotation/riverpod_annotation.dart';

// part 'favourite_controller.g.dart';

// @riverpod
// class FavouriteController extends _$FavouriteController {
//   @override
//   AsyncValue<List<Store>> build() {
//     // เริ่มต้นด้วยสถานะ Loading หรือข้อมูลว่าง
//     return const AsyncValue.data([]);
//   }

//   Future<void> getFavoriteShops() async {
//     state = const AsyncValue.loading();

//     try {
//       // เรียก UseCase สำหรับดึงร้านค้าที่ชอบ
//       final result = await GetFavoriteShopsUseCase(sl<FavouriteStoreRepository>())();

//       state = result.when(
//         success: (data) => AsyncValue.data(data),
//         error: (failure) =>
//             AsyncValue.error(failure.message, StackTrace.current),
//       );
//     } catch (error, stackTrace) {
//       debugPrint('Error getting favorite shops: $error');
//       state = AsyncValue.error(error, stackTrace);
//     }
//   }

//   /// ลบร้านค้าออกจากรายการโปรด (ใช้ Logic เดิมแบบ Optimistic Update)
//   Future<void> removeFavorite(int storeId) async {
//     final currentStores = state.value ?? [];
    
//     // Optimistic update: ลบออกจาก UI ทันทีไม่ต้องรอ Response จาก Server
//     final updatedStores = currentStores
//         .where((store) => store.id != storeId)
//         .toList();
    
//     state = AsyncValue.data(updatedStores);

//     try {
//       // ใช้ ToggleFavoriteUseCase (ส่ง false หรือเรียกลบโดยตรงตาม Repository ของคุณ)
//       final result = await ToggleFavoriteUseCase(sl<FavouriteStoreRepository>())(
//         storeId: storeId,
//         isFavorite: false, 
//       );

//       result.when(
//         success: (_) {
//           // ลบสำเร็จ (UI อัปเดตไปแล้ว)
//         },
//         error: (failure) {
//           // หาก Server Error ให้คืนค่าลิสต์ร้านค้าเดิมกลับมา
//           state = AsyncValue.data(currentStores);
//           state = AsyncValue.error(failure.message, StackTrace.current);
//         },
//       );
//     } catch (error, stackTrace) {
//       // คืนค่าเดิมหากเกิด Exception
//       state = AsyncValue.data(currentStores);
//       debugPrint('Error removing favorite: $error');
//       state = AsyncValue.error(error, stackTrace);
//     }
//   }
// }

// /// สำหรับเก็บ ID ของร้านค้าที่กำลังถูกปัด (Swipe) อยู่
// /// เพื่อให้มั่นใจว่าปัดได้ทีละร้าน หรือจัดการสถานะ UI
// @riverpod
// class SwipedStoreId extends _$SwipedStoreId {
//   @override
//   int? build() {
//     return null;
//   }

//   void setSwipedStoreId(int? storeId) {
//     state = storeId;
//   }
// }