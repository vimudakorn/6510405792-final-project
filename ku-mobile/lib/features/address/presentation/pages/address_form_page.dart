import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/core/routes/address_routes.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/widget/confirmation_bottom_sheet.dart';
import 'package:mobile_app/features/address/domain/entities/address.dart';
import 'package:mobile_app/features/address/domain/types/address_label_type.dart';
import 'package:mobile_app/features/address/presentation/controllers/address_controller.dart';
import 'package:mobile_app/features/address/presentation/controllers/location_controller.dart';
import 'package:mobile_app/features/address/presentation/widgets/form/address_name_section_widget.dart';
import 'package:mobile_app/features/address/presentation/widgets/form/address_picker_button_widget.dart';
import 'package:mobile_app/features/address/presentation/widgets/form/contact_info_section_widget.dart';
import 'package:mobile_app/features/address/presentation/widgets/form/form_save_button_widget.dart';
import 'package:mobile_app/features/address/presentation/widgets/form/label_selection_widget.dart';
import 'package:mobile_app/features/address/presentation/widgets/form/note_section_widget.dart';
import 'package:mobile_app/features/cart/presentation/controllers/cart_by_id_controller.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_update_request.dart';

class AddressFormPage extends ConsumerStatefulWidget {
  final Address? address;
  final bool noteOnly;
  final bool hideAddressName;
  final int? cartId;

  const AddressFormPage({
    super.key,
    this.address,
    this.noteOnly = false,
    this.hideAddressName = false,
    this.cartId,
  });

  @override
  ConsumerState<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends ConsumerState<AddressFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _addressNameController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _contactPhoneNumberController = TextEditingController();
  final _addressLine1Controller = TextEditingController();
  final _addressLine2Controller = TextEditingController();
  final _subDistrictController = TextEditingController();
  final _districtController = TextEditingController();
  final _provinceController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  AddressLabelType? _selectedLabel;
  final _noteController = TextEditingController();

  bool _isLoading = false;
  bool _isGeocoding = false;

  @override
  void initState() {
    super.initState();
    if (widget.address != null) {
      _addressNameController.text = widget.address!.addressName;
      _contactNameController.text = widget.address!.contactName;
      _contactPhoneNumberController.text = widget.address!.contactPhoneNumber;
      _addressLine1Controller.text = widget.address!.addressLine1;
      _addressLine2Controller.text = widget.address!.addressLine2 ?? '';
      _subDistrictController.text = widget.address!.subDistrict;
      _districtController.text = widget.address!.district;
      _provinceController.text = widget.address!.province;
      _zipCodeController.text = widget.address!.zipCode;
      _latitudeController.text = widget.address!.latitude.toString();
      _longitudeController.text = widget.address!.longitude.toString();
      _selectedLabel = widget.address!.label;
      _noteController.text = widget.address!.note ?? '';
    }
  }

  Future<void> _openMapPicker() async {
    LatLng? initialLocation;
    if (_latitudeController.text.isNotEmpty &&
        _longitudeController.text.isNotEmpty) {
      final lat = double.tryParse(_latitudeController.text);
      final lon = double.tryParse(_longitudeController.text);
      if (lat != null && lon != null) {
        initialLocation = LatLng(lat, lon);
      }
    }

    final selectedLocation = await context.push<LatLng>(
      '/address/map-picker',
      extra: MapPickerParams(
        initialLocation: initialLocation,
        returnLocation: true,
      ),
    );

    if (selectedLocation != null) {
      _updateLocationFromMap(selectedLocation);
    }
  }

  Future<void> _updateLocationFromMap(LatLng location) async {
    setState(() {
      _isGeocoding = true;
    });

    // Update lat/long
    _latitudeController.text = location.latitude.toString();
    _longitudeController.text = location.longitude.toString();

    // Reverse geocode to get address
    await ref
        .read(locationControllerProvider.notifier)
        .reverseGeocode(
          latitude: location.latitude,
          longitude: location.longitude,
        );

    final locationState = ref.read(locationControllerProvider);
    locationState.whenData((data) {
      if (data.geocodedAddress != null) {
        final geocoded = data.geocodedAddress!;
        if (geocoded.addressLine1 != null) {
          _addressLine1Controller.text = geocoded.addressLine1!;
        }
        if (geocoded.addressLine2 != null) {
          _addressLine2Controller.text = geocoded.addressLine2!;
        }
        if (geocoded.subDistrict != null) {
          _subDistrictController.text = geocoded.subDistrict!;
        }
        if (geocoded.district != null) {
          _districtController.text = geocoded.district!;
        }
        if (geocoded.province != null) {
          _provinceController.text = geocoded.province!;
        }
        if (geocoded.zipCode != null) {
          _zipCodeController.text = geocoded.zipCode!;
        }
        // In checkout edit mode, address name field is hidden.
        // Keep snapshot address name aligned with the latest map selection.
        if (widget.hideAddressName) {
          final inferredAddressName = _buildAddressNameFromLocationFields();
          if (inferredAddressName.isNotEmpty) {
            _addressNameController.text = inferredAddressName;
          }
        }
        // Trigger rebuild to show address summary
        setState(() {});
      }
    });

    setState(() {
      _isGeocoding = false;
    });
  }

