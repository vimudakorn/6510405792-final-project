// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:mobile_app/features/menu/presentation/controllers/menu_controller.dart';
// import 'package:mobile_app/features/store/domain/entities/store.dart';
// import 'package:mobile_app/features/store/presentation/controllers/store_controller.dart';

// class StoreHeaderAppBar extends ConsumerWidget {
//   final double scrollOffset;

//   const StoreHeaderAppBar({
//     super.key,
//     required this.scrollOffset,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final storeState = ref.watch(storeControllerProvider);

//     return storeState.when(
//       loading: () => const SliverToBoxAdapter(
//         child: SizedBox(
//           height: 220,
//           child: Center(child: CircularProgressIndicator()),
//         ),
//       ),
//       error: (err, _) => SliverToBoxAdapter(
//         child: SizedBox(
//           height: 220,
//           child: Center(child: Text("เกิดข้อผิดพลาด: $err")),
//         ),
//       ),
//       data: (store) {
//         if (store == null) {
//           return const SliverToBoxAdapter(
//             child: SizedBox(
//               height: 220,
//               child: Center(child: Text("ไม่พบข้อมูลร้านค้า")),
//             ),
//           );
//         }

//         return SliverAppBar(
//           expandedHeight: 220.h,
//           pinned: true,
//           floating: false,
//           backgroundColor: Colors.white,
//           elevation: 0,

//           /// Title ตอนหด
//           title: scrollOffset > 120
//               ? Text(
//                   store.storeName,
//                   style: const TextStyle(
//                     color: Colors.black,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 )
//               : null,

//           flexibleSpace: FlexibleSpaceBar(
//             background: Stack(
//               fit: StackFit.expand,
//               children: [
//                 /// รูปร้าน
//                 Image.network(
//                   store.storeImage ??
//                       "https://images.unsplash.com/photo-1551782450-17144efb9c50",
//                   fit: BoxFit.cover,
//                 ),

//                 /// Gradient
//                 Align(
//                   alignment: Alignment.bottomCenter,
//                   child: Container(
//                     height: 120,
//                     width: double.infinity,
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.topCenter,
//                         end: Alignment.bottomCenter,
//                         colors: [
//                           Colors.transparent,
//                           Colors.black.withValues(alpha: 0.7),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),

//                 /// Detail
//                 Positioned(
//                   left: 16,
//                   bottom: 20,
//                   right: 16,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         store.storeName,
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 22.sp,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const SizedBox(height: 6),
//                       Row(
//                         children: [
//                           const Icon(Icons.star,
//                               color: Colors.yellow, size: 18),
//                           const SizedBox(width: 5),
//                           Text(
//                             "${store.rating} • ${store.reviewsCount} รีวิว",
//                             style: const TextStyle(color: Colors.white),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         "เปิดอยู่ • ส่งเร็ว ~ 20-30 นาที",
//                         style: const TextStyle(color: Colors.white70),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
