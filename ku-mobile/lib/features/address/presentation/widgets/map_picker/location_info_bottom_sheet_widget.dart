import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/core/services/geocoding_service.dart';
import 'package:mobile_app/core/theme/app_shimmer.dart';

/// Bottom sheet widget that displays location info
/// Separated to avoid rebuilding the entire map when location changes
class LocationInfoBottomSheetWidget extends StatelessWidget {
  final LatLng? selectedLocation;
  final GeocodingResult? geocodingResult;
  final bool isGeocoding;
  final bool isLoading;
  final VoidCallback onConfirm;

  const LocationInfoBottomSheetWidget({
    super.key,
    required this.selectedLocation,
    required this.geocodingResult,
    required this.isGeocoding,
    required this.isLoading,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (selectedLocation != null) ...[
              // Geocoding result with shimmer
              Text(
                'ที่อยู่จัดส่ง',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              // Fixed height container to prevent layout shift
              SizedBox(
                height: 65, // Fixed height for address section
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Show previous result if available, even while geocoding
                      if (geocodingResult != null) ...[
                        if (geocodingResult!.hasAddress) ...[
                          // Combine all address parts including zip code and country
                          Text(
                            [
                              geocodingResult!.addressLine1,
                              geocodingResult!.subDistrict,
                              geocodingResult!.district,
                              geocodingResult!.province,
                              geocodingResult!.zipCode,
                              geocodingResult!.country,
                            ]
                                .where((e) => e != null && e.isNotEmpty)
                                .join(', '),
                            style: Theme.of(context).textTheme.bodyLarge,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ] else
                          const Text(
                            'ไม่สามารถแปลงพิกัดเป็นที่อยู่ได้',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ]
                      // Show shimmer only when geocoding new location and no result yet
                      else if (isGeocoding && geocodingResult == null)
                        // Shimmer loading state - visible shimmer skeleton
                        AppShimmer.pattern(
                          context: context,
                          pattern: ShimmerAnimationPattern.shimmerLtr,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // First line - address skeleton (full width)
                              Container(
                                height: 16,
                                width: double.infinity,
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width - 64,
                                ),
                                decoration: BoxDecoration(
                                  color: AppShimmer.skeletonColor(context),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 4),
                              // Second line - address continuation skeleton
                              Container(
                                height: 16,
                                width: double.infinity,
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width - 64,
                                ),
                                decoration: BoxDecoration(
                                  color: AppShimmer.skeletonColor(context),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading || selectedLocation == null
                    ? null
                    : onConfirm,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('ยืนยันที่อยู่ของคุณ'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

