import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../core/widget/form_icon_widget.dart';
import '../../../../core/widget/top_snackbar.dart';
import 'form_menu_page.dart'; // Import to use AttributeFormData and AttributeValueFormData
import '../widgets/form_attribute/attribute_form_save_button_widget.dart';
import '../widgets/form_attribute/attribute_settings_dialog_widget.dart';
import '../widgets/form_attribute/attribute_status_display_widget.dart';
import '../widgets/form_attribute/attribute_value_list_widget.dart';

/// Result class for attribute form page
class AttributeFormResult {
  final AttributeFormData? attribute;
  final bool isDeleted;

  const AttributeFormResult({this.attribute, this.isDeleted = false});

  factory AttributeFormResult.updated(AttributeFormData attribute) {
    return AttributeFormResult(attribute: attribute, isDeleted: false);
  }

  factory AttributeFormResult.deleted() {
    return const AttributeFormResult(isDeleted: true);
  }
}

class FormAttributePage extends ConsumerStatefulWidget {
  final String? menuId;
  final int? attributeIndex;
  final AttributeFormData? initialAttribute;

  const FormAttributePage({
    super.key,
    this.menuId,
    this.attributeIndex,
    this.initialAttribute,
  });

  @override
  ConsumerState<FormAttributePage> createState() => _FormAttributePageState();
}

class _FormAttributePageState extends ConsumerState<FormAttributePage> {
  late FormGroup _form;
  late AttributeFormData _attribute;
  int _formVersion = 0; // Version counter to force rebuild

  @override
  void initState() {
    super.initState();
    _attribute =
        widget.initialAttribute ??
        AttributeFormData(
          topic: '',
          isRequired: false,
          isMultiple: false,
          selectedCount: 1,
          attributeValues: [AttributeValueFormData(topic: '', price: 0.0)],
        );

    _form = FormGroup({
      'topic': FormControl<String>(
        value: _attribute.topic,
        validators: [Validators.required],
      ),
    });

    // Add controls for attribute values
    _rebuildFormWithAttributeValues();
  }

