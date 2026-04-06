import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/providers/cart_provider.dart';
import 'package:mobile_app/core/providers/profile_provider.dart';
import 'package:mobile_app/core/utils/customer_behavior_score_utils.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/payment_type.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/address/data/datasources/address_local_datasource.dart';
import 'package:mobile_app/features/address/domain/repositories/address_repository.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_item_update_request.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_item_upsert_request.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_update_request.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/features/cart/domain/repositories/cart_repository.dart'
    show CartRepository, CartItemAttributeValue;
import 'package:mobile_app/features/menu/domain/entities/attribute.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';
import 'package:mobile_app/features/menu/presentation/controllers/attribute_selection_controller.dart';
import 'package:mobile_app/features/menu/presentation/controllers/menu_detail_controller.dart';
import 'package:mobile_app/features/menu/presentation/utils/menu_attribute_price_utils.dart';
import 'package:mobile_app/features/menu/presentation/state/attribute_selection_state.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';
import 'package:mobile_app/features/profile/data/datasources/profile_local_datasource.dart';

/// Page for displaying store menu detail.
/// Layout matches [StoreMenuListPage]: image at top, back button, content below (no overlap, no top border radius).
class StoreMenuDetailPage extends ConsumerStatefulWidget {
  final String menuId;
  final String storeId;
  final TransportType orderType;

  /// When editing from checkout: cartId for PUT /cart/:cart_id.
  final int? cartId;

  /// When editing from checkout: cartItemId for updating the item.
  final int? cartItemId;

  /// When editing: initial quantity from cart item.
  final int? initialQuantity;

  /// When editing: initial attribute value IDs from cart item.
  final List<int>? initialAttributeValueIds;

  const StoreMenuDetailPage({
    super.key,
    required this.menuId,
    required this.storeId,
    required this.orderType,
    this.cartId,
    this.cartItemId,
    this.initialQuantity,
    this.initialAttributeValueIds,
  });

  @override
  ConsumerState<StoreMenuDetailPage> createState() =>
      _StoreMenuDetailPageState();
}

class _StoreMenuDetailPageState extends ConsumerState<StoreMenuDetailPage> {
  final double _scrollThreshold = 95.h;
  final double _coverImageHeight = 150.h;

  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;
  int _quantity = 1;
  bool _isAddingToCart = false;

