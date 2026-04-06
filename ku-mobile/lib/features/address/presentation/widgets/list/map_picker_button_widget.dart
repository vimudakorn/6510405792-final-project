import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/routes/address_routes.dart';
import 'package:mobile_app/core/services/geocoding_service.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/features/address/data/datasources/address_local_datasource.dart';
import 'package:mobile_app/features/address/domain/entities/address.dart';
import 'package:mobile_app/features/address/domain/entities/current_location_address.dart';
import 'package:mobile_app/core/providers/address_provider.dart';
import 'package:mobile_app/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MapPickerButtonWidget extends ConsumerWidget {
  const MapPickerButtonWidget({super.key});

  Future<Address?> _handleMapPickerResult(
      BuildContext context, LatLng? location) async {
    if (location == null) return null;

    try {
      // Reverse geocode to get address details
      final geocodingService = sl<GeocodingService>();
      final geocodedResult = await geocodingService.reverseGeocode(
        latitude: location.latitude,
        longitude: location.longitude,
      );

      if (!geocodedResult.hasAddress) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('ไม่สามารถแปลงพิกัดเป็นที่อยู่ได้')),
          );
        }
        return null;
      }

      // Get profile for contact info
      final profileLocalDataSource = sl<ProfileLocalDataSource>();
      final profile = await profileLocalDataSource.getProfile();

      final contactName = profile?.fullName ?? 'ผู้ใช้';
      final contactPhoneNumber = profile?.phoneNumber ?? '';

      // Create full address name from geocoded result
      final addressNameParts = <String>[];
      if (geocodedResult.addressLine1 != null &&
          geocodedResult.addressLine1!.isNotEmpty) {
        addressNameParts.add(geocodedResult.addressLine1!);
      }
      if (geocodedResult.subDistrict != null &&
          geocodedResult.subDistrict!.isNotEmpty) {
        addressNameParts.add(geocodedResult.subDistrict!);
      }
      if (geocodedResult.district != null &&
          geocodedResult.district!.isNotEmpty) {
        addressNameParts.add(geocodedResult.district!);
      }
      if (geocodedResult.province != null &&
          geocodedResult.province!.isNotEmpty) {
        addressNameParts.add(geocodedResult.province!);
      }
      if (geocodedResult.zipCode != null &&
          geocodedResult.zipCode!.isNotEmpty) {
        addressNameParts.add(geocodedResult.zipCode!);
      }
      final addressName = addressNameParts.isNotEmpty
          ? addressNameParts.join(', ')
          : 'ตำแหน่งที่เลือก';

      // Create Address object
      final address = Address(
        addressId: 0, // Temporary address from map picker
        contactName: contactName,
        contactPhoneNumber: contactPhoneNumber,
        addressName: addressName,
        addressLine1: geocodedResult.addressLine1 ?? '',
        addressLine2: geocodedResult.addressLine2,
        subDistrict: geocodedResult.subDistrict ?? '',
        district: geocodedResult.district ?? '',
        province: geocodedResult.province ?? '',
        zipCode: geocodedResult.zipCode ?? '',
        latitude: location.latitude,
        longitude: location.longitude,
        label: null,
        note: null,
      );

      // Save to local datasource
      final currentLocationAddress = CurrentLocationAddress(
        latitude: location.latitude,
        longitude: location.longitude,
        addressName: addressName,
        addressLine1: geocodedResult.addressLine1 ?? '',
        addressLine2: geocodedResult.addressLine2,
        subDistrict: geocodedResult.subDistrict ?? '',
        district: geocodedResult.district ?? '',
        province: geocodedResult.province ?? '',
        zipCode: geocodedResult.zipCode ?? '',
        contactName: contactName,
        contactPhoneNumber: contactPhoneNumber,
      );

      final addressLocalDataSource = sl<AddressLocalDataSource>();
      await addressLocalDataSource.saveCurrentLocationAddress(
        currentLocationAddress,
      );

      return address;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('เกิดข้อผิดพลาด: ${e.toString()}')),
        );
      }
      return null;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () async {
        final location = await context.push<LatLng>(
          '/address/map-picker',
          extra: const MapPickerParams(
            returnLocation: true,
          ),
        );

        if (location != null && context.mounted) {
          final address = await _handleMapPickerResult(context, location);
          if (address != null && context.mounted) {
            // Invalidate currentAddressProvider to refresh
            ref.invalidate(currentAddressProvider);
            // Pop with address as result
            context.pop(address);
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 16.0,
        ),
        child: Row(
          children: [
            const Icon(
              Iconsax.map_copy,
              size: 22,
              color: AppColors.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'ค้นหาที่อยู่บนแผนที่',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 16,
                    ),
              ),
            ),
            const Icon(
              Icons.chevron_right_outlined,
              size: 22,
              color: AppColors.primaryTextLight,
            ),
          ],
        ),
      ),
    );
  }
}

