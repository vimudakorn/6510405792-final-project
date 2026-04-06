import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mobile_app/core/routes/store_navigation_utils.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/providers/cart_provider.dart';
import 'package:mobile_app/core/providers/profile_provider.dart';
import 'package:mobile_app/core/utils/customer_behavior_score_utils.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_update_request.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/core/types/payment_type.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/providers/order_provider.dart';
import 'package:mobile_app/features/address/domain/entities/address.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_address_section_widget.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_cart_item_card_widget.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_fixed_order_button_widget.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_order_items_header_widget.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_payment_method_display_card_widget.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_summary_section_widget.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_transport_type_toggle_widget.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_transport_type_selection_section_widget.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_pickup_section_widget.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_contact_edit_bottom_sheet_widget.dart';
import 'package:mobile_app/core/types/store_type.dart';

/// Page for checkout preparation
/// Receives cartId from route parameter
class CheckoutPage extends ConsumerStatefulWidget {
  final String cartId;

  const CheckoutPage({super.key, required this.cartId});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  PaymentType _selectedPaymentType = PaymentType.cash;
  TransportType _selectedTransportType = TransportType.pickup;
  bool _hasInitializedFromCart = false;
  bool _isUpdatingTransportType = false;
  bool _isUpdatingPaymentType = false;

