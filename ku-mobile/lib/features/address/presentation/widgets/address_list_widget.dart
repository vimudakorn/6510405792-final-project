import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/providers/address_provider.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/features/address/data/datasources/address_local_datasource.dart';
import 'package:mobile_app/features/address/domain/entities/current_location_address.dart';
import 'package:mobile_app/features/address/domain/types/address_label_type.dart';
import 'package:mobile_app/features/address/presentation/controllers/address_controller.dart';
import 'package:mobile_app/features/address/presentation/widgets/list/add_address_button_widget.dart';
import 'package:mobile_app/features/address/presentation/widgets/list/address_empty_state_widget.dart';
import 'package:mobile_app/features/address/presentation/widgets/list/address_item_card_widget.dart';

class AddressListWidget extends ConsumerWidget {
  final Widget? mapPickerButton;
  final bool shouldUpdateCurrentLocation;

  const AddressListWidget({
    super.key,
    this.mapPickerButton,
    this.shouldUpdateCurrentLocation = true,
  });

  IconData _getAddressTypeIcon(AddressLabelType? labelType) {
    switch (labelType) {
      case AddressLabelType.home:
        return Iconsax.home_2_copy;
      case AddressLabelType.work:
        return Iconsax.briefcase_copy;
      case AddressLabelType.other:
        return Iconsax.location_copy;
      case null:
        return Iconsax.location_copy;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addressState = ref.watch(addressControllerProvider);
    // Store shouldUpdateCurrentLocation in closure variable
    final shouldUpdate = shouldUpdateCurrentLocation;
    const loadMoreThreshold = 200.0;

    return addressState.when(
      data: (state) {
        final addresses = state.addresses;
        if (addresses.isEmpty) {
          return const Column(
            children: [AddressEmptyStateWidget(), AddAddressButtonWidget()],
          );
        }

        return Column(
          children: [
            if (mapPickerButton != null) ...[
              mapPickerButton!,
              Container(
                width: double.infinity,
                height: 8.0,
                color: Colors.grey.shade200,
              ),
            ],
            Expanded(
              child: Column(
                children: [
                  // Header with title and view all button
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 0.0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ที่อยู่ของฉัน',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.normal),
                        ),
                        TextButton(
                          onPressed: () {
                            // TODO: Navigate to view all addresses
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'ดูทั้งหมด',
                                style: TextStyle(color: AppColors.primary),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.chevron_right_outlined,
                                size: 16,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        final metrics = notification.metrics;
                        if (metrics.pixels >=
                            metrics.maxScrollExtent - loadMoreThreshold) {
                          ref
                              .read(addressControllerProvider.notifier)
                              .loadMoreAddresses();
                        }
                        return false;
                      },
                      child: ListView.builder(
                        physics: const ClampingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 0.0,
                        ),
                        itemCount: addresses.length + 1 + (state.isLoadingMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          final addButtonIndex =
                              addresses.length + (state.isLoadingMore ? 1 : 0);

                          // Add button as last item
                          if (index == addButtonIndex) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 18.0),
                              child: AddAddressButtonWidget(),
                            );
                          }

                          // Bottom loader
                          if (index == addresses.length) {
                            return state.isLoadingMore
                                ? const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                : const SizedBox.shrink();
                          }

                          // Show address item
                          final address = addresses[index];
                          return AddressItemCardWidget(
                            address: address,
                            getAddressTypeIcon: _getAddressTypeIcon,
                            onAddressSelected: () async {
                              try {
                                // Only update current location if shouldUpdateCurrentLocation is true
                                if (shouldUpdate) {
                                  // Create CurrentLocationAddress from selected address
                                  final currentLocationAddress =
                                      CurrentLocationAddress.fromAddress(
                                        address,
                                      );

                                  // Save to local datasource
                                  final addressLocalDataSource =
                                      sl<AddressLocalDataSource>();
                                  await addressLocalDataSource
                                      .saveCurrentLocationAddress(
                                        currentLocationAddress,
                                      );

                                  // Invalidate currentAddressProvider to refresh
                                  ref.invalidate(currentAddressProvider);
                                }

                                // Pop with address as result
                                if (context.mounted) {
                                  context.pop(address);
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'เกิดข้อผิดพลาด: ${e.toString()}',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'เกิดข้อผิดพลาด: $error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref
                      .read(addressControllerProvider.notifier)
                      .getAddresses(
                        offset: 0,
                        size: 10,
                        search: '',
                        sortBy: 'address_id',
                        sortType: 'desc',
                      );
                },
                child: const Text('ลองอีกครั้ง'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
