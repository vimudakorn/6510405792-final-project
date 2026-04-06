// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:go_router/go_router.dart';
// import 'package:iconsax_flutter/iconsax_flutter.dart';
// import 'package:mobile_app/core/theme/app_colors.dart';
// import 'package:mobile_app/core/theme/app_shimmer.dart';
// import 'package:mobile_app/core/theme/app_text.dart';
// import 'package:mobile_app/core/utils/media_url_resolver.dart';
// // เปลี่ยนมาใช้ Store Entity และ Controller ของ Favorite
// import 'package:mobile_app/features/store/domain/entities/store.dart'; 
// import 'package:mobile_app/features/favorite/presentation/controllers/favourite_controller.dart';

// class FavoriteStoreCardWidget extends ConsumerStatefulWidget {
//   final Store? store; // nullable สำหรับ skeleton
//   final bool isEditMode;

//   const FavoriteStoreCardWidget({
//     super.key,
//     this.store,
//     this.isEditMode = false,
//   });

//   // เพิ่ม Static method สำหรับเรียกใช้ Skeleton ง่ายๆ
//   static Widget skeleton({required bool isEditMode}) => 
//       FavoriteStoreCardWidget(store: null, isEditMode: isEditMode);

//   @override
//   ConsumerState<FavoriteStoreCardWidget> createState() => _FavoriteStoreCardWidgetState();
// }

// class _FavoriteStoreCardWidgetState extends ConsumerState<FavoriteStoreCardWidget>
//     with SingleTickerProviderStateMixin {
//   bool _isSwiped = false;
//   double _swipeOffset = 0.0;
//   bool _isDeleting = false;
//   late AnimationController _animationController;
//   late Animation<double> _swipeAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 200),
//       vsync: this,
//     );
//     _swipeAnimation = Tween<double>(begin: 0.0, end: -100.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
//     );
//     _animationController.addListener(() {
//       if (mounted) setState(() => _swipeOffset = _swipeAnimation.value);
//     });
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }

//   void _animateToDelete(double cardWidth) {
//     final currentOffset = _swipeOffset;
//     _animationController.stop();
//     _animationController.reset();

//     _swipeAnimation = Tween<double>(begin: currentOffset, end: -cardWidth).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
//     );

//     _animationController.addStatusListener((status) {
//       if (status == AnimationStatus.completed && mounted) {
//         if (widget.store != null) {
//           // เรียกลบจาก Favorite Controller
//           ref.read(favoriteControllerProvider.notifier).removeFavorite(widget.store!.id);
//         }
//         setState(() {
//           _isSwiped = false;
//           _swipeOffset = 0.0;
//           _isDeleting = false;
//         });
//       }
//     });
//     _animationController.forward(from: 0.0);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final isSkeleton = widget.store == null;

//     final cardContent = Container(
//       width: double.infinity,
//       color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
//       child: isSkeleton ? _buildSkeleton(context) : _buildContent(context),
//     );

//     if (isSkeleton) return cardContent;

//     // ปุ่มลบวงกลมด้านซ้ายเมื่ออยู่ใน Edit Mode
//     final leftDeleteButton = Positioned(
//       left: 16.w,
//       top: 0,
//       bottom: 0,
//       child: Center(
//         child: AnimatedOpacity(
//           opacity: widget.isEditMode ? 1.0 : 0.0,
//           duration: const Duration(milliseconds: 200),
//           child: widget.isEditMode ? GestureDetector(
//             onTap: () => _animationController.forward(from: 0.0),
//             child: Container(
//               padding: EdgeInsets.all(2.w),
//               decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
//               child: Icon(Icons.remove, color: Colors.white, size: 16.sp),
//             ),
//           ) : const SizedBox.shrink(),
//         ),
//       ),
//     );

