import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/features/menu/domain/entities/attribute.dart';
import 'package:mobile_app/features/menu/presentation/controllers/attribute_selection_controller.dart';
import 'package:mobile_app/features/menu/presentation/state/attribute_selection_state.dart';

class AttributeSection extends ConsumerWidget {
  final Attribute attribute;

  const AttributeSection({super.key, required this.attribute});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final controller = ref.read(attributeSelectionControllerProvider.notifier);
    final state = ref.watch(attributeSelectionControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Header
        Row(
          children: [
            Text(attribute.topic, style: theme.textTheme.titleMedium),
            if (attribute.isRequired)
              const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Text('*', style: TextStyle(color: Colors.red)),
              ),
            const Spacer(),
            Text(
              attribute.isMultiple
                  ? 'เลือกได้ ${attribute.totalCount}'
                  : 'เลือกได้ 1',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),

        const SizedBox(height: 8),

        ...attribute.attributeValues.map((value) {
          final isSelected = state.isSelected(
            attribute.attributeId,
            value.attributeValueId,
          );

          final selectedCount = state.selectedCount(attribute.attributeId);

          final disabled =
              attribute.isMultiple &&
              !isSelected &&
              selectedCount >= attribute.totalCount;

          return InkWell(
            onTap: disabled
                ? null
                : () {
                    controller.toggle(
                      attributeId: attribute.attributeId,
                      valueId: value.attributeValueId,
                      isMultiple: attribute.isMultiple,
                      totalCount: attribute.totalCount,
                    );
                  },
            child: Row(
              children: [
                attribute.isMultiple
                    ? Checkbox(
                        value: isSelected,
                        onChanged: disabled ? null : (_) {},
                      )
                    : Radio<bool>(
                        value: true,
                        groupValue: isSelected,
                        onChanged: (_) {},
                      ),
                Expanded(child: Text(value.topic)),
                if (value.price > 0)
                  Text('+${value.price.toStringAsFixed(0)} ฿'),
              ],
            ),
          );
        }),

        SizedBox(height: 16.h),
      ],
    );
  }
}