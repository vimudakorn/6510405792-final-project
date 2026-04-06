import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/routes/store_navigation_utils.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/features/cart/domain/entities/cart_item.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/types/payment_type.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_pickup_location_card_widget.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_contact_info_card_widget.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_order_items_header_widget.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_cart_item_card_widget.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_summary_section_widget.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_payment_method_display_card_widget.dart';

class CheckoutPickupSectionWidget extends StatelessWidget {
  final Cart cart;
  final List<CartItem> cartItems;
  final PaymentType selectedPaymentType;
  final VoidCallback onOpenDirections;
  final VoidCallback onEditContact;
  final VoidCallback onNavigateToPaymentSelect;

  const CheckoutPickupSectionWidget({
    super.key,
    required this.cart,
    required this.cartItems,
    required this.selectedPaymentType,
    required this.onOpenDirections,
    required this.onEditContact,
    required this.onNavigateToPaymentSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Pickup location + StoreName + StoreAddress + Directions button
        CheckoutPickupLocationCardWidget(
          cart: cart,
          onOpenDirections: onOpenDirections,
        ),
        SizedBox(height: 16.h),
        // Contact information
        CheckoutContactInfoCardWidget(cart: cart, onTap: onEditContact),
        SizedBox(height: 24.h),
        // Order items
        CheckoutOrderItemsHeaderWidget(
          onAddMoreItems: () {
            context.push(
              storeMenuListLocation(cart.storeId, cart.orderType),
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
        // Total summary (for pickup)
        CheckoutSummarySectionWidget(
          cart: cart,
          cartItems: cartItems,
          transportType: TransportType.pickup,
        ),
        SizedBox(height: 24.h),
        // Payment method
        CheckoutPaymentMethodDisplayCardWidget(
          selectedPaymentType: selectedPaymentType,
          onTap: onNavigateToPaymentSelect,
        ),
      ],
    );
  }
}
