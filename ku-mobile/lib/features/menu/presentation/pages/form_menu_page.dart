import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/media_url_resolver.dart';
import '../../../../core/widget/confirmation_bottom_sheet.dart';
import '../../../../core/widget/top_snackbar.dart';
import '../../../../core/providers/menu_provider.dart';
import '../../../menu/domain/entities/menu.dart';
import '../../../menu/domain/entities/attribute.dart';
import '../../../menu/domain/entities/attribute_value.dart';
import '../../../menu/domain/repositories/menu_repository.dart';
import '../controllers/menu_detail_controller.dart';
import '../widgets/form_menu/menu_attributes_section_widget.dart';
import '../widgets/form_menu/menu_form_fields_section_widget.dart';
import '../widgets/form_menu/menu_form_save_button_widget.dart';
import '../widgets/form_menu/menu_image_section_widget.dart';
import '../widgets/form_menu/menu_price_section_widget.dart';
import '../widgets/form_menu/menu_sale_status_widget.dart';

/// Form data class for AttributeValue (uses null for temporary IDs)
class AttributeValueFormData {
  int? attributeValueId;
  String topic;
  double price;

  AttributeValueFormData({
    this.attributeValueId,
    required this.topic,
    required this.price,
  });

  AttributeValue toEntity() {
    return AttributeValue(
      attributeValueId: attributeValueId ?? 0,
      topic: topic,
      price: price,
    );
  }

  static AttributeValueFormData fromEntity(AttributeValue value) {
    return AttributeValueFormData(
      attributeValueId: value.attributeValueId,
      topic: value.topic,
      price: value.price,
    );
  }
}

/// Form data class for Attribute (uses null for temporary IDs)
class AttributeFormData {
  int? attributeId;
  String topic;
  bool isRequired;
  bool isMultiple;
  int selectedCount;
  List<AttributeValueFormData> attributeValues;

  AttributeFormData({
    this.attributeId,
    required this.topic,
    required this.isRequired,
    required this.isMultiple,
    required this.selectedCount,
    required this.attributeValues,
  });

  int get totalCount => attributeValues.length;

  Attribute toEntity() {
    return Attribute(
      attributeId: attributeId ?? 0,
      topic: topic,
      isRequired: isRequired,
      isMultiple: isMultiple,
      selectedCount: selectedCount,
      totalCount: totalCount,
      attributeValues: attributeValues.map((v) => v.toEntity()).toList(),
    );
  }

  static AttributeFormData fromEntity(Attribute attribute) {
    return AttributeFormData(
      attributeId: attribute.attributeId,
      topic: attribute.topic,
      isRequired: attribute.isRequired,
      isMultiple: attribute.isMultiple,
      selectedCount: attribute.selectedCount,
      attributeValues: attribute.attributeValues
          .map((v) => AttributeValueFormData.fromEntity(v))
          .toList(),
    );
  }
}

class FormMenuPage extends ConsumerStatefulWidget {
  final String? menuId;

  const FormMenuPage({super.key, this.menuId});

  bool get isEditMode => menuId != null;

  @override
  ConsumerState<FormMenuPage> createState() => _FormMenuPageState();
}

class _FormMenuPageState extends ConsumerState<FormMenuPage> {
  late FormGroup _form;
  bool _isSale = false;
  String? _menuImagePath;
  List<AttributeFormData> _attributes = [];
  int _formVersion = 0; // Version counter to force rebuild
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _form = FormGroup({
      'menuName': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
      'menuDescription': FormControl<String>(value: ''),
      'menuTopic': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
      'menuPrice': FormControl<String>(
        value: '',
        validators: [Validators.required],
      ),
      'menuDiscount': FormControl<String>(
        value: '0',
        validators: [Validators.required],
      ),
      'menuStock': FormControl<String>(value: ''),
    });

    // Load menu data if edit mode - try to use cached data first, then load from API
    if (widget.isEditMode) {
      // Delay to avoid modifying provider during widget lifecycle
      Future.microtask(() {
        _tryLoadFromCache();
        _loadMenuData();
      });
    }
  }

  String _getAttributeTopicControlName(int index) => 'attr_${index}_topic';
  String _getAttributeSelectedCountControlName(int index) =>
      'attr_${index}_selectedCount';
  String _getAttributeValueTopicControlName(int attrIndex, int valueIndex) =>
      'attr_${attrIndex}_value_${valueIndex}_topic';

  void _rebuildFormWithAttributes() {
    if (!mounted) return;

    // Use addPostFrameCallback to ensure dispose happens after current frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      // Get current values from existing form before disposing
      final currentValues = <String, dynamic>{};
      try {
        for (final entry in _form.controls.entries) {
          if (!entry.key.startsWith('attr_')) {
            currentValues[entry.key] = entry.value.value;
          }
        }
      } catch (e) {
        // Form might already be disposed, use default values
        debugPrint('Error reading form values: $e');
      }

      // Create new controls map
      final newControls = <String, AbstractControl<dynamic>>{
        'menuName': FormControl<String>(
          value: currentValues['menuName'] as String? ?? '',
          validators: [Validators.required],
        ),
        'menuDescription': FormControl<String>(
          value: currentValues['menuDescription'] as String? ?? '',
        ),
        'menuTopic': FormControl<String>(
          value: currentValues['menuTopic'] as String? ?? '',
          validators: [Validators.required],
        ),
        'menuPrice': FormControl<String>(
          value: currentValues['menuPrice'] as String? ?? '',
          validators: [Validators.required],
        ),
        'menuDiscount': FormControl<String>(
          value: currentValues['menuDiscount'] as String? ?? '0',
          validators: [Validators.required],
        ),
        'menuStock': FormControl<String>(
          value: currentValues['menuStock'] as String? ?? '',
        ),
      };

      // Add attribute controls
      for (int i = 0; i < _attributes.length; i++) {
        final attr = _attributes[i];
        newControls[_getAttributeTopicControlName(i)] = FormControl<String>(
          value: attr.topic,
        );
        newControls[_getAttributeSelectedCountControlName(i)] =
            FormControl<String>(value: attr.selectedCount.toString());

        for (int j = 0; j < attr.attributeValues.length; j++) {
          newControls[_getAttributeValueTopicControlName(i, j)] =
              FormControl<String>(value: attr.attributeValues[j].topic);
        }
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

  void _tryLoadFromCache() {
    // Try to find menu from cached menu list first
    final menuId = int.tryParse(widget.menuId ?? '');
    if (menuId == null) return;

    final menusState = ref.read(storeMenusByTopicProvider);
    menusState.whenData((groupedMenus) {
      // Search for menu in all groups
      Menu? foundMenu;
      for (final menus in groupedMenus.values) {
        try {
          foundMenu = menus.firstWhere((menu) => menu.menuId == menuId);
          break;
        } catch (e) {
          // Menu not found in this group, continue searching
          continue;
        }
      }

      if (foundMenu != null && foundMenu.menuId == menuId && mounted) {
        debugPrint('Loading menu from cache: ${foundMenu.menuId}');
        debugPrint(
          'Cache menu attributes count: ${foundMenu.menuAttributes?.length ?? 0}',
        );
        if (foundMenu.menuAttributes != null &&
            foundMenu.menuAttributes!.isNotEmpty) {
          debugPrint(
            'Cache menu attributes: ${foundMenu.menuAttributes!.map((a) => '${a.topic} (${a.attributeValues.length} values)').toList()}',
          );
        }
        setState(() {
          _form.control('menuName').value = foundMenu!.menuName;
          _form.control('menuDescription').value =
              foundMenu.menuDescription ?? '';
          _form.control('menuTopic').value = foundMenu.menuTopic;
          _form.control('menuPrice').value = foundMenu.menuPrice.toString();
          _form.control('menuDiscount').value = foundMenu.menuDiscount
              .toString();
          _form.control('menuStock').value =
              foundMenu.menuStock?.toString() ?? '';
          _isSale = foundMenu.isSale;
          _menuImagePath = foundMenu.menuImagePath;
          // Load attributes from cache (will be overridden by API if available)
          _attributes =
              foundMenu.menuAttributes
                  ?.map((attr) => AttributeFormData.fromEntity(attr))
                  .toList() ??
              [];
          debugPrint('Populated attributes from cache: ${_attributes.length}');
          _rebuildFormWithAttributes();
        });
      }
    });
  }

  Future<void> _loadMenuData() async {
    if (widget.menuId == null || widget.menuId!.isEmpty) return;

    // Check if menuId is a valid number
    final menuId = int.tryParse(widget.menuId!);
    if (menuId == null) {
      debugPrint('Invalid menuId: ${widget.menuId}');
      return;
    }

    // Call API to load menu detail
    await ref
        .read(menuDetailControllerProvider.notifier)
        .findMenuDetail(menuId: menuId);
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  double _calculateSalePrice() {
    final price =
        double.tryParse(_form.control('menuPrice').value as String? ?? '0') ??
        0;
    final discount =
        double.tryParse(
          _form.control('menuDiscount').value as String? ?? '0',
        ) ??
        0;
    return (price - discount).clamp(0, double.infinity);
  }

  Future<void> _confirmDeleteMenu() async {
    final confirmed = await ConfirmationBottomSheet.show(
      context: context,
      title: 'ต้องการลบเมนูนี้ใช่ไหม?',
      description: 'การลบจะไม่สามารถกู้คืนได้',
      confirmText: 'ใช่ ลบเมนูนี้',
      cancelText: 'ยกเลิก',
      isDestructive: true,
    );
    if (confirmed != true || !mounted) return;

    final parsedMenuId = int.tryParse(widget.menuId ?? '');
    if (parsedMenuId == null) {
      TopSnackBar.showError(context, 'รหัสเมนูไม่ถูกต้อง');
      return;
    }

    setState(() => _isDeleting = true);
    try {
      final menuRepository = sl<MenuRepository>();
      final result = await menuRepository.deleteMenu(menuId: parsedMenuId);
      final hasError = result.when(
        success: (_) => false,
        error: (failure) {
          if (mounted) {
            TopSnackBar.showError(context, failure.userMessage);
          }
          return true;
        },
      );
      if (hasError) return;

      try {
        final _ = await ref.refresh(storeMenusByTopicProvider.future);
      } catch (e, st) {
        debugPrint('Refresh store menus after delete: $e\n$st');
      }

      if (mounted) {
        TopSnackBar.showSuccess(context, 'ลบเมนูสำเร็จ');
        context.pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  Future<void> _saveMenu() async {
    // Validate form
    if (!_form.valid) {
      _form.markAllAsTouched();
      return;
    }

    try {
      final menuName = _form.control('menuName').value as String;
      // final menuDescription = _form.control('menuDescription').value as String?;
      final menuTopic = _form.control('menuTopic').value as String;
      final menuPrice = double.tryParse(
        _form.control('menuPrice').value as String? ?? '',
      );
      final menuDiscount =
          double.tryParse(
            _form.control('menuDiscount').value as String? ?? '0',
          ) ??
          0;
      // final menuStock = int.tryParse(
      //   _form.control('menuStock').value as String? ?? '',
      // );

      if (menuPrice == null || menuPrice <= 0) {
        if (mounted) {
          TopSnackBar.showError(context, 'โปรดกรอกราคาให้ถูกต้อง');
        }
        return;
      }

      // Validate attributes
      for (int i = 0; i < _attributes.length; i++) {
        final attr = _attributes[i];
        if (attr.topic.trim().isEmpty) {
          if (mounted) {
            TopSnackBar.showError(context, 'กรุณากรอกชื่อตัวเลือกที่ ${i + 1}');
          }
          return;
        }

        if (attr.attributeValues.isEmpty) {
          if (mounted) {
            TopSnackBar.showError(
              context,
              'ตัวเลือก "${attr.topic}" ต้องมีตัวเลือกย่อยอย่างน้อย 1 รายการ',
            );
          }
          return;
        }

        for (int j = 0; j < attr.attributeValues.length; j++) {
          final value = attr.attributeValues[j];
          if (value.topic.trim().isEmpty) {
            if (mounted) {
              TopSnackBar.showError(
                context,
                'กรุณากรอกชื่อตัวเลือกย่อยที่ ${j + 1} ในตัวเลือก "${attr.topic}"',
              );
            }
            return;
          }
          if (value.price < 0) {
            if (mounted) {
              TopSnackBar.showError(
                context,
                'ราคาของตัวเลือกย่อย "${value.topic}" ในตัวเลือก "${attr.topic}" ต้องมากกว่าหรือเท่ากับ 0',
              );
            }
            return;
          }
        }

        if (attr.isMultiple &&
            attr.selectedCount > 0 &&
            attr.selectedCount > attr.totalCount) {
          if (mounted) {
            TopSnackBar.showError(
              context,
              'จำนวนสูงสุดที่เลือกได้ในตัวเลือก "${attr.topic}" ต้องไม่เกินจำนวนตัวเลือกย่อย (${attr.totalCount})',
            );
          }
          return;
        }
      }

      // Convert AttributeFormData to List<Attribute>
      final List<Attribute> attributes = _attributes
          .map((attrData) => attrData.toEntity())
          .toList();
      final menuStock = int.tryParse(
        _form.control('menuStock').value as String? ?? '',
      );

      final menuRepository = sl<MenuRepository>();
      final description = (_form.control('menuDescription').value as String?)
          ?.trim();

      int? targetMenuId;
      if (widget.isEditMode) {
        final parsedMenuId = int.tryParse(widget.menuId ?? '');
        if (parsedMenuId == null) {
          if (mounted) {
            TopSnackBar.showError(context, 'รหัสเมนูไม่ถูกต้อง');
          }
          return;
        }
        targetMenuId = parsedMenuId;
        final updateResult = await menuRepository.updateMenu(
          menuId: parsedMenuId,
          topic: menuTopic.trim(),
          isSale: _isSale,
          name: menuName.trim(),
          description: description,
          price: menuPrice,
          discount: menuDiscount,
          stock: menuStock,
          attributes: attributes,
        );
        final hasError = updateResult.when(
          success: (_) => false,
          error: (failure) {
            if (mounted) {
              TopSnackBar.showError(context, failure.userMessage);
            }
            return true;
          },
        );
        if (hasError) return;
      } else {
        final createResult = await menuRepository.createMenu(
          topic: menuTopic.trim(),
          isSale: _isSale,
          name: menuName.trim(),
          description: description,
          price: menuPrice,
          discount: menuDiscount,
          stock: menuStock,
          attributes: attributes,
        );
        final hasError = createResult.when(
          success: (menuId) {
            targetMenuId = menuId;
            return false;
          },
          error: (failure) {
            if (mounted) {
              TopSnackBar.showError(context, failure.userMessage);
            }
            return true;
          },
        );
        if (hasError) return;
      }

      String? uploadWarning;
      // Only upload when user picked a device file; API-relative paths must not
      // be treated as local (old _isLocalFilePath was true for any path without URI scheme).
      if (isDeviceLocalImagePath(_menuImagePath)) {
        if (targetMenuId == null) {
          uploadWarning = 'ไม่พบรหัสเมนูจากผลลัพธ์การบันทึก';
        } else {
          final pathForUpload = deviceLocalImagePathForFile(_menuImagePath!);
          final uploadResult = await menuRepository.uploadMenuImage(
            menuId: targetMenuId!,
            filePath: pathForUpload,
          );
          uploadResult.when(
            success: (_) {},
            error: (failure) {
              uploadWarning = failure.userMessage;
            },
          );
        }
      }

      try {
        final _ = await ref.refresh(storeMenusByTopicProvider.future);
      } catch (e, st) {
        debugPrint('Refresh store menus after save: $e\n$st');
      }
      if (widget.isEditMode && targetMenuId != null) {
        await ref
            .read(menuDetailControllerProvider.notifier)
            .findMenuDetail(menuId: targetMenuId!);
      }

      if (mounted) {
        if (uploadWarning != null) {
          TopSnackBar.showError(
            context,
            'บันทึกเมนูสำเร็จ แต่รูปภาพอัปโหลดไม่สำเร็จ: $uploadWarning',
          );
        } else {
          TopSnackBar.showSuccess(
            context,
            widget.isEditMode ? 'อัปเดตเมนูสำเร็จ' : 'สร้างเมนูสำเร็จ',
          );
        }
        context.pop();
      }
    } catch (e) {
      debugPrint('Save menu error: $e');
      if (mounted) {
        TopSnackBar.showError(context, 'เกิดข้อผิดพลาด: ${e.toString()}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to menu detail state changes and populate form when data loads (only in edit mode)
    if (widget.isEditMode) {
      ref.listen<AsyncValue<Menu?>>(menuDetailControllerProvider, (
        previous,
        next,
      ) {
        next.whenData((menu) {
          if (menu != null && mounted) {
            // Always update from API response (API has more complete data than cache)
            debugPrint('Loading menu detail from API: ${menu.menuId}');
            debugPrint(
              'Menu attributes count: ${menu.menuAttributes?.length ?? 0}',
            );
            if (menu.menuAttributes != null) {
              debugPrint(
                'Menu attributes: ${menu.menuAttributes!.map((a) => a.topic).toList()}',
              );
            }
            setState(() {
              _form.control('menuName').value = menu.menuName;
              _form.control('menuDescription').value =
                  menu.menuDescription ?? '';
              _form.control('menuTopic').value = menu.menuTopic;
              _form.control('menuPrice').value = menu.menuPrice.toString();
              _form.control('menuDiscount').value = menu.menuDiscount
                  .toString();
              _form.control('menuStock').value =
                  menu.menuStock?.toString() ?? '';
              _isSale = menu.isSale;
              _menuImagePath = menu.menuImagePath;
              // Always update attributes from API (API has complete data)
              _attributes =
                  menu.menuAttributes
                      ?.map((attr) => AttributeFormData.fromEntity(attr))
                      .toList() ??
                  [];
              debugPrint('Populated attributes count: ${_attributes.length}');
              _rebuildFormWithAttributes();
            });
          }
        });
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditMode ? 'แก้ไขเมนู' : 'เพิ่มเมนู',
          style: AppText.h6(context).copyWith(fontWeight: FontWeight.w900),
        ),
        actions: widget.isEditMode
            ? [
                TextButton(
                  onPressed: _isDeleting ? null : _confirmDeleteMenu,
                  child: Text(
                    'ลบเมนู',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 16,
                    ),
                  ),
                ),
              ]
            : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: ReactiveForm(
            key: ValueKey(
              _formVersion,
            ), // Force rebuild when form version changes
            formGroup: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Menu Image Section
                MenuImageSectionWidget(
                  imagePath: _menuImagePath,
                  onImagePicked: (path) {
                    setState(() {
                      _menuImagePath = path;
                    });
                  },
                  onImageRemoved: () {
                    setState(() {
                      _menuImagePath = null;
                    });
                  },
                ),
                SizedBox(height: 32.h),

                // Menu Form Fields Section
                MenuFormFieldsSectionWidget(),
                SizedBox(height: 16.h),

                // Price Section
                MenuPriceSectionWidget(
                  form: _form,
                  calculateSalePrice: _calculateSalePrice,
                  onPriceChanged: () {
                    setState(() {});
                  },
                ),

                // Sale Status Section
                MenuSaleStatusWidget(
                  isSale: _isSale,
                  onChanged: (value) {
                    setState(() {
                      _isSale = value;
                    });
                  },
                ),

                SizedBox(height: 40.h),

                // Divider between sections
                const Divider(height: 1, thickness: 1),

                SizedBox(height: 40.h),

                // Attributes Section
                MenuAttributesSectionWidget(
                  menuId: widget.menuId,
                  attributes: _attributes,
                  onAttributeAdded: (newAttribute) {
                    setState(() {
                      _attributes.add(newAttribute);
                      _rebuildFormWithAttributes();
                    });
                  },
                  onAttributeUpdated: (index, updatedAttribute) {
                    setState(() {
                      _attributes[index] = updatedAttribute;
                      _rebuildFormWithAttributes();
                    });
                  },
                  onAttributeDeleted: (index) {
                    setState(() {
                      _attributes.removeAt(index);
                      _rebuildFormWithAttributes();
                    });
                  },
                ),

                SizedBox(height: 32.h),

                // Food Category (placeholder - skip for now)
                // TODO: Add food category selection when API is available

                // Save button
                MenuFormSaveButtonWidget(
                  isEditMode: widget.isEditMode,
                  onPressed: _saveMenu,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