  @override
  void initState() {
    super.initState();
    // Fetch cart by ID when page initializes
    final cartIdInt = int.tryParse(widget.cartId);
    if (cartIdInt != null && cartIdInt > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(cartByIdControllerProvider(cartIdInt).notifier)
            .getCartById(cartId: cartIdInt);
      });
    }
  }

  /// Convert Cart to Address object
  Address _cartToAddress(Cart cart) {
    return Address(
      addressId: 0, // Cart snapshot doesn't have addressId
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
      label: null,
      note: cart.snapshotNote,
    );
  }

  /// Convert Address to CartUpdateRequest
  CartUpdateRequest _addressToCartUpdateRequest(Address address) {
    return CartUpdateRequest(
      contactName: address.contactName,
      contactPhoneNumber: address.contactPhoneNumber,
      addressName: address.addressName,
      addressLine1: address.addressLine1,
      addressLine2: address.addressLine2,
      subDistrict: address.subDistrict,
      district: address.district,
      province: address.province,
      zipCode: address.zipCode,
      latitude: address.latitude,
      longitude: address.longitude,
      note: address.note,
    );
  }

  /// Update cart with address information
  Future<bool> _updateCartWithAddress(int cartId, Address address) async {
    final request = _addressToCartUpdateRequest(address);
    return await ref
        .read(cartByIdControllerProvider(cartId).notifier)
        .updateCart(
          cartId: cartId,
          request: request,
          refreshAfterUpdate: false, // Don't refresh to avoid loading indicator
        );
  }

  /// Update cart with transport type
  Future<bool> _updateCartWithTransportType(
    int cartId,
    TransportType transportType,
  ) async {
    if (_isUpdatingTransportType)
      return false; // Prevent multiple simultaneous updates

    setState(() {
      _isUpdatingTransportType = true;
    });

    try {
      final request = CartUpdateRequest(orderType: transportType);
      final success = await ref
          .read(cartByIdControllerProvider(cartId).notifier)
          .updateCart(
            cartId: cartId,
            request: request,
            refreshAfterUpdate:
                false, // Don't refresh to avoid loading indicator
          );
      return success;
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingTransportType = false;
        });
      }
    }
  }

  /// Update cart with payment type
  Future<bool> _updateCartWithPaymentType(
    int cartId,
    PaymentType paymentType,
  ) async {
    if (_isUpdatingPaymentType)
      return false; // Prevent multiple simultaneous updates

    setState(() {
      _isUpdatingPaymentType = true;
    });

    try {
      final request = CartUpdateRequest(paymentType: paymentType);
      final success = await ref
          .read(cartByIdControllerProvider(cartId).notifier)
          .updateCart(
            cartId: cartId,
            request: request,
            refreshAfterUpdate:
                false, // Don't refresh to avoid loading indicator
          );
      return success;
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingPaymentType = false;
        });
      }
    }
  }

  Future<void> _handlePlaceOrder() async {
    final cartIdInt = int.tryParse(widget.cartId);
    if (cartIdInt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ไม่พบข้อมูลตะกร้าสินค้า'),
          backgroundColor: AppColors.error,
        ),
      );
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

    final cartState = ref.read(cartByIdControllerProvider(cartIdInt));
    final cart = cartState.value;
    if (cart == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ไม่พบข้อมูลตะกร้าสินค้า'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Show loading
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Call createOrder and wait for completion
      final orderNotifier = ref.read(orderControllerProvider.notifier);
      final orderDetail = await orderNotifier.createOrder(cartId: cartIdInt);

      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading dialog

      if (orderDetail == null) {
        // Check if there's an error in state
        final orderState = ref.read(orderControllerProvider);
        if (orderState.hasError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(orderState.error.toString()),
              backgroundColor: AppColors.error,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('ไม่สามารถสร้างออเดอร์ได้'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } else {
        // Clear cart after successful order
        try {
          final cartState = ref.read(cartByIdControllerProvider(cartIdInt));
          final cart = cartState.value;
          if (cart != null) {
            await ref
                .read(cartControllerProvider.notifier)
                .deleteCart(cartId: cart.cartId);
          }
        } catch (e) {
          // Ignore cart deletion errors
        }

        // Reset stack to /history first, then push tracking on the new stack.
        // Delay one microtask so push is attached to /history navigator, not checkout/cart stack.
        if (!mounted) return;
        final router = GoRouter.of(context);
        router.go('/history');
        Future<void>.microtask(() {
          router.push('/order/${orderDetail.orderId}/track');
        });
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('เกิดข้อผิดพลาด: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartIdInt = int.tryParse(widget.cartId);
    final cartState = cartIdInt != null && cartIdInt > 0
        ? ref.watch(cartByIdControllerProvider(cartIdInt))
        : const AsyncValue<Cart?>.data(null);

    // Listen to cart state changes and initialize payment/transport type from cart
    if (cartIdInt != null && cartIdInt > 0) {
      ref.listen<AsyncValue<Cart?>>(cartByIdControllerProvider(cartIdInt), (
        previous,
        next,
      ) {
        // Only initialize once when cart data is first loaded
        if (!_hasInitializedFromCart && next.hasValue && next.value != null) {
          final cart = next.value!;
          _hasInitializedFromCart = true;

          // Initialize payment type from cart
          if (cart.paymentType != null) {
            setState(() {
              _selectedPaymentType = cart.paymentType!;
            });
          }

          // Initialize transport type from cart
          setState(() {
            _selectedTransportType = cart.orderType;
          });
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: cartState.when(
          data: (cartResponse) => Text(
            cartResponse?.storeName ?? '',
            style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          loading: () => Text(
            '',
            style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          error: (_, __) => Text(
            'เตรียมสั่งซื้อ',
            style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        elevation: 0,
      ),
      body: cartState.when(
        data: (cart) {
          if (cart == null || cart.items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64.sp,
                    color: AppText.secondaryTextColor(context),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'ไม่มีรายการสินค้า',
                    style: AppText.bodyMedium(
                      context,
                    ).copyWith(color: AppText.secondaryTextColor(context)),
                  ),
                ],
              ),
            );
          }

          final cartItems = cart.items;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 16.h),
                      // Transport type toggle (if storeType is both)
                      if (cart.storeType == StoreType.both) ...[
                        CheckoutTransportTypeToggleWidget(
                          selectedTransportType: _selectedTransportType,
                          isDisabled: _isUpdatingTransportType,
                          onTransportTypeChanged: (type) async {
                            // Update cart with new transport type first
                            final cartIdInt = int.tryParse(widget.cartId);
                            if (cartIdInt != null) {
                              final success =
                                  await _updateCartWithTransportType(
                                    cartIdInt,
                                    type,
                                  );
                              // Only update UI state after successful update (response 200)
                              if (success && mounted) {
                                setState(() {
                                  _selectedTransportType = type;
                                });
                              } else if (!success && mounted) {
                                // Show error message if update failed
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'ไม่สามารถเปลี่ยนประเภทการจัดส่งได้',
                                    ),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                              }
                            }
                          },
                        ),
                        SizedBox(height: 24.h),
                      ],
                      // Address section (for delivery)
                      if (_selectedTransportType == TransportType.delivery) ...[
                        CheckoutAddressSectionWidget(
                          cart: cart,
                          onEditAddress: () async {
                            // Create Address from cart
                            final address = _cartToAddress(cart);
                            // Navigate to address form with current address
                            // Hide address name field when editing from checkout
                            final cartIdInt = int.tryParse(widget.cartId);
                            final updatedAddress = await context.push<Address>(
                              '/address/form',
                              extra: {
                                'address': address,
                                'hideAddressName': true,
                                if (cartIdInt != null) 'cartId': cartIdInt,
                              },
                            );
                            // Refresh cart state after returning from address form
                            // to show updated information immediately
                            if (updatedAddress != null && cartIdInt != null) {
                              // Address form already updates cart via API
                              // Refresh cart state to show updated data
                              await ref
                                  .read(
                                    cartByIdControllerProvider(
                                      cartIdInt,
                                    ).notifier,
                                  )
                                  .getCartById(cartId: cartIdInt);
                            }
                          },
                          onAddressTap: () async {
                            // Navigate to address list to select address
                            // Don't update current location when selecting from checkout
                            final selectedAddress = await context.push<Address>(
                              '/address',
                              extra: {'shouldUpdateCurrentLocation': false},
                            );
                            // Update cart if address was selected
                            if (selectedAddress != null && mounted) {
                              final cartIdInt = int.tryParse(widget.cartId);
                              if (cartIdInt != null) {
                                // If address is from map picker (addressId == 0),
                                // use contact info from cart snapshot instead of profile
                                final addressToUpdate =
                                    selectedAddress.addressId == 0
                                    ? selectedAddress.copyWith(
                                        contactName: cart.snapshotContactName,
                                        contactPhoneNumber:
                                            cart.snapshotContactPhoneNumber,
                                      )
                                    : selectedAddress;

                                final success = await _updateCartWithAddress(
                                  cartIdInt,
                                  addressToUpdate,
                                );
                                if (success) {
                                  // Refresh cart state to show updated data
                                  await ref
                                      .read(
                                        cartByIdControllerProvider(
                                          cartIdInt,
                                        ).notifier,
                                      )
                                      .getCartById(cartId: cartIdInt);
                                } else if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'ไม่สามารถอัปเดตที่อยู่ได้',
                                      ),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                }
                              }
                            }
                          },
                          onEditDeliveryNote: () async {
                            // Create minimal Address with only note from cart
                            final address = Address(
                              addressId: 0,
                              contactName: cart.snapshotContactName,
                              contactPhoneNumber:
                                  cart.snapshotContactPhoneNumber,
                              addressName: cart.snapshotAddressName,
                              addressLine1: cart.snapshotAddressLine1,
                              addressLine2: cart.snapshotAddressLine2,
                              subDistrict: cart.snapshotSubDistrict,
                              district: cart.snapshotDistrict,
                              province: cart.snapshotProvince,
                              zipCode: cart.snapshotZipCode,
                              latitude: cart.snapshotLatitude,
                              longitude: cart.snapshotLongitude,
                              label: null,
                              note: cart.snapshotNote,
                            );
                            // Navigate to address form in note-only mode
                            final cartIdInt = int.tryParse(widget.cartId);
                            final updatedAddress = await context.push<Address>(
                              '/address/form',
                              extra: {
                                'address': address,
                                'noteOnly': true,
                                if (cartIdInt != null) 'cartId': cartIdInt,
                              },
                            );
                            // Refresh cart state after returning from address form
                            // to show updated information immediately
                            if (updatedAddress != null && cartIdInt != null) {
                              // Address form already updates cart via API
                              // Refresh cart state to show updated data
                              await ref
                                  .read(
                                    cartByIdControllerProvider(
                                      cartIdInt,
                                    ).notifier,
                                  )
                                  .getCartById(cartId: cartIdInt);
                            }
                          },
                        ),
                        SizedBox(height: 24.h),
                        // Order items section (for delivery)
                        CheckoutOrderItemsHeaderWidget(
                          onAddMoreItems: () {
                            context.push(
                              storeMenuListLocation(
                                cart.storeId,
                                cart.orderType,
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 1.h),
                        ...cartItems.map(
                          (item) => CheckoutCartItemCardWidget(
                            item: item,
                            storeId: cart.storeId.toString(),
                            orderType: cart.orderType,
                            cartId: cart.cartId,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        // Total summary (for delivery)
                        CheckoutSummarySectionWidget(
                          cart: cart,
                          cartItems: cartItems,
                          transportType: TransportType.delivery,
                        ),
                        SizedBox(height: 24.h),
                      ],
                      // Pickup section (for pickup) - includes location, contact, items, and payment
                      if (_selectedTransportType == TransportType.pickup) ...[
                        CheckoutPickupSectionWidget(
                          cart: cart,
                          cartItems: cartItems,
                          selectedPaymentType: _selectedPaymentType,
                          onOpenDirections: () => _openGoogleMaps(
                            cart.storeLatitude,
                            cart.storeLongitude,
                          ),
                          onEditContact: () =>
                              _showContactEditBottomSheet(cart),
                          onNavigateToPaymentSelect: _navigateToPaymentSelect,
                        ),
                        SizedBox(height: 24.h),
                      ],
                      // Transport type section (only if storeType is not both)
                      CheckoutTransportTypeSelectionSectionWidget(
                        storeType: cart.storeType,
                        selectedTransportType: _selectedTransportType,
                        isUpdating: _isUpdatingTransportType,
                        onTransportTypeChanged: (type) async {
                          final cartIdInt = int.tryParse(widget.cartId);
                          if (cartIdInt != null) {
                            final success = await _updateCartWithTransportType(
                              cartIdInt,
                              type,
                            );
                            // Only update UI state after successful update (response 200)
                            if (success && mounted) {
                              setState(() {
                                _selectedTransportType = type;
                              });
                            } else if (!success && mounted) {
                              // Show error message if update failed
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'ไม่สามารถเปลี่ยนประเภทการจัดส่งได้',
                                  ),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                            }
                          }
                        },
                      ),
                      // Payment method section (only for delivery, pickup shows it in its section)
                      if (_selectedTransportType == TransportType.delivery) ...[
                        CheckoutPaymentMethodDisplayCardWidget(
                          selectedPaymentType: _selectedPaymentType,
                          onTap: _navigateToPaymentSelect,
                        ),
                        SizedBox(height: 24.h),
                      ],

                      // Summary section
                      SizedBox(height: 50.h), // Space for fixed button
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64.sp, color: AppColors.error),
              SizedBox(height: 16.h),
              Text(
                'เกิดข้อผิดพลาดในการโหลดข้อมูล',
                style: AppText.bodyMedium(
                  context,
                ).copyWith(color: AppColors.error),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CheckoutFixedOrderButtonWidget(
        cartId: widget.cartId,
        selectedTransportType: _selectedTransportType,
        onPressed: _handlePlaceOrder,
      ),
    );
  }

  Future<void> _navigateToPaymentSelect() async {
    final result = await context.push<PaymentType?>(
      '/order/payment-select/${widget.cartId}?selectedPaymentType=${_selectedPaymentType.value}',
    );
    if (result != null && mounted) {
      final cartIdInt = int.tryParse(widget.cartId);
      if (cartIdInt != null) {
        // Update cart with new payment type first
        final success = await _updateCartWithPaymentType(cartIdInt, result);
        // Only update UI state after successful update (response 200)
        if (success && mounted) {
          setState(() {
            _selectedPaymentType = result;
          });
        } else if (!success && mounted) {
          // Show error message if update failed
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('ไม่สามารถเปลี่ยนรูปแบบการชำระเงินได้'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _openGoogleMaps(double latitude, double longitude) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude',
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ไม่สามารถเปิด Google Maps ได้'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _showContactEditBottomSheet(Cart cart) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => CheckoutContactEditBottomSheetWidget(
        cart: cart,
        cartId: widget.cartId,
      ),
    );
  }
}
