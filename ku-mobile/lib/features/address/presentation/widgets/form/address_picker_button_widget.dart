import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';

class AddressPickerButtonWidget extends StatelessWidget {
  final VoidCallback? onTap;
  final bool isGeocoding;
  final String? addressSummary;
  final bool hasAddressData;

  const AddressPickerButtonWidget({
    super.key,
    required this.onTap,
    required this.isGeocoding,
    this.addressSummary,
    required this.hasAddressData,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'ที่อยู่ ',
                style: AppText.h6(context).copyWith(fontWeight: FontWeight.bold),
              ),
              TextSpan(
                text: '*',
                style: AppText.h6(context).copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: isGeocoding ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Iconsax.location_copy,
                  color: AppColors.primaryTextLight,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: hasAddressData && addressSummary != null
                      ? Text(
                          addressSummary!,
                          style: TextStyle(
                            color: AppColors.primaryTextLight,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : Text(
                          'เลือกจากแผนที่',
                          style: TextStyle(
                            color: AppColors.primaryTextLight,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: AppColors.primaryTextLight,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
        if (isGeocoding)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}

