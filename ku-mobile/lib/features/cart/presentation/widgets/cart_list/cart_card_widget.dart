import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_shimmer.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/providers/cart_provider.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/core/types/transport_type.dart';

class CartCardWidget extends ConsumerStatefulWidget {
  final Cart? cart; // nullable - when null shows skeleton
  final bool isEditMode;

  const CartCardWidget({
    super.key,
    this.cart, // optional parameter
    this.isEditMode = false,
  });

  @override
  ConsumerState<CartCardWidget> createState() => _CartCardWidgetState();
}

class _CartCardWidgetState extends ConsumerState<CartCardWidget>
    with SingleTickerProviderStateMixin {
  bool _isDeleteButtonPressed = false;
  bool _isSwiped = false;
  double _swipeOffset = 0.0;
  bool _isDeleting = false; // Flag to prevent duplicate delete calls
  bool _isOpeningCheckout = false;
  late AnimationController _animationController;
  late Animation<double> _swipeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _swipeAnimation = Tween<double>(begin: 0.0, end: -100.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.addListener(() {
      if (mounted) {
        setState(() {
          _swipeOffset = _swipeAnimation.value;
        });
      }
    });
    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _isSwiped = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _animateCardToLeft() {
    _animationController.forward(from: 0.0);
  }

  void _animateToDelete(double cardWidth) {
    // Animate card to 100% slide before deleting
    final currentOffset = _swipeOffset;
    _animationController.stop();
    _animationController.reset();

    // Create animation from current offset to -cardWidth (100%)
    _swipeAnimation = Tween<double>(begin: currentOffset, end: -cardWidth)
        .animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );

    // Add one-time status listener for delete animation
    void deleteStatusListener(AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        if (mounted) {
          // Delete cart after animation completes
          if (widget.cart != null) {
            ref
                .read(cartControllerProvider.notifier)
                .deleteCart(cartId: widget.cart!.cartId);
          }
          // Reset state
          setState(() {
            _isSwiped = false;
            _swipeOffset = 0.0;
            _isDeleting = false;
          });
          _animationController.removeStatusListener(deleteStatusListener);
          // Reset animation for next use (swipe left)
          _swipeAnimation = Tween<double>(begin: 0.0, end: -100.0).animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Curves.easeOut,
            ),
          );
        }
      }
    }

    _animationController.addStatusListener(deleteStatusListener);
    setState(() {
      _isSwiped = true;
    });
    _animationController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    // Multiple cards can be swiped at the same time - no need to close other cards

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSkeleton = widget.cart == null;

    final cardContent = Container(
      width: double.infinity,
      color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      child: isSkeleton ? _buildSkeleton(context) : _buildContent(context),
    );

    // Wrap with Dismissible only if cart is not null
    if (isSkeleton) {
      return cardContent;
    }

    // Delete button on left (from edit mode) - separate from card content
    final leftDeleteButton = Positioned(
      left: 16.w,
      top: 0,
      bottom: 0,
      child: Center(
        child: AnimatedOpacity(
          opacity: widget.isEditMode ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          child: AnimatedScale(
            scale: widget.isEditMode ? 1.0 : 0.8,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: AnimatedSlide(
              offset: widget.isEditMode ? Offset.zero : const Offset(-0.5, 0),
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: IgnorePointer(
                ignoring: !widget.isEditMode,
                child: GestureDetector(
                  onTap: () {
                    if (_isSwiped) {
                      // Card is already swiped - delete on tap
                      ref
                          .read(cartControllerProvider.notifier)
                          .deleteCart(cartId: widget.cart!.cartId);
                      setState(() {
                        _isSwiped = false;
                        _swipeOffset = 0.0;
                        _isDeleteButtonPressed = false;
                      });
                    } else {
                      // First tap from edit mode - animate card to left
                      _animateCardToLeft();
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 18.w,
                    height: 18.w,
                    decoration: BoxDecoration(
                      color: _isDeleteButtonPressed
                          ? Colors.red.shade700
                          : Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isDeleteButtonPressed ? Icons.delete : Icons.remove,
                      color: Colors.white,
                      size: 15.sp,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return IntrinsicHeight(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // Red background (full width, stick position - outside GestureDetector)
              // Show immediately when swiping left (not just when _isSwiped)
              // Make entire red background tappable for delete
              if (_swipeOffset < 0)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () {
                      ref
                          .read(cartControllerProvider.notifier)
                          .deleteCart(cartId: widget.cart!.cartId);
                      setState(() {
                        _isSwiped = false;
                        _swipeOffset = 0.0;
                      });
                    },
                    child: Container(color: Colors.red),
                  ),
                ),
              // Delete icon (stick position - always at right: 16.w)
              if (_isSwiped)
                Positioned(
                  right: 29.w,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Icon(
                      Iconsax.trash,
                      color: Colors.white,
                      size: 24.sp,
                    ),
                  ),
                ),
              // GestureDetector for swipe (only wraps card content)
              // Card content will slide over delete button and red background
              GestureDetector(
                onHorizontalDragUpdate: (details) {
                  setState(() {
                    // Allow swipe both left and right
                    if (details.delta.dx < 0) {
                      // Swipe left (negative delta)
                      _swipeOffset += details.delta.dx;
                      // Clamp to prevent swiping too far
                      _swipeOffset = _swipeOffset.clamp(-200.0, 0.0);

                      // Check if swipe exceeds 40% - animate to 100% then delete
                      final cardWidth = constraints.maxWidth;
                      if (_swipeOffset.abs() > cardWidth * 0.4 &&
                          !_isDeleting) {
                        _isDeleting = true;
                        // Animate to 100% slide, then delete after animation completes
                        _animateToDelete(cardWidth);
                        return;
                      }

                      // Show delete button if swiped more than threshold
                      if (_swipeOffset.abs() > 50.0) {
                        _isSwiped = true;
                      }
                    } else if (details.delta.dx > 0 && _swipeOffset < 0) {
                      // Swipe right (positive delta) when card is already swiped
                      _swipeOffset += details.delta.dx;
                      // Clamp to prevent swiping too far right
                      _swipeOffset = _swipeOffset.clamp(-200.0, 0.0);
                      // Keep delete button visible (stick position) until swipe right exceeds threshold
                      // Card will slide over the delete button
                      if (_swipeOffset.abs() < 50.0) {
                        // Still keep _isSwiped = true, delete button stays in place
                        // Card slides over it
                      }
                    }
                  });
                },
                onHorizontalDragEnd: (details) {
                  final cardWidth = constraints.maxWidth;
                  final swipePercentage =
                      (_swipeOffset.abs() / cardWidth) * 100;

                  if (_swipeOffset < 0) {
                    // Swipe left
                    if (swipePercentage > 40 && !_isDeleting) {
                      // Swipe more than 40% - animate to 100% then delete
                      _isDeleting = true;
                      _animateToDelete(constraints.maxWidth);
                    } else if (swipePercentage > 10) {
                      // Swipe between 10-40% - show delete button
                      setState(() {
                        _swipeOffset = -100.0;
                        _isSwiped = true;
                      });
                    } else {
                      // Swipe less than 10% - snap back
                      setState(() {
                        _swipeOffset = 0.0;
                        _isSwiped = false;
                      });
                    }
                  } else {
                    // Swipe right - check if swiped enough to close
                    if (_swipeOffset.abs() < 50.0) {
                      // Swiped right enough - close delete button
                      setState(() {
                        _swipeOffset = 0.0;
                        _isSwiped = false;
                      });
                    } else {
                      // Swiped right but not enough - keep delete button visible
                      // Card slides over delete button, delete button stays in place
                      setState(() {
                        _swipeOffset = 0.0;
                        // Keep _isSwiped = true so delete button stays visible
                      });
                    }
                  }
                },
                child: Transform.translate(
                  offset: Offset(_swipeOffset, 0),
                  child: SizedBox(
                    width: constraints.maxWidth,
                    child: IntrinsicHeight(
                      child: Stack(children: [cardContent, leftDeleteButton]),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    final shimmerColors = AppShimmer.colors(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: AppShimmer.pattern(
        context: context,
        pattern: ShimmerAnimationPattern.shimmerLtr,
        child: Row(
          children: [
            // Store image skeleton
            Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                color: shimmerColors.skeleton,
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            SizedBox(width: 12.w),
            // Store info column skeleton
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row 1: Store name skeleton
                  Container(
                    width: 150.w,
                    height: 20.h,
                    decoration: BoxDecoration(
                      color: shimmerColors.skeleton,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  // Row 2: Item count and menu names skeleton
                  Container(
                    width: 200.w,
                    height: 16.h,
                    decoration: BoxDecoration(
                      color: shimmerColors.skeleton,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  // Row 3: Delivery status skeleton
                  Container(
                    width: 120.w,
                    height: 14.h,
                    decoration: BoxDecoration(
                      color: shimmerColors.skeleton,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          if (widget.cart == null || _isOpeningCheckout) return;
          setState(() => _isOpeningCheckout = true);
          try {
            final cartId = widget.cart!.cartId;
            ref.invalidate(cartByIdControllerProvider(cartId));
            await ref
                .read(cartByIdControllerProvider(cartId).notifier)
                .getCartById(cartId: cartId);
            if (!context.mounted) return;
            await context.push('/order/checkout/$cartId');
            if (!mounted) return;
            await ref.read(cartControllerProvider.notifier).getCartItems();
          } finally {
            if (mounted) {
              setState(() => _isOpeningCheckout = false);
            }
          }
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                width: widget.isEditMode ? 40.w : 0,
              ),
              // Store image
              _buildStoreImage(context),
              SizedBox(width: 12.w),
              // Store info column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row 1: Store name
                    Text(
                      widget.cart!.storeName,
                      style: AppText.h6(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppText.primaryTextColor(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    // Row 2: Item count and menu names
                    _buildItemCountAndMenuNames(context),
                    SizedBox(height: 4.h),
                    // Row 3: Delivery/Pickup/Closed status
                    _buildDeliveryStatus(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStoreImage(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholderColor = isDark ? Colors.grey[800] : Colors.grey[200];
    final iconColor = isDark ? Colors.grey[600] : Colors.grey[400];
    final imageSize = 80.w;

    final resolvedUrl = resolveMediaUrl(widget.cart!.storeImageUrl);
    if (resolvedUrl == null || resolvedUrl.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          width: imageSize,
          height: imageSize,
          decoration: BoxDecoration(color: placeholderColor),
          child: Icon(Icons.store, color: iconColor, size: 32.sp),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        width: imageSize,
        height: imageSize,
        decoration: BoxDecoration(color: placeholderColor),
        child: Image.network(
          resolvedUrl,
          fit: BoxFit.cover,
          width: imageSize,
          height: imageSize,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: placeholderColor,
              child: Icon(Icons.broken_image, color: iconColor, size: 32.sp),
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              color: placeholderColor,
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                      : null,
                  strokeWidth: 2,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildItemCountAndMenuNames(BuildContext context) {
    final itemCount = widget.cart!.items.length;
    final menuNames = widget.cart!.items.map((item) => item.menuName).toList();

    String menuText;
    if (menuNames.isEmpty) {
      return Text(
        '0 รายการ',
        style: AppText.bodyMedium(
          context,
        ).copyWith(color: AppText.primaryTextColor(context)),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    } else {
      menuText = menuNames.join(', ');
    }

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$itemCount รายการ',
            style: AppText.bodyMedium(
              context,
            ).copyWith(color: AppText.primaryTextColor(context)),
          ),
          TextSpan(
            text: ' · ',
            style: AppText.bodyMedium(
              context,
            ).copyWith(color: AppText.secondaryTextColor(context)),
          ),
          TextSpan(
            text: menuText,
            style: AppText.bodyMedium(
              context,
            ).copyWith(color: AppText.secondaryTextColor(context)),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildDeliveryStatus(BuildContext context) {
    if (!widget.cart!.isOpen) {
      return Text(
        'ปิดอยู่',
        style: AppText.bodyMedium(
          context,
        ).copyWith(fontWeight: FontWeight.bold, color: AppColors.error),
      );
    }

    if (widget.cart!.orderType == TransportType.delivery) {
      return Text(
        'จัดส่งที่ ${widget.cart!.snapshotAddressName}',
        style: AppText.bodyMedium(
          context,
        ).copyWith(color: AppText.primaryTextColor(context)),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    } else {
      return Text(
        'สั่งไว้รับเลย',
        style: AppText.bodyMedium(
          context,
        ).copyWith(color: AppText.primaryTextColor(context)),
      );
    }
  }
}
