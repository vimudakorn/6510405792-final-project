import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/utils/validation_messages.dart';
import 'package:mobile_app/core/widget/form_icon_widget.dart';

class StoreBasicInfoWidget extends StatelessWidget {
  final VoidCallback onPickLocation;
  final bool isGeocoding;

  const StoreBasicInfoWidget({
    super.key,
    required this.onPickLocation,
    this.isGeocoding = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Store name field
        FormIconWidget(
          formControlName: 'name',
          label: 'ชื่อร้าน',
          prefixIcon: const Icon(Iconsax.shop, color: Colors.grey),
          validationMessages: ValidationMessages.required(
            fieldLabel: 'ชื่อร้าน',
          ),
          showFloatingLabel: false,
        ),
        SizedBox(height: 20.h),

        // Phone number field
        FormIconWidget(
          formControlName: 'phoneNumber',
          label: 'เบอร์โทรศัพท์',
          prefixIcon: const Icon(Iconsax.call, color: Colors.grey),
          validationMessages: ValidationMessages.phone(
            fieldLabel: 'เบอร์โทรศัพท์',
          ),
          showFloatingLabel: false,
        ),
        SizedBox(height: 20.h),

        // Address field
        FormIconWidget(
          formControlName: 'address',
          label: 'ที่อยู่ร้าน',
          prefixIcon: const Icon(Iconsax.location, color: Colors.grey),
          validationMessages: ValidationMessages.required(
            fieldLabel: 'ที่อยู่ร้าน',
          ),
          showFloatingLabel: false,
        ),
        SizedBox(height: 20.h),

        // Pick location from map
        InkWell(
          onTap: isGeocoding ? null : onPickLocation,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Iconsax.location_copy,
                  color: Theme.of(context).primaryColor,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    isGeocoding ? 'กำลังดึงรายละเอียดที่อยู่...' : 'เลือกตำแหน่งจากแผนที่',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (!isGeocoding)
                  Icon(
                    Icons.chevron_right,
                    color: Theme.of(context).primaryColor,
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: 20.h),

        if (isGeocoding) ...[
          SizedBox(height: 10.h),
          const Center(child: CircularProgressIndicator()),
        ],
      ],
    );
  }
}
