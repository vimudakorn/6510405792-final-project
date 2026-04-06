import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/providers/address_provider.dart';
import 'package:mobile_app/core/services/geocoding_service.dart';
import 'package:mobile_app/core/services/location_service.dart';
import 'package:mobile_app/features/address/data/datasources/address_local_datasource.dart';
import 'package:mobile_app/features/address/domain/entities/current_location_address.dart';
import 'package:mobile_app/features/address/presentation/controllers/location_controller.dart';
import 'package:mobile_app/features/address/presentation/widgets/map_picker_widget.dart';
import 'package:mobile_app/features/address/presentation/widgets/map_picker/location_info_bottom_sheet_widget.dart';
import 'package:mobile_app/features/profile/data/datasources/profile_local_datasource.dart';

class AddressMapPickerPage extends ConsumerStatefulWidget {
  final LatLng? initialLocation;
  final bool returnLocation;

  const AddressMapPickerPage({
    super.key,
    this.initialLocation,
    this.returnLocation = false,
  });

  @override
  ConsumerState<AddressMapPickerPage> createState() =>
      _AddressMapPickerPageState();
}

class _AddressMapPickerPageState extends ConsumerState<AddressMapPickerPage> {
  LatLng? _selectedLocation;
  bool _isLoading = false;
  GeocodingResult? _geocodingResult;
  bool _isGeocoding = false;
  Timer? _geocodingTimer;

  // Search state
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSearching = false;
  List<Location> _searchResults = [];
  Map<Location, GeocodingResult> _searchResultAddresses = {};
  Timer? _searchTimer;