//     return LayoutBuilder(
//       builder: (context, constraints) {
//         return IntrinsicHeight(
//           child: Stack(
//             clipBehavior: Clip.hardEdge,
//             children: [
//               if (_swipeOffset < 0)
//                 Positioned.fill(
//                   child: GestureDetector(
//                     onTap: () => _animateToDelete(constraints.maxWidth),
//                     child: Container(
//                       color: Colors.red,
//                       alignment: Alignment.centerRight,
//                       padding: EdgeInsets.only(right: 30.w),
//                       child: Icon(Iconsax.trash, color: Colors.white, size: 24.sp),
//                     ),
//                   ),
//                 ),
//               GestureDetector(
//                 onHorizontalDragUpdate: (details) {
//                   setState(() {
//                     _swipeOffset += details.delta.dx;
//                     _swipeOffset = _swipeOffset.clamp(-200.0, 0.0);
//                     if (_swipeOffset.abs() > constraints.maxWidth * 0.4 && !_isDeleting) {
//                       _isDeleting = true;
//                       _animateToDelete(constraints.maxWidth);
//                     }
//                   });
//                 },
//                 onHorizontalDragEnd: (details) {
//                   if (_swipeOffset.abs() > 50) {
//                     setState(() => _swipeOffset = -100.0);
//                   } else {
//                     setState(() => _swipeOffset = 0.0);
//                   }
//                 },
//                 child: Transform.translate(
//                   offset: Offset(_swipeOffset, 0),
//                   child: Stack(children: [cardContent, leftDeleteButton]),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildContent(BuildContext context) {
//     return Material(
//       color: Colors.transparent,
//       child: InkWell(
//         onTap: () => context.push('/store/${widget.store!.id}'),
//         child: Padding(
//           padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
//           child: Row(
//             children: [
//               // ขยับพื้นที่เผื่อปุ่มลบใน Edit Mode
//               AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 width: widget.isEditMode ? 35.w : 0,
//               ),
//               _buildStoreImage(context),
//               SizedBox(width: 12.w),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Text(
//                             widget.store!.name,
//                             style: AppText.h6(context).copyWith(fontWeight: FontWeight.bold),
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ),
//                         if (widget.store!.isPromoted ?? false)
//                           Container(
//                             margin: EdgeInsets.only(left: 4.w),
//                             padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
//                             decoration: BoxDecoration(
//                               color: Colors.grey.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(2.r),
//                             ),
//                             child: Text('AD', style: TextStyle(fontSize: 8.sp, color: Colors.grey)),
//                           ),
//                       ],
//                     ),
//                     SizedBox(height: 4.h),
//                     _buildStoreMeta(context),
//                     SizedBox(height: 4.h),
//                     _buildTags(context),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildStoreMeta(BuildContext context) {
//     return Row(
//       children: [
//         Icon(Icons.star_rounded, color: Colors.orange, size: 16.sp),
//         SizedBox(width: 2.w),
//         Text(
//           widget.store!.rating?.toStringAsFixed(1) ?? 'NEW',
//           style: AppText.bodySmall(context).copyWith(fontWeight: FontWeight.bold),
//         ),
//         Text(
//           ' (${widget.store!.reviewCount ?? 0})',
//           style: AppText.bodySmall(context).copyWith(color: AppText.secondaryTextColor(context)),
//         ),
//         Text(' • ', style: TextStyle(color: Colors.grey.shade400)),
//         Text(
//           '${widget.store!.distance?.toStringAsFixed(1)} กม.',
//           style: AppText.bodySmall(context).copyWith(color: AppText.secondaryTextColor(context)),
//         ),
//       ],
//     );
//   }

//   Widget _buildTags(BuildContext context) {
//     // แสดงหมวดหมู่อาหาร เช่น อาหารตามสั่ง, ก๋วยเตี๋ยว
//     final categories = widget.store!.categories?.join(', ') ?? '';
//     return Text(
//       categories,
//       style: AppText.bodySmall(context).copyWith(color: AppText.secondaryTextColor(context)),
//       maxLines: 1,
//       overflow: TextOverflow.ellipsis,
//     );
//   }

//   Widget _buildStoreImage(BuildContext context) {
//     final imageSize = 70.w; // ปรับขนาดให้เล็กลงกว่า Cart เล็กน้อยตามสไตล์ List ร้านค้า
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(12.r), // โค้งมนมากขึ้นแบบ LINE MAN
//       child: Container(
//         width: imageSize,
//         height: imageSize,
//         color: Colors.grey[200],
//         child: Image.network(
//           resolveMediaUrl(widget.store!.imageUrl) ?? '',
//           fit: BoxFit.cover,
//           errorBuilder: (_, __, ___) => Icon(Icons.store, color: Colors.grey[400]),
//         ),
//       ),
//     );
//   }

//   Widget _buildSkeleton(BuildContext context) {
//     final shimmerColors = AppShimmer.colors(context);
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
//       child: AppShimmer.pattern(
//         context: context,
//         pattern: ShimmerAnimationPattern.shimmerLtr,
//         child: Row(
//           children: [
//             Container(
//               width: 70.w,
//               height: 70.w,
//               decoration: BoxDecoration(color: shimmerColors.skeleton, borderRadius: BorderRadius.circular(12.r)),
//             ),
//             SizedBox(width: 12.w),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Container(width: 150.w, height: 18.h, color: shimmerColors.skeleton),
//                   SizedBox(height: 8.h),
//                   Container(width: 100.w, height: 14.h, color: shimmerColors.skeleton),
//                   SizedBox(height: 4.h),
//                   Container(width: 180.w, height: 12.h, color: shimmerColors.skeleton),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }