import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/menu/presentation/pages/form_menu_page.dart';
import 'package:mobile_app/features/menu/presentation/widgets/form_attribute/attribute_value_item_widget.dart'
    as form_attribute_widgets;

class AttributeValueListWidget extends StatelessWidget {
  final AttributeFormData attribute;
  final Function(int, String) onValueTopicChanged;
  final Function(int, double) onValuePriceChanged;
  final Function(int) onValueDeleted;
  final VoidCallback onAddValue;

  const AttributeValueListWidget({
    super.key,
    required this.attribute,
    required this.onValueTopicChanged,
    required this.onValuePriceChanged,
    required this.onValueDeleted,
    required this.onAddValue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Attribute Values section
        Text(
          'หัวข้อย่อย',
          style: AppText.bodyMedium(
            context,
          ).copyWith(fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 12.h),

        // List of attribute values
        ...attribute.attributeValues.asMap().entries.map((entry) {
          final valueIndex = entry.key;
          final value = entry.value;
          return form_attribute_widgets.FormAttributeValueItemWidget(
            valueIndex: valueIndex,
            value: value,
            canDelete: attribute.attributeValues.length > 1,
            onTopicChanged: (text) => onValueTopicChanged(valueIndex, text),
            onPriceChanged: (price) => onValuePriceChanged(valueIndex, price),
            onDelete: () => onValueDeleted(valueIndex),
          );
        }),

        // Add value button
        SizedBox(height: 8.h),
        TextButton.icon(
          onPressed: onAddValue,
          icon: const Icon(Icons.add),
          label: const Text('เพิ่มตัวเลือกย่อย'),
        ),
      ],
    );
  }
}