  @override
  void initState() {
    super.initState();

    // Use initialLocation if provided, otherwise get current location
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialLocation != null) {
        // Use provided initial location
        setState(() {
          _selectedLocation = widget.initialLocation;
          _isLoading = false;
        });
        _performReverseGeocoding(widget.initialLocation!);
      } else {
        // Get current location only if no initial location provided
        _loadCurrentLocation();
      }
    });
  }

  @override
  void dispose() {
    _geocodingTimer?.cancel();
    _searchTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentLocation() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    // Get current location
    await ref.read(locationControllerProvider.notifier).getCurrentLocation();

    // Wait a bit for state to update
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    // Read the updated state
    final locationState = ref.read(locationControllerProvider);

    // Check if we got location
    final locationData = locationState.valueOrNull;
    if (locationData?.currentPosition != null) {
      final position = locationData!.currentPosition!;
      final location = LatLng(position.latitude, position.longitude);
      if (mounted) {
        setState(() {
          _selectedLocation = location;
          _isLoading = false;
        });
        _performReverseGeocoding(location);
      }
    } else {
      // If current location not available, try to use last known location
      // or use initialLocation or default
      // Try to get last known location directly
      final lastKnown = await sl<LocationService>().getLastKnownLocation();

      if (lastKnown != null && mounted) {
        final location = LatLng(lastKnown.latitude, lastKnown.longitude);
        setState(() {
          _selectedLocation = location;
          _isLoading = false;
        });
        _performReverseGeocoding(location);
      } else if (mounted) {
        // Use initialLocation or default
        final location =
            widget.initialLocation ??
            const LatLng(13.7563, 100.5018); // Default to Bangkok
        setState(() {
          _selectedLocation = location;
          _isLoading = false;
        });
        _performReverseGeocoding(location);
      }
    }
  }

  void _onLocationSelected(LatLng location) {
    if (mounted) {
      setState(() {
        _selectedLocation = location;
      });
      // Trigger reverse geocoding with debounce
      _performReverseGeocoding(location);
    }
  }

  Future<void> _performReverseGeocoding(LatLng location) async {
    // Cancel previous timer
    _geocodingTimer?.cancel();

    // Debounce geocoding to avoid too many API calls
    _geocodingTimer = Timer(const Duration(milliseconds: 500), () async {
      if (!mounted) return;

      // Only set isGeocoding to true if we don't have a result yet
      // This way we keep showing the previous result while geocoding new location
      if (_geocodingResult == null) {
        setState(() {
          _isGeocoding = true;
        });
      }

      try {
        final geocodingService = sl<GeocodingService>();
        final result = await geocodingService.reverseGeocode(
          latitude: location.latitude,
          longitude: location.longitude,
        );

        if (mounted) {
          setState(() {
            _geocodingResult = result;
            _isGeocoding = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            // Only clear result if we don't have one, otherwise keep previous
            // if (_geocodingResult == null) {
            //   _geocodingResult = null;
            // }
            _isGeocoding = false;
          });
        }
      }
    });
  }

  Future<void> _confirmLocation() async {
    if (_selectedLocation == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Reverse geocode to get address details
      final geocodingService = sl<GeocodingService>();
      final geocodedResult = await geocodingService.reverseGeocode(
        latitude: _selectedLocation!.latitude,
        longitude: _selectedLocation!.longitude,
      );

      if (!geocodedResult.hasAddress) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('ไม่สามารถแปลงพิกัดเป็นที่อยู่ได้')),
          );
        }
        return;
      }

      // If called from form page, just return the location
      if (widget.returnLocation) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          // Return location to form page
          context.pop(_selectedLocation);
        }
        return;
      }

      // Otherwise, save as current location address (for home_stores_page flow)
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

      // Create CurrentLocationAddress
      final currentLocationAddress = CurrentLocationAddress(
        latitude: _selectedLocation!.latitude,
        longitude: _selectedLocation!.longitude,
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

      // Save to local datasource
      final addressLocalDataSource = sl<AddressLocalDataSource>();
      await addressLocalDataSource.saveCurrentLocationAddress(
        currentLocationAddress,
      );

      // Invalidate currentAddressProvider to refresh
      ref.invalidate(currentAddressProvider);

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        // Pop twice to go back to home_stores_page
        context.pop();
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('เกิดข้อผิดพลาด: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _isLoading = true;
    });

    await ref.read(locationControllerProvider.notifier).getCurrentLocation();

    // Wait for state to update
    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;

    final locationState = ref.read(locationControllerProvider);
    final locationData = locationState.valueOrNull;

    if (locationData?.currentPosition != null) {
      final position = locationData!.currentPosition!;
      final location = LatLng(position.latitude, position.longitude);
      if (mounted) {
        setState(() {
          _selectedLocation = location;
          _isLoading = false;
        });
        _onLocationSelected(location);
      }
    } else {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _searchAddress(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _searchResultAddresses = {};
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final locations = await locationFromAddress(query);
      if (mounted) {
        // Reverse geocode each location to get address
        final Map<Location, GeocodingResult> addresses = {};
        final geocodingService = sl<GeocodingService>();

        for (final location in locations) {
          try {
            final result = await geocodingService.reverseGeocode(
              latitude: location.latitude,
              longitude: location.longitude,
            );

            addresses[location] = result;
          } catch (e) {
            // If reverse geocoding fails, use empty result
            addresses[location] = const GeocodingResult();
          }
        }

        setState(() {
          _searchResults = locations;
          _searchResultAddresses = addresses;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _searchResults = [];
          _searchResultAddresses = {};
          _isSearching = false;
        });
      }
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });

    // Debounce search
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 500), () {
      _searchAddress(value);
    });
  }

  void _onSearchResultSelected(Location location) {
    final latLng = LatLng(location.latitude, location.longitude);
    setState(() {
      _selectedLocation = latLng;
      _searchResults = [];
      _searchResultAddresses = {};
      _searchQuery = '';
      _searchController.clear();
    });
    _onLocationSelected(latLng);
  }

  @override
  Widget build(BuildContext context) {
    final locationState = ref.watch(locationControllerProvider);

    // Get current location for map display
    LatLng? currentLocation;
    double? currentLocationAccuracy;
    final locationData = locationState.valueOrNull;
    if (locationData?.currentPosition != null) {
      final position = locationData!.currentPosition!;
      currentLocation = LatLng(position.latitude, position.longitude);
      currentLocationAccuracy = position.accuracy;
    }

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(bottom: 8, right: 8),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'ค้นหาที่อยู่...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _searchQuery = '';
                          _searchResults = [];
                          _searchResultAddresses = {};
                        });
                        _searchController.clear();
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Show map and bottom sheet only when search is not active
          if (_searchQuery.isEmpty)
            Column(
              children: [
                // Map section - expands to fill space above bottom sheet
                Expanded(
                  child: Stack(
                    children: [
                      if (_selectedLocation != null)
                        MapPickerWidget(
                          key: const ValueKey('map_picker'),
                          initialLocation: _selectedLocation,
                          onLocationSelected: _onLocationSelected,
                          showCurrentLocationButton: true,
                          onCurrentLocationRequested: _useCurrentLocation,
                          currentLocation: currentLocation,
                          currentLocationAccuracy: currentLocationAccuracy,
                        )
                      else
                        const Center(child: CircularProgressIndicator()),
                      // Loading overlay
                      if (_isLoading)
                        Container(
                          color: Colors.black54,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                    ],
                  ),
                ),
                // Bottom sheet - part of layout, not overlay
                LocationInfoBottomSheetWidget(
                  selectedLocation: _selectedLocation,
                  geocodingResult: _geocodingResult,
                  isGeocoding: _isGeocoding,
                  isLoading: _isLoading,
                  onConfirm: _confirmLocation,
                ),
              ],
            ),
          // Search results - full screen background when search is active
          if (_searchQuery.isNotEmpty)
            Positioned.fill(
              child: Container(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: SafeArea(
                  child: _isSearching
                      ? const Center(child: CircularProgressIndicator())
                      : _searchResults.isEmpty
                      ? Center(
                          child: Text(
                            'ไม่พบผลลัพธ์',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          itemCount: _searchResults.length,
                          itemBuilder: (context, index) {
                            final location = _searchResults[index];
                            final geocodingResult =
                                _searchResultAddresses[location];
                            final address =
                                geocodingResult != null &&
                                    geocodingResult.hasAddress
                                ? [
                                        geocodingResult.addressLine1,
                                        geocodingResult.subDistrict,
                                        geocodingResult.district,
                                        geocodingResult.province,
                                        geocodingResult.zipCode,
                                        geocodingResult.country,
                                      ]
                                      .where((e) => e != null && e.isNotEmpty)
                                      .join(', ')
                                : '${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}';
                            return ListTile(
                              leading: const Icon(Icons.location_on),
                              title: Text(
                                address,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () => _onSearchResultSelected(location),
                            );
                          },
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