  bool _hasAppliedInitialSelection = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (widget.initialQuantity != null && widget.initialQuantity! > 0) {
      _quantity = widget.initialQuantity!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(attributeSelectionControllerProvider.notifier).clear();
      ref
          .read(menuDetailControllerProvider.notifier)
          .findMenuDetail(menuId: int.parse(widget.menuId));
    });
  }

  void _onScroll() {
    setState(() => _scrollOffset = _scrollController.offset);
  }

  void _applyInitialAttributeSelection(Menu menu) {
    final valueIds = widget.initialAttributeValueIds!;
    final map = <int, Set<int>>{};
    for (final attr in menu.menuAttributes ?? <Attribute>[]) {
      for (final valueId in valueIds) {
        final hasValue = attr.attributeValues.any(
          (v) => v.attributeValueId == valueId,
        );
        if (hasValue) {
          map.putIfAbsent(attr.attributeId, () => <int>{}).add(valueId);
        }
      }
    }
    ref
        .read(attributeSelectionControllerProvider.notifier)
        .setInitialSelection(map);
    _hasAppliedInitialSelection = true;
    if (mounted) setState(() {});
  }

  Future<void> _onDeleteCartItem(int cartItemId) async {
    setState(() => _isAddingToCart = true);
    try {
      final cartRepo = sl<CartRepository>();
      final result = await cartRepo.deleteCartItem(cartItemId: cartItemId);
      if (!mounted) return;
      result.when(
        success: (_) {
          ref.read(cartControllerProvider.notifier).getCartItems();
          if (widget.cartId != null) {
            ref
                .read(cartByIdControllerProvider(widget.cartId!).notifier)
                .getCartById(cartId: widget.cartId!);
          }
          Navigator.of(context).pop();
        },
        error: (failure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(failure.message)));
        },
      );
    } finally {
      if (mounted) setState(() => _isAddingToCart = false);
    }
  }

  Future<void> _saveEditCartItem(Menu menu, int cartId, int cartItemId) async {
    final profile = ref.read(getProfileControllerProvider).valueOrNull;
    if (!customerMeetsMinimumBehaviorScore(profile) &&
        _quantity > (widget.initialQuantity ?? 1)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(kCustomerLowBehaviorScoreMessage)),
      );
      return;
    }

    setState(() => _isAddingToCart = true);
    try {
      await ref
          .read(cartByIdControllerProvider(cartId).notifier)
          .getCartById(cartId: cartId);
      final cart = ref.read(cartByIdControllerProvider(cartId)).valueOrNull;
      if (cart == null || !mounted) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('ไม่พบตะกร้า')));
        }
        return;
      }
      final cartUpdateRequest = CartUpdateRequest(
        orderType: cart.orderType,
        paymentType: cart.paymentType,
        contactName: cart.snapshotContactName,
        contactPhoneNumber: cart.snapshotContactPhoneNumber,
        addressName: cart.snapshotAddressName,
        addressLine1: cart.snapshotAddressLine1,
        addressLine2: cart.snapshotAddressLine2,
        subDistrict: cart.snapshotSubDistrict,
        district: cart.snapshotDistrict,
        province: cart.snapshotProvince,
        zipCode: cart.snapshotZipCode,
        latitude: cart.snapshotLatitude,
        longitude: cart.snapshotLongitude,
        note: cart.snapshotNote,
      );
      final cartRepo = sl<CartRepository>();
      final updateCartResult = await cartRepo.updateCart(
        cartId: cartId,
        request: cartUpdateRequest,
      );
      if (updateCartResult.isFailure) {
        if (mounted) {
          updateCartResult.when(
            success: (_) {},
            error: (f) => ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(f.message))),
          );
        }
        return;
      }
      if (!mounted) return;
      final selectionState = ref.read(attributeSelectionControllerProvider);
      final selected = selectionState.selected;
      final attributeValues = <CartItemAttributeValueUpsert>[];
      for (final valueIds in selected.values) {
        for (final valueId in valueIds) {
          attributeValues.add(
            CartItemAttributeValueUpsert(attributeValueId: valueId),
          );
        }
      }
      final itemUpdateRequest = CartItemUpdateRequest(
        quantity: _quantity,
        attributeValues: attributeValues,
        additionalRequest: null,
      );
      final updateItemResult = await cartRepo.updateCartItem(
        cartItemId: cartItemId,
        request: itemUpdateRequest,
      );
      if (!mounted) return;
      updateItemResult.when(
        success: (_) {
          ref.read(cartControllerProvider.notifier).getCartItems();
          ref
              .read(cartByIdControllerProvider(cartId).notifier)
              .getCartById(cartId: cartId);
          Navigator.of(context).pop();
        },
        error: (failure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(failure.message)));
        },
      );
    } finally {
      if (mounted) setState(() => _isAddingToCart = false);
    }
  }

  Future<void> _onAddToCartTap(Menu menu) async {
    final controller = ref.read(attributeSelectionControllerProvider.notifier);
    if (!controller.validateRequired(menu.menuAttributes ?? [])) return;

    final cartId = widget.cartId;
    final cartItemId = widget.cartItemId;
    if (cartId != null && cartItemId != null) {
      await _saveEditCartItem(menu, cartId, cartItemId);
      return;
    }

    final profile = ref.read(getProfileControllerProvider).valueOrNull;
    if (!customerMeetsMinimumBehaviorScore(profile)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(kCustomerLowBehaviorScoreMessage)),
      );
      return;
    }

    final storeIdInt = int.tryParse(widget.storeId);
    final carts = ref.read(cartControllerProvider).valueOrNull;
    final storeCarts = storeIdInt != null && carts != null
        ? carts.where((c) => c.storeId == storeIdInt).toList()
        : <Cart>[];
    final cartForStore = storeCarts.isNotEmpty ? storeCarts.first : null;

    PaymentType? paymentType;
    String contactName;
    String contactPhoneNumber;
    String addressName;
    String addressLine1;
    String? addressLine2;
    String subDistrict;
    String district;
    String province;
    String zipCode;
    double latitude;
    double longitude;
    String? note;

    if (cartForStore != null) {
      paymentType = cartForStore.paymentType;
      contactName = cartForStore.snapshotContactName;
      contactPhoneNumber = cartForStore.snapshotContactPhoneNumber;
      addressName = cartForStore.snapshotAddressName;
      addressLine1 = cartForStore.snapshotAddressLine1;
      addressLine2 = cartForStore.snapshotAddressLine2;
      subDistrict = cartForStore.snapshotSubDistrict;
      district = cartForStore.snapshotDistrict;
      province = cartForStore.snapshotProvince;
      zipCode = cartForStore.snapshotZipCode;
      latitude = cartForStore.snapshotLatitude;
      longitude = cartForStore.snapshotLongitude;
      note = cartForStore.snapshotNote;
    } else {
      final orderRepo = sl<OrderRepository>();
      final orderResult = await orderRepo.findOrderHistoryPagination(
        page: 1,
        pageSize: 1,
        search: '',
        sortField: 'ordered_at',
        sortType: 'desc',
      );
      final latestOrder = orderResult.when(
        success: (paged) => paged.items.isNotEmpty ? paged.items.first : null,
        error: (_) => null,
      );
      paymentType = latestOrder?.paymentType ?? PaymentType.cash;

      // Prefer the currently selected location/address from local storage
      // so add-to-cart uses the same lat/lng shown on Home.
      final addressLocalDataSource = sl<AddressLocalDataSource>();
      final currentLocationAddress = await addressLocalDataSource
          .getCurrentLocationAddress();

      if (currentLocationAddress != null) {
        contactName = currentLocationAddress.contactName;
        contactPhoneNumber = currentLocationAddress.contactPhoneNumber;
        addressName = currentLocationAddress.addressName;
        addressLine1 = currentLocationAddress.addressLine1;
        addressLine2 = currentLocationAddress.addressLine2;
        subDistrict = currentLocationAddress.subDistrict;
        district = currentLocationAddress.district;
        province = currentLocationAddress.province;
        zipCode = currentLocationAddress.zipCode;
        latitude = currentLocationAddress.latitude;
        longitude = currentLocationAddress.longitude;
        note = currentLocationAddress.savedAddress?.note;
      } else {
        final addressRepo = sl<AddressRepository>();
        final addressResult = await addressRepo.findAddressPagination(
          offset: 0,
          size: 1,
        );
        final firstAddress = addressResult.when(
          success: (paged) => paged.items.isNotEmpty ? paged.items.first : null,
          error: (_) => null,
        );
        if (firstAddress == null) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('กรุณาเพิ่มที่อยู่ก่อน')),
          );
          return;
        }
        contactName = firstAddress.contactName;
        contactPhoneNumber = firstAddress.contactPhoneNumber;
        addressName = firstAddress.addressName;
        addressLine1 = firstAddress.addressLine1;
        addressLine2 = firstAddress.addressLine2;
        subDistrict = firstAddress.subDistrict;
        district = firstAddress.district;
        province = firstAddress.province;
        zipCode = firstAddress.zipCode;
        latitude = firstAddress.latitude;
        longitude = firstAddress.longitude;
        note = firstAddress.note;
      }
    }

    // Ensure contact info is present (fallback to profile when missing).
    if (contactName.trim().isEmpty || contactPhoneNumber.trim().isEmpty) {
      final profileLocalDataSource = sl<ProfileLocalDataSource>();
      final profile = await profileLocalDataSource.getProfile();
      contactName = contactName.trim().isNotEmpty
          ? contactName
          : (profile?.fullName ?? '');
      contactPhoneNumber = contactPhoneNumber.trim().isNotEmpty
          ? contactPhoneNumber
          : (profile?.phoneNumber ?? '');
    }

    final selectionState = ref.read(attributeSelectionControllerProvider);
    final selected = selectionState.selected;
    final attributeValues = <CartItemAttributeValue>[];
    for (final attr in menu.menuAttributes ?? <Attribute>[]) {
      final valueIds = selected[attr.attributeId];
      if (valueIds != null) {
        for (final valueId in valueIds) {
          attributeValues.add(
            CartItemAttributeValue(
              attributeId: attr.attributeId,
              attributeValueId: valueId,
              isActive: true,
            ),
          );
        }
      }
    }

    setState(() => _isAddingToCart = true);
    try {
      final cartRepo = sl<CartRepository>();
      final result = await cartRepo.addItemToCart(
        menuId: menu.menuId,
        quantity: _quantity,
        attributeValues: attributeValues,
        additionalRequest: null,
        orderType: widget.orderType,
        paymentType: paymentType,
        contactName: contactName,
        contactPhoneNumber: contactPhoneNumber,
        addressName: addressName,
        addressLine1: addressLine1,
        addressLine2: addressLine2,
        subDistrict: subDistrict,
        district: district,
        province: province,
        zipCode: zipCode,
        latitude: latitude,
        longitude: longitude,
        note: note,
      );
      if (!mounted) return;
      result.when(
        success: (_) {
          ref.read(cartControllerProvider.notifier).getCartItems();
          Navigator.of(context).pop();
        },
        error: (failure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(failure.message)));
        },
      );
    } finally {
      if (mounted) setState(() => _isAddingToCart = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final menuDetailState = ref.watch(menuDetailControllerProvider);
    final profile = ref.watch(getProfileControllerProvider).valueOrNull;
    final customerMeetsBehaviorScore = customerMeetsMinimumBehaviorScore(
      profile,
    );

    return menuDetailState.when(
      data: (menu) {
        if (menu == null) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Text(
                  'ไม่พบรายละเอียดเมนู',
                  style: AppText.bodyMedium(context),
                ),
              ),
            ),
          );
        }
        if (widget.initialAttributeValueIds != null &&
            widget.initialAttributeValueIds!.isNotEmpty &&
            !_hasAppliedInitialSelection) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_hasAppliedInitialSelection) {
              _applyInitialAttributeSelection(menu);
            }
          });
        }
        return Scaffold(
          body: Stack(
            children: [
              CustomScrollView(
                controller: _scrollController,
                physics: const ClampingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: _coverImageHeight,
                          width: double.infinity,
                          child: _MenuCoverImage(imagePath: menu.menuImagePath),
                        ),
                        _buildContent(context, menu),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _buildAppBarOverlay(context, menu),
              ),
            ],
          ),
          bottomNavigationBar: _StoreMenuDetailBottomBar(
            menu: menu,
            quantity: _quantity,
            onQuantityChanged: (q) => setState(() => _quantity = q),
            onAddToCartTap: () => _onAddToCartTap(menu),
            onDeleteItemTap: widget.cartItemId != null
                ? () => _onDeleteCartItem(widget.cartItemId!)
                : null,
            isEditMode: widget.cartItemId != null,
            isLoading: _isAddingToCart,
            customerMeetsBehaviorScore: customerMeetsBehaviorScore,
            initialQuantity: widget.initialQuantity,
          ),
        );
      },
      error: (error, _) => Scaffold(
        body: Center(
          child: Text('Error: $error', style: AppText.bodyMedium(context)),
        ),
      ),
      loading: () => Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }

  /// App bar overlay: SafeArea only at top so content starts from screen edge; back + title when scrolled.
  Widget _buildAppBarOverlay(BuildContext context, Menu menu) {
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final backgroundColor = _scrollOffset >= _scrollThreshold
        ? scaffoldBg
        : Colors.transparent;
    final showTitle = _scrollOffset >= _scrollThreshold;

    Widget titleWidget = const SizedBox.shrink();
    if (showTitle) {
      titleWidget = Text(
        menu.menuName,
        style: AppText.h5(context).copyWith(
          fontWeight: FontWeight.w600,
          color: AppText.primaryTextColor(context),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return Container(
      color: backgroundColor,
      child: SafeArea(
        top: true,
        bottom: false,
        child: Container(
          height: kToolbarHeight,
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Padding(
                padding: EdgeInsets.only(left: 8.w),
                child: Material(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    customBorder: const CircleBorder(),
                    child: Padding(
                      padding: EdgeInsets.all(10.w),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 20.sp,
                        color: AppText.primaryTextColor(context),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(child: titleWidget),
            ],
          ),
        ),
      ),
    );
  }

  /// Content below image: no overlap, no top-left/top-right border radius.
  Widget _buildContent(BuildContext context, Menu menu) {
    final sectionBg = Theme.of(context).scaffoldBackgroundColor;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: sectionBg,
        borderRadius: BorderRadius.zero,
      ),
      padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            menu.menuName,
            style: AppText.h5(context).copyWith(
              fontWeight: FontWeight.w700,
              color: AppText.primaryTextColor(context),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (menu.menuDescription != null &&
              menu.menuDescription!.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Text(
              menu.menuDescription!,
              style: AppText.bodyMedium(
                context,
              ).copyWith(color: AppText.secondaryTextColorDarker(context)),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          SizedBox(height: 16.h),
          Divider(height: 1, thickness: 1, color: Colors.grey[300]),
          if (menu.menuAttributes != null &&
              menu.menuAttributes!.isNotEmpty) ...[
            ...menu.menuAttributes!.map(
              (attr) => _AttributeSection(attribute: attr),
            ),
          ],
          SizedBox(height: 18.h),
          Text(
            'รายละเอียดเพิ่มเติม',
            style: AppText.h6(context).copyWith(
              fontWeight: FontWeight.w600,
              color: AppText.primaryTextColor(context),
            ),
          ),
          SizedBox(height: 4.h),
          TextField(
            decoration: InputDecoration(
              hintText: 'เช่น ไม่เอาผัก',
              hintStyle: AppText.bodyMedium(
                context,
              ).copyWith(color: AppText.secondaryTextColor(context)),
              filled: true,
              fillColor: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey[850]
                  : Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: Colors.grey[400]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: Colors.grey[400]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: Colors.grey[400]!),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 10.h,
              ),
            ),
            maxLines: 3,
            minLines: 1,
            style: AppText.bodyMedium(
              context,
            ).copyWith(color: AppText.primaryTextColor(context)),
          ),
          SizedBox(height: 200.h),
        ],
      ),
    );
  }
}