  void _rebuildFormWithAttributeValues() {
    if (!mounted) return;

    // Use addPostFrameCallback to ensure dispose happens after current frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final currentValues = <String, Object?>{};
      try {
        for (final entry in _form.controls.entries) {
          if (entry.key != 'topic') {
            currentValues[entry.key] = entry.value.value;
          }
        }
      } catch (e) {
        // Form might be disposed, ignore
        debugPrint('Error reading form values: $e');
      }

      final newControls = <String, AbstractControl<dynamic>>{
        'topic': FormControl<String>(
          value: _attribute.topic,
          validators: [Validators.required],
        ),
      };

      // Add attribute value controls
      for (int i = 0; i < _attribute.attributeValues.length; i++) {
        final value = _attribute.attributeValues[i];
        newControls['value_${i}_topic'] = FormControl<String>(
          value: value.topic,
        );
        newControls['value_${i}_price'] = FormControl<String>(
          value: value.price.toString(),
        );
      }

      // Dispose old form and create new one
      FormGroup? oldForm;
      try {
        if (mounted) {
          oldForm = _form;
          // Unfocus all fields before disposing
          FocusScope.of(context).unfocus();
        }
      } catch (e) {
        debugPrint('Error preparing form dispose: $e');
      }

      // Create new form first
      final newForm = FormGroup(newControls);

      if (mounted) {
        setState(() {
          _form = newForm;
          _formVersion++; // Increment version to force rebuild
        });
      }

      // Dispose old form after a delay to ensure new form is set up
      Future.delayed(const Duration(milliseconds: 100), () {
        try {
          oldForm?.dispose();
        } catch (e) {
          debugPrint('Error disposing form (might already be disposed): $e');
        }
      });
    });
  }

  void _showAttributeSettingsDialog(BuildContext context) {
    AttributeSettingsDialogWidget.show(context, _attribute, (updatedAttribute) {
      setState(() {
        _attribute = updatedAttribute;
      });
    });
  }

  void _saveAttribute() {
    if (!_form.valid) {
      _form.markAllAsTouched();
      return;
    }

    try {
      final topic = _form.control('topic').value as String;
      if (topic.trim().isEmpty) {
        if (mounted) {
          TopSnackBar.showError(context, 'กรุณากรอกชื่อตัวเลือก');
        }
        return;
      }

      if (_attribute.attributeValues.isEmpty) {
        if (mounted) {
          TopSnackBar.showError(
            context,
            'ตัวเลือกต้องมีตัวเลือกย่อยอย่างน้อย 1 รายการ',
          );
        }
        return;
      }

      // Validate attribute values
      for (int i = 0; i < _attribute.attributeValues.length; i++) {
        final value = _attribute.attributeValues[i];
        if (value.topic.trim().isEmpty) {
          if (mounted) {
            TopSnackBar.showError(
              context,
              'กรุณากรอกชื่อตัวเลือกย่อยที่ ${i + 1}',
            );
          }
          return;
        }
        if (value.price < 0) {
          if (mounted) {
            TopSnackBar.showError(
              context,
              'ราคาของตัวเลือกย่อย "${value.topic}" ต้องมากกว่าหรือเท่ากับ 0',
            );
          }
          return;
        }
      }

      if (_attribute.isMultiple &&
          _attribute.selectedCount > 0 &&
          _attribute.selectedCount > _attribute.totalCount) {
        if (mounted) {
          TopSnackBar.showError(
            context,
            'จำนวนสูงสุดที่เลือกได้ต้องไม่เกินจำนวนตัวเลือกย่อย (${_attribute.totalCount})',
          );
        }
        return;
      }

      // Update topic from form
      final updatedAttribute = AttributeFormData(
        attributeId: _attribute.attributeId,
        topic: topic,
        isRequired: _attribute.isRequired,
        isMultiple: _attribute.isMultiple,
        selectedCount: _attribute.selectedCount,
        attributeValues: _attribute.attributeValues,
      );

      // Return result
      if (mounted) {
        context.pop(AttributeFormResult.updated(updatedAttribute));
      }
    } catch (e) {
      debugPrint('Save attribute error: $e');
      if (mounted) {
        TopSnackBar.showError(context, 'เกิดข้อผิดพลาด: ${e.toString()}');
      }
    }
  }

  @override
  void dispose() {
    try {
      _form.dispose();
    } catch (e) {
      debugPrint('Error disposing form in dispose: $e');
    }
    super.dispose();
  }

  void _deleteAttribute() {
    // Show confirmation dialog (Cupertino style for iOS look)
    showCupertinoDialog(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('ยืนยันการลบ'),
        content: const Text('คุณต้องการลบตัวเลือกนี้หรือไม่?'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('ยกเลิก'),
          ),
          CupertinoDialogAction(
            onPressed: () {
              Navigator.pop(dialogContext);
              if (mounted) {
                context.pop(AttributeFormResult.deleted());
              }
            },
            isDestructiveAction: true,
            child: const Text('ลบ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.attributeIndex != null ? 'แก้ไขตัวเลือก' : 'เพิ่มตัวเลือก',
          style: AppText.h6(context).copyWith(fontWeight: FontWeight.w900),
        ),
        actions: [
          if (widget.attributeIndex != null)
            TextButton(
              onPressed: _deleteAttribute,
              child: Text(
                'ลบตัวเลือก',
                style: AppText.bodyMedium(
                  context,
                ).copyWith(color: Colors.red, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: 24.w,
                  right: 24.w,
                  top: 20.h,
                  bottom: 100.h, // Add bottom padding for button
                ),
                child: ReactiveForm(
                  key: ValueKey('form_$_formVersion'),
                  formGroup: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Topic field
                      FormIconWidget(
                        formControlName: 'topic',
                        label: 'ชื่อตัวเลือก',
                        showLabelAbove: true,
                        labelAbove: 'ชื่อตัวเลือก',
                        isRequired: true,
                        hintText: 'เช่น ขนาด, ระดับความเผ็ด',
                        validationMessages: {
                          'required': (error) => 'กรุณากรอกชื่อตัวเลือก',
                        },
                        onChanged: (control) {
                          try {
                            final text = control.value as String? ?? '';
                            if (mounted) {
                              setState(() {
                                _attribute = AttributeFormData(
                                  attributeId: _attribute.attributeId,
                                  topic: text,
                                  isRequired: _attribute.isRequired,
                                  isMultiple: _attribute.isMultiple,
                                  selectedCount: _attribute.selectedCount,
                                  attributeValues: _attribute.attributeValues,
                                );
                              });
                            }
                          } catch (e) {
                            debugPrint('Error updating topic: $e');
                          }
                        },
                      ),

                      // Status display with settings icon
                      AttributeStatusDisplayWidget(
                        attribute: _attribute,
                        onSettingsPressed: () =>
                            _showAttributeSettingsDialog(context),
                      ),

                      SizedBox(height: 24.h),

                      // Divider before attribute values
                      Divider(height: 1, thickness: 1, color: Colors.grey[300]),

                      SizedBox(height: 20.h),

                      // Attribute Values section
                      AttributeValueListWidget(
                        attribute: _attribute,
                        onValueTopicChanged: (index, text) {
                          final updatedValues = [..._attribute.attributeValues];
                          updatedValues[index] = AttributeValueFormData(
                            attributeValueId: _attribute
                                .attributeValues[index]
                                .attributeValueId,
                            topic: text,
                            price: _attribute.attributeValues[index].price,
                          );
                          setState(() {
                            _attribute = AttributeFormData(
                              attributeId: _attribute.attributeId,
                              topic: _attribute.topic,
                              isRequired: _attribute.isRequired,
                              isMultiple: _attribute.isMultiple,
                              selectedCount: _attribute.isMultiple
                                  ? _attribute.selectedCount.clamp(
                                      1,
                                      updatedValues.length,
                                    )
                                  : 1,
                              attributeValues: updatedValues,
                            );
                          });
                        },
                        onValuePriceChanged: (index, price) {
                          final updatedValues = [..._attribute.attributeValues];
                          updatedValues[index] = AttributeValueFormData(
                            attributeValueId: _attribute
                                .attributeValues[index]
                                .attributeValueId,
                            topic: _attribute.attributeValues[index].topic,
                            price: price,
                          );
                          setState(() {
                            _attribute = AttributeFormData(
                              attributeId: _attribute.attributeId,
                              topic: _attribute.topic,
                              isRequired: _attribute.isRequired,
                              isMultiple: _attribute.isMultiple,
                              selectedCount: _attribute.selectedCount,
                              attributeValues: updatedValues,
                            );
                          });
                        },
                        onValueDeleted: (index) {
                          if (!mounted) return;
                          try {
                            final updatedValues = [
                              ..._attribute.attributeValues,
                            ];
                            updatedValues.removeAt(index);
                            final newTotalCount = updatedValues.length;
                            setState(() {
                              _attribute = AttributeFormData(
                                attributeId: _attribute.attributeId,
                                topic: _attribute.topic,
                                isRequired: _attribute.isRequired,
                                isMultiple: _attribute.isMultiple,
                                selectedCount: _attribute.isMultiple
                                    ? _attribute.selectedCount.clamp(
                                        1,
                                        newTotalCount,
                                      )
                                    : 1,
                                attributeValues: updatedValues,
                              );
                              _rebuildFormWithAttributeValues();
                            });
                          } catch (e) {
                            debugPrint('Error removing attribute value: $e');
                          }
                        },
                        onAddValue: () {
                          if (!mounted) return;
                          try {
                            setState(() {
                              _attribute = AttributeFormData(
                                attributeId: _attribute.attributeId,
                                topic: _attribute.topic,
                                isRequired: _attribute.isRequired,
                                isMultiple: _attribute.isMultiple,
                                selectedCount: _attribute.selectedCount,
                                attributeValues: [
                                  ..._attribute.attributeValues,
                                  AttributeValueFormData(topic: '', price: 0.0),
                                ],
                              );
                              _rebuildFormWithAttributeValues();
                            });
                          } catch (e) {
                            debugPrint('Error adding attribute value: $e');
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Save button - fixed at bottom like bottom navigation
          AttributeFormSaveButtonWidget(onPressed: _saveAttribute),
        ],
      ),
    );
  }
}
