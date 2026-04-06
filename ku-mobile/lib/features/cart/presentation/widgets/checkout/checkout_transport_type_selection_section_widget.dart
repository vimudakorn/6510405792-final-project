import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/features/cart/presentation/widgets/checkout/checkout_transport_type_card_widget.dart';

class CheckoutTransportTypeSelectionSectionWidget extends StatelessWidget {
  final StoreType storeType;
  final TransportType selectedTransportType;
  final bool isUpdating;
  final ValueChanged<TransportType> onTransportTypeChanged;

  const CheckoutTransportTypeSelectionSectionWidget({
    super.key,
    required this.storeType,
    required this.selectedTransportType,
    required this.isUpdating,
    required this.onTransportTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (storeType == StoreType.both) {
      // Toggle widget is used instead
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'รูปแบบการรับสินค้า',
          style: AppText.h6(context).copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12.h),
        if (storeType == StoreType.deliveryOnly || storeType == StoreType.both)
          CheckoutTransportTypeCardWidget(
            transportType: TransportType.delivery,
            label: 'จัดส่ง',
            icon: Icons.motorcycle,
            isSelected: selectedTransportType == TransportType.delivery,
            onTap: isUpdating
                ? null
                : () => onTransportTypeChanged(TransportType.delivery),
          ),
        if (storeType == StoreType.deliveryOnly || storeType == StoreType.both)
          SizedBox(height: 8.h),
        if (storeType == StoreType.pickupOnly || storeType == StoreType.both)
          CheckoutTransportTypeCardWidget(
            transportType: TransportType.pickup,
            label: 'รับที่ร้าน',
            icon: Icons.store,
            isSelected: selectedTransportType == TransportType.pickup,
            onTap: isUpdating
                ? null
                : () => onTransportTypeChanged(TransportType.pickup),
          ),
        SizedBox(height: 24.h),
      ],
    );
  }
}