/// Bottom bar: style like [StoreMenuCartBottomBarWidget]; row: Add to cart | - quantity + | total (Baht).
/// In edit mode: minus can go to 0; when quantity is 0, button is red with "Remove item".
class _StoreMenuDetailBottomBar extends ConsumerWidget {
  final Menu menu;
  final int quantity;
  final void Function(int) onQuantityChanged;
  final VoidCallback? onAddToCartTap;
  final VoidCallback? onDeleteItemTap;
  final bool isEditMode;
  final bool isLoading;
  final bool customerMeetsBehaviorScore;
  final int? initialQuantity;

  const _StoreMenuDetailBottomBar({
    required this.menu,
    required this.quantity,
    required this.onQuantityChanged,
    this.onAddToCartTap,
    this.onDeleteItemTap,
    this.isEditMode = false,
    this.isLoading = false,
    required this.customerMeetsBehaviorScore,
    this.initialQuantity,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectionState = ref.watch(attributeSelectionControllerProvider);
    final selected = selectionState.selected;
    final optionTotal = sumSelectedAttributePrices(menu, selected);
    final unitPrice = menu.menuPrice + optionTotal;
    final totalPrice = unitPrice * quantity;
    final primaryText = AppText.primaryTextColor(context);
    final baselineQty = initialQuantity ?? 1;
    final canIncrementQty =
        customerMeetsBehaviorScore || (isEditMode && quantity < baselineQty);
    final isDeleteMode = isEditMode && quantity == 0 && onDeleteItemTap != null;
    final canSubmitPrimary =
        isDeleteMode ||
        customerMeetsBehaviorScore ||
        (isEditMode && quantity <= baselineQty);

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 1,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: (quantity > 1 || (isEditMode && quantity > 0))
                          ? () => onQuantityChanged(quantity - 1)
                          : null,
                      child: Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 231, 231, 231),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '−',
                            style:
                                AppText.button(
                                  (quantity > 1 || (isEditMode && quantity > 0))
                                      ? primaryText
                                      : Colors.grey[400],
                                ).copyWith(
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      '$quantity',
                      style: AppText.bodyMedium(
                        context,
                      ).copyWith(fontWeight: FontWeight.bold, fontSize: 16.sp),
                    ),
                    SizedBox(width: 12.w),
                    GestureDetector(
                      onTap: canIncrementQty
                          ? () => onQuantityChanged(quantity + 1)
                          : null,
                      child: Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: BoxDecoration(
                          color: canIncrementQty
                              ? Colors.grey[300]
                              : Colors.grey[200],
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '+',
                            style:
                                AppText.button(
                                  canIncrementQty
                                      ? primaryText
                                      : Colors.grey[400]!,
                                ).copyWith(
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : (!canSubmitPrimary && !isDeleteMode)
                        ? null
                        : () {
                            if (isDeleteMode) {
                              onDeleteItemTap?.call();
                              return;
                            }
                            final controller = ref.read(
                              attributeSelectionControllerProvider.notifier,
                            );
                            final isValid = controller.validateRequired(
                              menu.menuAttributes ?? [],
                            );
                            if (!isValid) return;
                            onAddToCartTap?.call();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDeleteMode
                          ? AppColors.error
                          : AppColors.primary,
                      foregroundColor: AppColors.white,
                      disabledBackgroundColor: Colors.grey[400],
                      disabledForegroundColor: Colors.grey[200],
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 10.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 0,
                    ),
                    child: isLoading
                        ? SizedBox(
                            height: 24.h,
                            width: 24.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : isDeleteMode
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'ลบรายการ',
                                style: AppText.button(AppColors.white).copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.sp,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isEditMode ? 'อัปเดต' : 'ใส่ตะกร้า',
                                style: AppText.button(AppColors.white).copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18.sp,
                                ),
                              ),
                              Text(
                                formatCurrency(totalPrice, decimalDigits: 0),
                                style: AppText.button(AppColors.white).copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18.sp,
                                ),
                              ),
                            ],
                          ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One attribute block: topic + arrow (tap to expand/collapse), hint text, then checkbox or radio per value.
class _AttributeSection extends ConsumerStatefulWidget {
  final Attribute attribute;

  const _AttributeSection({required this.attribute});

  @override
  ConsumerState<_AttributeSection> createState() => _AttributeSectionState();
}

class _AttributeSectionState extends ConsumerState<_AttributeSection> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final attribute = widget.attribute;
    final theme = Theme.of(context);
    final primary = AppText.primaryTextColor(context);
    final selectionState = ref.watch(attributeSelectionControllerProvider);
    final controller = ref.read(attributeSelectionControllerProvider.notifier);
    final isSelected = selectionState.isSelected;
    final selectedCount = selectionState.selectedCount;
    final maxSelectable = attribute.isMultiple
        ? (attribute.selectedCount > 0
              ? attribute.selectedCount
              : attribute.totalCount)
        : 1;

    return Padding(
      padding: EdgeInsets.only(top: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    attribute.topic,
                    style: AppText.h6(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600, color: primary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (attribute.isRequired) ...[
                  Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: () {
                      final hasSelection =
                          selectedCount(attribute.attributeId) > 0;
                      final isGreen = hasSelection;
                      final isError =
                          attribute.isRequired &&
                          !hasSelection &&
                          selectionState.hasError;
                      return Container(
                        padding: EdgeInsets.only(
                          left: isGreen ? 0 : 5.w,
                          right: 5.w,
                          top: 0,
                          bottom: 0,
                        ),
                        decoration: BoxDecoration(
                          color: isError
                              ? AppColors.error
                              : isGreen
                              ? theme.colorScheme.primary.withOpacity(0.12)
                              : Colors.black.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (isGreen) ...[
                              Icon(
                                Iconsax.tick_circle,
                                size: 18.sp,
                                color: theme.colorScheme.primary,
                              ),
                              SizedBox(width: 2.w),
                            ],
                            Text(
                              'ต้องระบุ',
                              style: AppText.bodySmall(context).copyWith(
                                color: isError
                                    ? Colors.white
                                    : isGreen
                                    ? theme.colorScheme.primary
                                    : Colors.black87,
                                fontWeight: FontWeight.w600,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      );
                    }(),
                  ),
                ],
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  child: Icon(Iconsax.arrow_down, size: 20.sp, color: primary),
                ),
              ],
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            attribute.isMultiple
                ? 'เลือกได้สูงสุด $maxSelectable ข้อ'
                : 'กรุณาเลือก 1 ข้อ',
            style: AppText.bodyMedium(
              context,
            ).copyWith(color: AppText.secondaryTextColorDarker(context)),
          ),
          if (_expanded) ...[
            SizedBox(height: 12.h),
            ...attribute.attributeValues.map((value) {
              final isValueSelected = isSelected(
                attribute.attributeId,
                value.attributeValueId,
              );
              final count = selectedCount(attribute.attributeId);
              final disabled =
                  attribute.isMultiple &&
                  !isValueSelected &&
                  count >= maxSelectable;

              void onToggle() {
                if (disabled) return;
                controller.toggle(
                  attributeId: attribute.attributeId,
                  valueId: value.attributeValueId,
                  isMultiple: attribute.isMultiple,
                  totalCount: maxSelectable,
                );
              }

              return InkWell(
                onTap: onToggle,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Row(
                    children: [
                      if (attribute.isMultiple)
                        _CustomCheckbox(
                          isSelected: isValueSelected,
                          onTap: onToggle,
                          primaryColor: theme.colorScheme.primary,
                          disabled: disabled,
                        )
                      else
                        _CustomRadio(
                          isSelected: isValueSelected,
                          onTap: onToggle,
                          primaryColor: theme.colorScheme.primary,
                        ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          value.topic,
                          style: AppText.bodyMedium(
                            context,
                          ).copyWith(color: primary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        formatCurrency(value.price, decimalDigits: 0),
                        style: AppText.bodyMedium(
                          context,
                        ).copyWith(color: primary),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
          SizedBox(height: 16.h),
          Divider(height: 1, thickness: 1, color: Colors.grey[300]),
        ],
      ),
    );
  }
}

/// Custom radio: larger circle; unselected = black 0.5 border, selected = primary thicker border, center transparent.
class _CustomRadio extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;
  final Color primaryColor;

  const _CustomRadio({
    required this.isSelected,
    required this.onTap,
    required this.primaryColor,
  });

  static const double _size = 22.0;
  static const double _borderWidthUnselected = 2.5;
  static const double _borderWidthSelected = 7;

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected
        ? primaryColor
        : Colors.black.withOpacity(0.2);
    final borderWidth = isSelected
        ? _borderWidthSelected
        : _borderWidthUnselected;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: _size.r,
          height: _size.r,
          child: Center(
            child: Container(
              width: _size.r,
              height: _size.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
                border: Border.all(color: borderColor, width: borderWidth),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom checkbox: same size as _CustomRadio; unselected = border only, selected = fill primary, no inner border, white check.
class _CustomCheckbox extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;
  final Color primaryColor;
  final bool disabled;

  const _CustomCheckbox({
    required this.isSelected,
    required this.onTap,
    required this.primaryColor,
    this.disabled = false,
  });

  static const double _size = 22.0;
  static const double _borderWidthUnselected = 2.5;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: disabled ? null : onTap,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4.r),
        ),
        child: SizedBox(
          width: _size.r,
          height: _size.r,
          child: Center(
            child: Container(
              width: _size.r,
              height: _size.r,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4.r),
                color: isSelected ? primaryColor : Colors.transparent,
                border: isSelected
                    ? null
                    : Border.all(
                        color: Colors.black.withOpacity(0.2),
                        width: _borderWidthUnselected,
                      ),
              ),
              child: isSelected
                  ? Center(
                      child: Icon(
                        Icons.check,
                        size: 18.sp,
                        color: Colors.white,
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width menu cover image for detail page (no top radius).
class _MenuCoverImage extends StatelessWidget {
  final String? imagePath;

  const _MenuCoverImage({this.imagePath});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholderColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final iconColor = isDark ? Colors.grey[600]! : Colors.grey[400]!;

    final resolvedUrl = resolveMediaUrl(imagePath);
    if (resolvedUrl == null || resolvedUrl.isEmpty) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        color: placeholderColor,
        child: Center(
          child: Icon(Icons.restaurant, color: iconColor, size: 48.sp),
        ),
      );
    }

    return Image.network(
      resolvedUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: double.infinity,
          height: double.infinity,
          color: placeholderColor,
          child: Center(
            child: Icon(Icons.broken_image, color: iconColor, size: 48.sp),
          ),
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: double.infinity,
          height: double.infinity,
          color: placeholderColor,
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
              strokeWidth: 2,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        );
      },
    );
  }
}