  @override
  void dispose() {
    _addressNameController.dispose();
    _contactNameController.dispose();
    _contactPhoneNumberController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _subDistrictController.dispose();
    _districtController.dispose();
    _provinceController.dispose();
    _zipCodeController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// Update cart with address information if cartId is provided
  Future<bool> _updateCartIfNeeded(Address address) async {
    if (widget.cartId == null || widget.cartId! <= 0) {
      return true; // No cart to update, consider success
    }

    try {
      final request = CartUpdateRequest(
        contactName: address.contactName,
        contactPhoneNumber: address.contactPhoneNumber,
        addressName: address.addressName,
        addressLine1: address.addressLine1,
        addressLine2: address.addressLine2,
        subDistrict: address.subDistrict,
        district: address.district,
        province: address.province,
        zipCode: address.zipCode,
        latitude: address.latitude,
        longitude: address.longitude,
        note: address.note,
      );
      final success = await ref
          .read(cartByIdControllerProvider(widget.cartId!).notifier)
          .updateCart(
            cartId: widget.cartId!,
            request: request,
            refreshAfterUpdate:
                false, // Don't refresh to avoid loading indicator
          );
      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ไม่สามารถอัปเดตตะกร้าได้'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return success;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ไม่สามารถอัปเดตตะกร้าได้: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return false;
    }
  }

  Future<void> _handleSubmit() async {
    // If noteOnly mode, just return the address with updated note
    if (widget.noteOnly) {
      final address = Address(
        addressId: widget.address?.addressId ?? 0,
        contactName: widget.address?.contactName ?? '',
        contactPhoneNumber: widget.address?.contactPhoneNumber ?? '',
        addressName: widget.address?.addressName ?? '',
        addressLine1: widget.address?.addressLine1 ?? '',
        addressLine2: widget.address?.addressLine2,
        subDistrict: widget.address?.subDistrict ?? '',
        district: widget.address?.district ?? '',
        province: widget.address?.province ?? '',
        zipCode: widget.address?.zipCode ?? '',
        latitude: widget.address?.latitude ?? 0.0,
        longitude: widget.address?.longitude ?? 0.0,
        label: widget.address?.label,
        note: _noteController.text.isEmpty ? null : _noteController.text,
      );

      // Update cart if cartId is provided
      if (widget.cartId != null) {
        setState(() {
          _isLoading = true;
        });
        final success = await _updateCartIfNeeded(address);
        setState(() {
          _isLoading = false;
        });
        if (!success) {
          return; // Don't return address if cart update failed
        }
      }

      if (mounted) {
        context.pop(address);
      }
      return;
    }

    // If hideAddressName mode (editing from checkout) and addressId is 0,
    // just return the updated address without saving to address repository
    if (widget.hideAddressName && (widget.address?.addressId ?? 0) == 0) {
      // Validate address fields
      if (_addressLine1Controller.text.isEmpty ||
          _subDistrictController.text.isEmpty ||
          _districtController.text.isEmpty ||
          _provinceController.text.isEmpty ||
          _zipCodeController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('กรุณาเลือกที่อยู่จากแผนที่'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Validate latitude and longitude
      final latitude = double.tryParse(_latitudeController.text);
      final longitude = double.tryParse(_longitudeController.text);
      if (latitude == null || longitude == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('กรุณาเลือกตำแหน่งจากแผนที่'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (!_formKey.currentState!.validate()) {
        return;
      }

      // Return updated address without saving to repository
      final inferredAddressName = _buildAddressNameFromLocationFields();
      final address = Address(
        addressId: 0,
        contactName: _contactNameController.text,
        contactPhoneNumber: _contactPhoneNumberController.text,
        addressName: inferredAddressName.isNotEmpty
            ? inferredAddressName
            : (widget.address?.addressName ?? _addressNameController.text),
        addressLine1: _addressLine1Controller.text,
        addressLine2: _addressLine2Controller.text.isEmpty
            ? null
            : _addressLine2Controller.text,
        subDistrict: _subDistrictController.text,
        district: _districtController.text,
        province: _provinceController.text,
        zipCode: _zipCodeController.text,
        latitude: latitude,
        longitude: longitude,
        label: null,
        note: _noteController.text.isEmpty ? null : _noteController.text,
      );

      // Update cart if cartId is provided
      if (widget.cartId != null) {
        setState(() {
          _isLoading = true;
        });
        final success = await _updateCartIfNeeded(address);
        setState(() {
          _isLoading = false;
        });
        if (!success) {
          return; // Don't return address if cart update failed
        }
      }

      if (mounted) {
        context.pop(address);
      }
      return;
    }

    // Validate address fields
    if (_addressLine1Controller.text.isEmpty ||
        _subDistrictController.text.isEmpty ||
        _districtController.text.isEmpty ||
        _provinceController.text.isEmpty ||
        _zipCodeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณาเลือกที่อยู่จากแผนที่'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate latitude and longitude
    final latitude = double.tryParse(_latitudeController.text);
    final longitude = double.tryParse(_longitudeController.text);
    if (latitude == null || longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณาเลือกตำแหน่งจากแผนที่'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    Address? savedAddress;

    final success = widget.address == null
        ? await ref
              .read(addressControllerProvider.notifier)
              .createAddress(
                contactName: _contactNameController.text,
                contactPhoneNumber: _contactPhoneNumberController.text,
                addressName: _addressNameController.text,
                addressLine1: _addressLine1Controller.text,
                addressLine2: _addressLine2Controller.text.isEmpty
                    ? null
                    : _addressLine2Controller.text,
                subDistrict: _subDistrictController.text,
                district: _districtController.text,
                province: _provinceController.text,
                zipCode: _zipCodeController.text,
                latitude: latitude,
                longitude: longitude,
                label: _selectedLabel,
                note: _noteController.text.isEmpty
                    ? null
                    : _noteController.text,
              )
        : await ref
              .read(addressControllerProvider.notifier)
              .updateAddress(
                addressId: widget.address!.addressId,
                contactName: _contactNameController.text,
                contactPhoneNumber: _contactPhoneNumberController.text,
                addressName: _addressNameController.text,
                addressLine1: _addressLine1Controller.text,
                addressLine2: _addressLine2Controller.text.isEmpty
                    ? null
                    : _addressLine2Controller.text,
                subDistrict: _subDistrictController.text,
                district: _districtController.text,
                province: _provinceController.text,
                zipCode: _zipCodeController.text,
                latitude: latitude,
                longitude: longitude,
                label: _selectedLabel,
                note: _noteController.text.isEmpty
                    ? null
                    : _noteController.text,
              );

    if (success) {
      // Create Address object to return
      savedAddress = Address(
        addressId: widget.address?.addressId ?? 0,
        contactName: _contactNameController.text,
        contactPhoneNumber: _contactPhoneNumberController.text,
        addressName: _addressNameController.text,
        addressLine1: _addressLine1Controller.text,
        addressLine2: _addressLine2Controller.text.isEmpty
            ? null
            : _addressLine2Controller.text,
        subDistrict: _subDistrictController.text,
        district: _districtController.text,
        province: _provinceController.text,
        zipCode: _zipCodeController.text,
        latitude: latitude,
        longitude: longitude,
        label: _selectedLabel,
        note: _noteController.text.isEmpty ? null : _noteController.text,
      );

      // Update cart if cartId is provided
      if (widget.cartId != null) {
        final cartUpdateSuccess = await _updateCartIfNeeded(savedAddress);
        if (!cartUpdateSuccess) {
          setState(() {
            _isLoading = false;
          });
          return; // Don't return address if cart update failed
        }
      }
    }

    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      context.pop(savedAddress);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('เกิดข้อผิดพลาด กรุณาลองอีกครั้ง'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _getAddressSummary() {
    final parts = <String>[];
    if (_addressLine1Controller.text.isNotEmpty) {
      parts.add(_addressLine1Controller.text);
    }
    if (_subDistrictController.text.isNotEmpty) {
      parts.add(_subDistrictController.text);
    }
    if (_districtController.text.isNotEmpty) {
      parts.add(_districtController.text);
    }
    if (_provinceController.text.isNotEmpty) {
      parts.add(_provinceController.text);
    }
    if (_zipCodeController.text.isNotEmpty) {
      parts.add(_zipCodeController.text);
    }
    return parts.join(', ');
  }

  String _buildAddressNameFromLocationFields() {
    final parts = <String>[];
    if (_addressLine1Controller.text.isNotEmpty) {
      parts.add(_addressLine1Controller.text);
    }
    if (_subDistrictController.text.isNotEmpty) {
      parts.add(_subDistrictController.text);
    }
    if (_districtController.text.isNotEmpty) {
      parts.add(_districtController.text);
    }
    if (_provinceController.text.isNotEmpty) {
      parts.add(_provinceController.text);
    }
    if (_zipCodeController.text.isNotEmpty) {
      parts.add(_zipCodeController.text);
    }
    return parts.join(', ');
  }

  bool _hasAddressData() {
    return _addressLine1Controller.text.isNotEmpty ||
        _subDistrictController.text.isNotEmpty ||
        _districtController.text.isNotEmpty ||
        _provinceController.text.isNotEmpty ||
        _zipCodeController.text.isNotEmpty;
  }

  Future<void> _handleDelete() async {
    if (widget.address == null) return;

    // Show confirmation bottom sheet
    final confirmed = await ConfirmationBottomSheet.show(
      context: context,
      title: 'ต้องการลบที่อยู่นี้ใช่ไหม ?',
      description: 'เราจะจัดการลบที่อยู่นี้ให้..แต่..เปลี่ยนใจทีหลังไม่ได้นะ',
      confirmText: 'ใช่ ลบที่อยู่นี้เลย',
      cancelText: 'ยกเลิก',
      isDestructive: true,
    );

    if (confirmed != true) return;

    setState(() {
      _isLoading = true;
    });

    final success = await ref
        .read(addressControllerProvider.notifier)
        .deleteAddress(addressId: widget.address!.addressId);

    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('ลบที่อยู่สำเร็จ')));
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('เกิดข้อผิดพลาด กรุณาลองอีกครั้ง'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.address != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.noteOnly
              ? 'แก้ไขโน้ตถึงไรเดอร์'
              : isEditing
              ? 'แก้ไขรายละเอียดจัดส่ง'
              : 'ที่อยู่จัดส่ง',
          style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_outlined, size: 28),
          onPressed: () => context.pop(),
        ),
        actions: isEditing && !widget.noteOnly && !widget.hideAddressName
            ? [
                TextButton(
                  onPressed: _isLoading ? null : _handleDelete,
                  child: Text(
                    'ลบออก',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 16,
                    ),
                  ),
                ),
              ]
            : null,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  if (!widget.noteOnly) ...[
                    // Section 1: Address name* (hide if from checkout)
                    if (!widget.hideAddressName) ...[
                      AddressNameSectionWidget(
                        controller: _addressNameController,
                      ),
                      const SizedBox(height: 24),
                    ],
                    // Section 2: Contact info*
                    ContactInfoSectionWidget(
                      nameController: _contactNameController,
                      phoneController: _contactPhoneNumberController,
                    ),
                    const SizedBox(height: 24),
                    // Section 3: Address info*
                    AddressPickerButtonWidget(
                      onTap: _openMapPicker,
                      isGeocoding: _isGeocoding,
                      addressSummary: _getAddressSummary(),
                      hasAddressData: _hasAddressData(),
                    ),
                    const SizedBox(height: 24),
                  ],
                  // Section 4: Note to rider
                  NoteSectionWidget(controller: _noteController),
                  if (!widget.noteOnly) ...[
                    const SizedBox(height: 24),
                    // Section 5: Label with icon selection (hide if from checkout)
                    if (!widget.hideAddressName) ...[
                      LabelSelectionWidget(
                        selectedLabel: _selectedLabel,
                        onLabelChanged: (label) {
                          setState(() {
                            _selectedLabel = label;
                          });
                        },
                      ),
                      const SizedBox(height: 24),
                    ],
                  ],
                ],
              ),
            ),
            // Bottom sheet button
            FormSaveButtonWidget(
              onPressed: _handleSubmit,
              isLoading: _isLoading,
              buttonText: 'บันทึก',
            ),
          ],
        ),
      ),
    );
  }
}
