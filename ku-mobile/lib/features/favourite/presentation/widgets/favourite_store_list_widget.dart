// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:mobile_app/core/theme/app_text.dart';
// // เปลี่ยนมาใช้ Provider และ Card ของ Favorite Store
// import 'package:mobile_app/features/favorite/presentation/controllers/favorite_controller.dart';
// import 'package:mobile_app/features/favorite/presentation/widgets/favorite_store_card_widget.dart';
// import 'package:mobile_app/features/favourite/presentation/widgets/favourite_store_card_widget.dart';

// class FavoriteStoreListWidget extends ConsumerStatefulWidget {
//   final bool isEditMode;

//   const FavoriteStoreListWidget({super.key, required this.isEditMode});

//   @override
//   ConsumerState<FavoriteStoreListWidget> createState() => _FavoriteStoreListWidgetState();
// }

// class _FavoriteStoreListWidgetState extends ConsumerState<FavoriteStoreListWidget>
//     with AutomaticKeepAliveClientMixin {
//   @override
//   bool get wantKeepAlive => true;

//   @override
//   Widget build(BuildContext context) {
//     super.build(context); 
//     final favoriteState = ref.watch(favoriteControllerProvider);

//     return favoriteState.when(
//       data: (stores) {
//         if (stores.isEmpty) {
//           return SliverToBoxAdapter(
//             child: Padding(
//               padding: EdgeInsets.all(32.h),
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     // เปลี่ยน Icon เป็นรูปหัวใจหรือร้านค้า
//                     Icon(
//                       Icons.favorite_border_rounded,
//                       size: 64.sp,
//                       color: AppText.secondaryTextColor(context).withOpacity(0.5),
//                     ),
//                     SizedBox(height: 16.h),
//                     Text(
//                       'ยังไม่มีร้านที่ชื่นชอบ',
//                       style: AppText.bodyMedium(
//                         context,
//                       ).copyWith(color: AppText.secondaryTextColor(context)),
//                     ),
//                     SizedBox(height: 8.h),
//                     Text(
//                       'กดหัวใจที่หน้าร้านเพื่อบันทึกร้านที่คุณชอบที่นี่',
//                       style: AppText.bodySmall(
//                         context,
//                       ).copyWith(color: AppText.secondaryTextColor(context)),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }

//         return SliverList(
//           key: const ValueKey('favorite_store_list'),
//           delegate: SliverChildBuilderDelegate((context, index) {
//             final store = stores[index];
//             return Column(
//               children: [
//                 // เปลี่ยนเป็น Card ของร้านค้า
//                 FavoriteStoreCardWidget(
//                   store: store, 
//                   isEditMode: widget.isEditMode,
//                 ),
//                 Divider(
//                   height: 1,
//                   thickness: 1,
//                   indent: 16.w, // ขยับเส้นคั่นเล็กน้อยให้ดูสะอาดตาแบบ LINE MAN
//                   color: AppText.secondaryTextColor(context).withOpacity(0.1),
//                 ),
//               ],
//             );
//           }, childCount: stores.length),
//         );
//       },
//       loading: () {
//         return SliverList(
//           key: const ValueKey('favorite_list_loading'),
//           delegate: SliverChildBuilderDelegate(
//             (context, index) {
//               return Column(
//                 children: [
//                   // Shimmer หรือ Loading Card
//                   FavoriteStoreCardWidget.skeleton(isEditMode: widget.isEditMode),
//                   Divider(
//                     height: 1,
//                     thickness: 1,
//                     color: AppText.secondaryTextColor(context).withOpacity(0.1),
//                   ),
//                 ],
//               );
//             },
//             childCount: 5,
//           ),
//         );
//       },
//       error: (error, stackTrace) {
//         return SliverToBoxAdapter(
//           child: Padding(
//             padding: EdgeInsets.all(32.h),
//             child: Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     Icons.error_outline,
//                     size: 64.sp,
//                     color: AppText.secondaryTextColor(context),
//                   ),
//                   SizedBox(height: 16.h),
//                   Text(
//                     'ไม่สามารถโหลดรายการร้านค้าได้',
//                     style: AppText.bodyMedium(
//                       context,
//                     ).copyWith(color: AppText.secondaryTextColor(context)),
//                   ),
//                   TextButton(
//                     onPressed: () => ref.refresh(favoriteControllerProvider),
//                     child: const Text('ลองใหม่อีกครั้ง'),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }