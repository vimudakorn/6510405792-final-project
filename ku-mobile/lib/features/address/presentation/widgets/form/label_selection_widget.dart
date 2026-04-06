import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/address/domain/types/address_label_type.dart';

class LabelSelectionWidget extends StatelessWidget {
  final AddressLabelType? selectedLabel;
  final ValueChanged<AddressLabelType?> onLabelChanged;

  const LabelSelectionWidget({
    super.key,
    required this.selectedLabel,
    required this.onLabelChanged,
  });

  IconData _getLabelIcon(AddressLabelType labelType) {
    switch (labelType) {
      case AddressLabelType.home:
        return Iconsax.home_2_copy;
      case AddressLabelType.work:
        return Iconsax.briefcase_copy;
      case AddressLabelType.other:
        return Iconsax.location_copy;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ประเภทที่อยู่',
          style: AppText.h6(context).copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AddressLabelType.all.map((labelType) {
            final isSelected = selectedLabel == labelType;
            return InkWell(
              onTap: () {
                // Toggle: if already selected, deselect it
                onLabelChanged(isSelected ? null : labelType);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withOpacity(0.15)
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.borderLight,
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getLabelIcon(labelType),
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.secondaryTextLight,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      labelType.displayName,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.secondaryTextLight,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

