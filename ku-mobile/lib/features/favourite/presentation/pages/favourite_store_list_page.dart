// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:mobile_app/core/theme/app_colors.dart';
// import 'package:mobile_app/core/theme/app_text.dart';
// // สมมติชื่อไฟล์และ provider สำหรับร้านค้าที่ชอบ
// import 'package:mobile_app/features/favorite/presentation/controllers/favorite_controller.dart';
// import 'package:mobile_app/features/favorite/presentation/widgets/favorite_list_widget.dart';
// import 'package:mobile_app/features/favourite/presentation/widgets/favourite_store_list_widget.dart';

// class FavoriteSPage extends ConsumerStatefulWidget {
//   const FavoriteSPage({super.key});

//   @override
//   ConsumerState<FavoriteSPage> createState() => _FavoriteSPageState();
// }

// class _FavoriteSPageState extends ConsumerState<FavoriteSPage> {
//   bool _isEditMode = false;

//   @override
//   void initState() {
//     super.initState();
//     // ดึงข้อมูลร้านค้าที่ชื่นชอบเมื่อเปิดหน้า
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       ref.read(favoriteControllerProvider.notifier).getFavoriteShops();
//     });
//   }

//   void _toggleEditMode() {
//     setState(() {
//       _isEditMode = !_isEditMode;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final favoriteState = ref.watch(favoriteControllerProvider);
    
//     // นับจำนวนร้านค้าที่ชอบ
//     final favoriteCount = favoriteState.maybeWhen(
//       data: (shops) => shops.length,
//       orElse: () => 0,
//     );

//     return Scaffold(
//       backgroundColor: Colors.white, // LINE MAN มักใช้พื้นหลังขาวสะอาด
//       appBar: AppBar(
//         centerTitle: false,
//         title: Text(
//           'ร้านที่ชื่นชอบ ($favoriteCount)',
//           style: AppText.h5(context).copyWith(
//             fontWeight: FontWeight.bold,
//             color: AppColors.black,
//           ),
//         ),
//         titleSpacing: 0, // ชิดซ้ายตามสไตล์แอปสมัยใหม่
//         actions: [
//           if (favoriteCount > 0) // แสดงปุ่มแก้ไขเฉพาะเมื่อมีรายการ
//             TextButton(
//               onPressed: _toggleEditMode,
//               child: Text(
//                 _isEditMode ? 'เสร็จสิ้น' : 'แก้ไข',
//                 style: AppText.bodyMedium(context).copyWith(
//                   color: _isEditMode ? AppColors.success : AppColors.primary,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//         ],
//         elevation: 0.5, // มีเงาเล็กน้อยเพื่อให้เห็นขอบ AppBar
//       ),
//       body: favoriteState.when(
//         data: (shops) {
//           if (shops.isEmpty) {
//             return const Center(child: Text('ยังไม่มีร้านค้าที่ชื่นชอบ'));
//           }
//           return CustomScrollView(
//             slivers: [
//               // ส่ง isEditMode เข้าไปเพื่อให้ Widget ภายในแสดงปุ่มลบ (ลบร้านออกจากลิสต์)
//               FavoriteStoreListWidget(
//                 // shops: shops,
//                 isEditMode: _isEditMode,
//               ),
//             ],
//           );
//         },
//         loading: () => const Center(child: CircularProgressIndicator()),
//         error: (err, stack) => Center(child: Text('เกิดข้อผิดพลาด: $err')),
//       ),
//     );
//   }
// }