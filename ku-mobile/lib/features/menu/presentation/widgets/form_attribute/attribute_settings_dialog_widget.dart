import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/widget/form_icon_widget.dart';
import 'package:mobile_app/core/widget/form_switch_widget.dart';
import 'package:mobile_app/features/menu/presentation/pages/form_menu_page.dart';

class AttributeSettingsDialogWidget {
  static Future<void> show(
    BuildContext context,
    AttributeFormData attribute,
    Function(AttributeFormData) onSave,
  ) {
    bool tempIsRequired = attribute.isRequired;
    bool tempIsMultiple = attribute.isMultiple;
    int tempSelectedCount = attribute.selectedCount;
    final totalCount = attribute.attributeValues.length;
    // selectedCount = 0 means unlimited
    bool tempIsLimited = tempSelectedCount > 0;
    final initialSelectedCount = tempSelectedCount > 0 ? tempSelectedCount : 0;
    final dialogForm = FormGroup({
      'tempSelectedCount': FormControl<String>(
        value: initialSelectedCount.toString(),
      ),
    });

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (bottomSheetContext) => PopScope(
        onPopInvoked: (didPop) {
          if (didPop) {
            Future.microtask(() {
              try {
                dialogForm.dispose();
              } catch (e) {
                debugPrint('Error disposing dialog form: $e');
              }
            });
          }
        },
        child: StatefulBuilder(
          builder: (context, setDialogState) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
              ),
              child: ReactiveForm(
                formGroup: dialogForm,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 40.w,
                        height: 4.h,
                        margin: EdgeInsets.only(bottom: 20.h),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    // Title
                    Text(
                      'ตั้งค่าตัวเลือก',
                      style: AppText.h5(
                        context,
                      ).copyWith(fontWeight: FontWeight.w900),
                    ),
                    SizedBox(height: 24.h),
                    // Settings
                    FormSwitchWidget(
                      label: 'บังคับเลือก',
                      value: tempIsRequired,
                      onChanged: (value) {
                        setDialogState(() {
                          tempIsRequired = value;
                        });
                      },
                      activeLabel: 'บังคับ',
                      inactiveLabel: 'ไม่บังคับ',
                    ),
                    SizedBox(height: 16.h),
                    FormSwitchWidget(
                      label: 'เลือกได้หลายค่า',
                      value: tempIsMultiple,
                      onChanged: (value) {
                        setDialogState(() {
                          try {
                            tempIsMultiple = value;
                            if (!value) {
                              tempSelectedCount = 1;
                              tempIsLimited = false;
                              dialogForm.control('tempSelectedCount').value =
                                  '1';
                              FocusScope.of(context).unfocus();
                            } else {
                              if (!tempIsLimited) {
                                tempSelectedCount = 0; // 0 means unlimited
                                dialogForm.control('tempSelectedCount').value =
                                    '0';
                              } else {
                                tempSelectedCount = tempSelectedCount.clamp(
                                  1,
                                  totalCount,
                                );
                                dialogForm.control('tempSelectedCount').value =
                                    tempSelectedCount.toString();
                              }
                            }
                          } catch (e) {
                            debugPrint('Error updating form control: $e');
                          }
                        });
                      },
                      activeLabel: 'เลือกได้หลายค่า',
                      inactiveLabel: 'เลือกได้ค่าเดียว',
                    ),
                    SizedBox(height: 16.h),
                    Opacity(
                      opacity: tempIsMultiple ? 1.0 : 0.5,
                      child: Row(
                        children: [
                          Checkbox(
                            value: tempIsLimited,
                            onChanged: tempIsMultiple
                                ? (value) {
                                    setDialogState(() {
                                      try {
                                        tempIsLimited = value ?? false;
                                        if (!tempIsLimited) {
                                          tempSelectedCount =
                                              0; // 0 means unlimited
                                          dialogForm
                                                  .control('tempSelectedCount')
                                                  .value =
                                              '0';
                                          FocusScope.of(context).unfocus();
                                        } else {
                                          tempSelectedCount = tempSelectedCount
                                              .clamp(1, totalCount);
                                          dialogForm
                                              .control('tempSelectedCount')
                                              .value = tempSelectedCount
                                              .toString();
                                        }
                                      } catch (e) {
                                        debugPrint(
                                          'Error updating checkbox: $e',
                                        );
                                      }
                                    });
                                  }
                                : null,
                          ),
                          Expanded(
                            child: Text(
                              'จำกัดจำนวนสูงสุด',
                              style: AppText.bodyMedium(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Opacity(
                      opacity: (tempIsMultiple && tempIsLimited) ? 1.0 : 0.5,
                      child: IgnorePointer(
                        ignoring: !(tempIsMultiple && tempIsLimited),
                        child: FormIconWidget(
                          formControlName: 'tempSelectedCount',
                          label: 'จำนวนสูงสุดที่เลือกได้',
                          showLabelAbove: true,
                          labelAbove: 'จำนวนสูงสุดที่เลือกได้',
                          isRequired: false,
                          keyboardType: TextInputType.number,
                          hintText: 'เช่น 2, 3',
                          onChanged: (control) {
                            try {
                              final text = control.value as String? ?? '';
                              final count = int.tryParse(text) ?? 1;
                              setDialogState(() {
                                tempSelectedCount = count.clamp(1, totalCount);
                              });
                            } catch (e) {
                              debugPrint('Error updating selected count: $e');
                            }
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 32.h),
                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              FocusScope.of(context).unfocus();
                              if (Navigator.canPop(bottomSheetContext)) {
                                Navigator.pop(bottomSheetContext);
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: const Text('ยกเลิก'),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              final finalSelectedCount = tempIsMultiple
                                  ? (tempIsLimited
                                        ? tempSelectedCount.clamp(1, totalCount)
                                        : 0) // 0 means unlimited
                                  : 1;
                              final updatedAttribute = AttributeFormData(
                                attributeId: attribute.attributeId,
                                topic: attribute.topic,
                                isRequired: tempIsRequired,
                                isMultiple: tempIsMultiple,
                                selectedCount: finalSelectedCount,
                                attributeValues: attribute.attributeValues,
                              );
                              onSave(updatedAttribute);
                              FocusScope.of(context).unfocus();
                              if (Navigator.canPop(bottomSheetContext)) {
                                Navigator.pop(bottomSheetContext);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              elevation: 0,
                            ),
                            child: const Text('บันทึก'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
