import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/menu/presentation/pages/form_menu_page.dart';
import 'package:mobile_app/features/menu/presentation/widgets/form_menu/attribute_card_widget.dart';

class MenuAttributesSectionWidget extends StatelessWidget {
  final String? menuId;
  final List<AttributeFormData> attributes;
  final Function(AttributeFormData) onAttributeAdded;
  final Function(int, AttributeFormData) onAttributeUpdated;
  final Function(int) onAttributeDeleted;

  const MenuAttributesSectionWidget({
    super.key,
    required this.menuId,
    required this.attributes,
    required this.onAttributeAdded,
    required this.onAttributeUpdated,
    required this.onAttributeDeleted,
  });

  Future<void> _handleAddAttribute(BuildContext context) async {
    final result = await context.push<dynamic>(
      '/menu/${menuId ?? 'create'}/attribute',
    );
    if (result != null) {
      // Check result type using runtimeType
      final resultType = result.runtimeType.toString();
      if (resultType == 'AttributeFormResult') {
        // Use dynamic access to check properties
        try {
          final isDeleted =
              (result as dynamic).isDeleted as bool? ?? false;
          if (!isDeleted) {
            // Add new attribute
            final newAttribute =
                (result as dynamic).attribute as AttributeFormData?;
            if (newAttribute != null) {
              onAttributeAdded(newAttribute);
            }
          }
        } catch (e) {
          debugPrint('Error handling AttributeFormResult: $e');
        }
      } else if (result is AttributeFormData) {
        // Fallback for direct AttributeFormData (backward compatibility)
        onAttributeAdded(result);
      }
    }
  }

  Future<void> _handleEditAttribute(
    BuildContext context,
    int index,
    AttributeFormData attribute,
  ) async {
    final result = await context.push<dynamic>(
      '/menu/${menuId ?? 'create'}/attribute/$index',
      extra: attribute,
    );
    if (result != null) {
      // Check result type using runtimeType
      final resultType = result.runtimeType.toString();
      if (resultType == 'AttributeFormResult') {
        // Use dynamic access to check properties
        try {
          final isDeleted =
              (result as dynamic).isDeleted as bool? ?? false;
          if (isDeleted) {
            // Delete attribute
            onAttributeDeleted(index);
          } else {
            // Update attribute
            final updatedAttribute =
                (result as dynamic).attribute as AttributeFormData?;
            if (updatedAttribute != null) {
              onAttributeUpdated(index, updatedAttribute);
            }
          }
        } catch (e) {
          debugPrint('Error handling AttributeFormResult: $e');
        }
      } else if (result is AttributeFormData) {
        // Fallback for direct AttributeFormData (backward compatibility)
        onAttributeUpdated(index, result);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Attributes Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ตัวเลือก',
              style: AppText.h5(
                context,
              ).copyWith(fontWeight: FontWeight.w900),
            ),
            TextButton.icon(
              onPressed: () => _handleAddAttribute(context),
              icon: const Icon(Icons.add),
              label: const Text('เพิ่มตัวเลือก'),
            ),
          ],
        ),
        SizedBox(height: 24.h),

        // List of attributes
        if (attributes.isEmpty)
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'ยังไม่มีตัวเลือก\nกดปุ่ม "เพิ่มตัวเลือก" เพื่อเพิ่ม',
                textAlign: TextAlign.center,
                style: AppText.bodySmall(
                  context,
                ).copyWith(color: Colors.grey[600]),
              ),
            ),
          )
        else
          ...attributes.asMap().entries.map((entry) {
            final index = entry.key;
            final attribute = entry.value;
            return AttributeCardWidget(
              attribute: attribute,
              onTap: () => _handleEditAttribute(context, index, attribute),
            );
          }),
      ],
    );
  }
}

