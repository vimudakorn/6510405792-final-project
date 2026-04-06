import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/widget/form_icon_widget.dart';
import 'package:mobile_app/features/menu/presentation/pages/form_menu_page.dart';
import 'package:mobile_app/features/menu/presentation/widgets/form_menu/form_menu_attribute_value_item_widget.dart';
import 'package:mobile_app/features/menu/presentation/widgets/form_attribute/attribute_settings_dialog_widget.dart';

class FormMenuAttributeSectionWidget extends StatelessWidget {
  final AttributeFormData attribute;
  final int index;
  final void Function(int, AttributeFormData) onChanged;
  final VoidCallback onDelete;
  final void Function(int, int) onAddValueControl;
  final void Function(int, int) onRemoveValueControl;
  final void Function(int, String, String) onUpdateControlValue;

  const FormMenuAttributeSectionWidget({
    super.key,
    required this.attribute,
    required this.index,
    required this.onChanged,
    required this.onDelete,
    required this.onAddValueControl,
    required this.onRemoveValueControl,
    required this.onUpdateControlValue,
  });

  String _getTopicControlName() => 'attr_${index}_topic';
  String _getSelectedCountControlName() => 'attr_${index}_selectedCount';

  void _showAttributeSettingsDialog(BuildContext context) {
    AttributeSettingsDialogWidget.show(
      context,
      attribute,
      (updatedAttribute) {
        // Update selectedCount control value if needed
        if (updatedAttribute.isMultiple) {
          onUpdateControlValue(
            index,
            _getSelectedCountControlName(),
            updatedAttribute.selectedCount.toString(),
          );
        }
        onChanged(index, updatedAttribute);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Topic field with settings icon
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FormIconWidget(
                  formControlName: _getTopicControlName(),
                  label: 'ชื่อตัวเลือก',
                  showLabelAbove: true,
                  labelAbove: 'ชื่อตัวเลือก',
                  isRequired: true,
                  hintText: 'เช่น ขนาด, ระดับความเผ็ด',
                  onChanged: (control) {
                    final text = control.value as String? ?? '';
                    onChanged(
                      index,
                      AttributeFormData(
                        attributeId: attribute.attributeId,
                        topic: text,
                        isRequired: attribute.isRequired,
                        isMultiple: attribute.isMultiple,
                        selectedCount: attribute.selectedCount,
                        attributeValues: attribute.attributeValues,
                      ),
                    );
                  },
                ),
              ),
              SizedBox(width: 8.w),
              Padding(
                padding: EdgeInsets.only(top: 32.h),
                child: IconButton(
                  icon: const Icon(Iconsax.trash_copy),
                  onPressed: onDelete,
                  tooltip: 'ลบตัวเลือก',
                  color: Colors.red,
                ),
              ),
            ],
          ),

          // Status display below topic with settings icon
          Padding(
            padding: EdgeInsets.only(left: 4.w, top: 4.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'บังคับเลือก: ${attribute.isRequired ? 'บังคับ' : 'ไม่บังคับ'}',
                        style: AppText.bodySmall(context).copyWith(
                          color: attribute.isRequired
                              ? AppColors.success
                              : AppColors.secondaryTextLight,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'เลือกได้หลายค่า: ${attribute.isMultiple ? 'เลือกได้หลายค่า' : 'เลือกได้ค่าเดียว'}',
                        style: AppText.bodySmall(context).copyWith(
                          color: attribute.isMultiple
                              ? AppColors.success
                              : AppColors.secondaryTextLight,
                        ),
                      ),
                      if (attribute.isMultiple) ...[
                        SizedBox(height: 2.h),
                        Text(
                          attribute.selectedCount > 0
                              ? 'จำนวนสูงสุดที่เลือกได้: ${attribute.selectedCount}'
                              : 'จำนวนสูงสุดที่เลือกได้: ไม่จำกัด',
                          style: AppText.bodySmall(
                            context,
                          ).copyWith(color: AppColors.secondaryTextLight),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.settings),
                  onPressed: () => _showAttributeSettingsDialog(context),
                  tooltip: 'ตั้งค่าตัวเลือก',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),

          SizedBox(height: 24.h),

          // Divider before attribute values
          Divider(height: 1, thickness: 1, color: Colors.grey[300]),

          SizedBox(height: 20.h),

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
            return FormMenuAttributeValueItemWidget(
              value: value,
              attributeIndex: index,
              valueIndex: valueIndex,
              onChanged: (updatedValue) {
                final updatedValues = [...attribute.attributeValues];
                updatedValues[valueIndex] = updatedValue;
                onChanged(
                  index,
                  AttributeFormData(
                    attributeId: attribute.attributeId,
                    topic: attribute.topic,
                    isRequired: attribute.isRequired,
                    isMultiple: attribute.isMultiple,
                    selectedCount: attribute.selectedCount,
                    attributeValues: updatedValues,
                  ),
                );
              },
              onDelete: () {
                final updatedValues = [...attribute.attributeValues];
                updatedValues.removeAt(valueIndex);
                final newTotalCount = updatedValues.length;
                final updatedAttribute = AttributeFormData(
                  attributeId: attribute.attributeId,
                  topic: attribute.topic,
                  isRequired: attribute.isRequired,
                  isMultiple: attribute.isMultiple,
                  selectedCount: attribute.isMultiple
                      ? attribute.selectedCount.clamp(1, newTotalCount)
                      : 1,
                  attributeValues: updatedValues,
                );
                // Update attribute first, then rebuild form
                onChanged(index, updatedAttribute);
              },
            );
          }),

          // Add value button
          SizedBox(height: 8.h),
          TextButton.icon(
            onPressed: () {
              final updatedAttribute = AttributeFormData(
                attributeId: attribute.attributeId,
                topic: attribute.topic,
                isRequired: attribute.isRequired,
                isMultiple: attribute.isMultiple,
                selectedCount: attribute.selectedCount,
                attributeValues: [
                  ...attribute.attributeValues,
                  AttributeValueFormData(topic: '', price: 0.0),
                ],
              );
              // Update attribute first, then rebuild form
              onChanged(index, updatedAttribute);
            },
            icon: const Icon(Icons.add),
            label: const Text('เพิ่มตัวเลือกย่อย'),
          ),
        ],
      ),
    );
  }
}

