import 'package:flutter/rendering.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/address/domain/entities/address.dart';
import 'package:mobile_app/features/address/domain/repositories/address_repository.dart';
import 'package:mobile_app/features/address/domain/types/address_label_type.dart';
import 'package:mobile_app/features/address/domain/usecase/create_address_usecase.dart';
import 'package:mobile_app/features/address/domain/usecase/delete_address_usecase.dart';
import 'package:mobile_app/features/address/domain/usecase/find_address_pagination_usecase.dart';
import 'package:mobile_app/features/address/domain/usecase/update_address_usecase.dart';
import 'package:mobile_app/features/address/presentation/state/address_page_list_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'address_controller.g.dart';

@riverpod
class AddressController extends _$AddressController {
  @override
  AsyncValue<AddressPageListState> build() {
    return const AsyncValue.data(AddressPageListState());
  }

  Future<void> getAddresses({
    required int offset,
    required int size,
    String? search,
    String? sortBy,
    String? sortType,
  }) async {
    state = const AsyncValue.loading();

    try {
      final result =
          await FindAddressPaginationUseCase(sl<AddressRepository>())(
            offset: offset,
            size: size,
            search: search,
            sortBy: sortBy,
            sortType: sortType,
          );

      state = result.when(
        success: (PagedResult<Address> pagingResult) => AsyncValue.data(
          AddressPageListState(
            addresses: pagingResult.items,
            pageSize: pagingResult.pageSize,
            currentPage: pagingResult.page,
            hasMore: pagingResult.hasNextPage,
            isLoadingMore: false,
            search: (search ?? ''),
            sortBy: (sortBy ?? 'address_id'),
            sortType: (sortType ?? 'desc'),
          ),
        ),
        error: (failure) =>
            AsyncValue.error(failure.message, StackTrace.current),
      );
    } catch (error, stackTrace) {
      debugPrint('Error getting addresses: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> loadMoreAddresses() async {
    final current = state.valueOrNull;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        current.pageSize <= 0)
      return;

    state = AsyncValue.data(current.copyWith(isLoadingMore: true));

    try {
      final nextPage = current.currentPage + 1;
      final nextOffset = (nextPage - 1) * current.pageSize;
      final result =
          await FindAddressPaginationUseCase(sl<AddressRepository>())(
            offset: nextOffset,
            size: current.pageSize,
            search: current.search,
            sortBy: current.sortBy,
            sortType: current.sortType,
          );

      result.when(
        success: (pagingResult) {
          state = AsyncValue.data(
            current.copyWith(
              addresses: [...current.addresses, ...pagingResult.items],
              currentPage: pagingResult.page,
              hasMore: pagingResult.hasNextPage,
              isLoadingMore: false,
            ),
          );
        },
        error: (_) {
          state = AsyncValue.data(current.copyWith(isLoadingMore: false));
        },
      );
    } catch (error, _) {
      debugPrint('Error load more addresses: $error');
      state = AsyncValue.data(current.copyWith(isLoadingMore: false));
    }
  }

  Future<bool> createAddress({
    required String contactName,
    required String contactPhoneNumber,
    required String addressName,
    required String addressLine1,
    String? addressLine2,
    required String subDistrict,
    required String district,
    required String province,
    required String zipCode,
    required double latitude,
    required double longitude,
    AddressLabelType? label,
    String? note,
  }) async {
    try {
      final result = await CreateAddressUseCase(sl<AddressRepository>())(
        contactName: contactName,
        contactPhoneNumber: contactPhoneNumber,
        addressName: addressName,
        addressLine1: addressLine1,
        addressLine2: addressLine2,
        subDistrict: subDistrict,
        district: district,
        province: province,
        zipCode: zipCode,
        latitude: latitude,
        longitude: longitude,
        label: label,
        note: note,
      );

      return result.when(
        success: (_) {
          // Refresh the address list after creating
          return true;
        },
        error: (failure) {
          debugPrint('Error creating address: ${failure.message}');
          return false;
        },
      );
    } catch (error, _) {
      debugPrint('Error creating address: $error');
      return false;
    }
  }

  Future<bool> updateAddress({
    required int addressId,
    required String contactName,
    required String contactPhoneNumber,
    required String addressName,
    required String addressLine1,
    String? addressLine2,
    required String subDistrict,
    required String district,
    required String province,
    required String zipCode,
    required double latitude,
    required double longitude,
    AddressLabelType? label,
    String? note,
  }) async {
    try {
      final result = await UpdateAddressUseCase(sl<AddressRepository>())(
        addressId: addressId,
        contactName: contactName,
        contactPhoneNumber: contactPhoneNumber,
        addressName: addressName,
        addressLine1: addressLine1,
        addressLine2: addressLine2,
        subDistrict: subDistrict,
        district: district,
        province: province,
        zipCode: zipCode,
        latitude: latitude,
        longitude: longitude,
        label: label,
        note: note,
      );

      return result.when(
        success: (_) {
          // Update the address in the list
          final currentState =
              state.valueOrNull ?? const AddressPageListState();
          final currentAddresses = currentState.addresses;
          final index = currentAddresses.indexWhere(
            (a) => a.addressId == addressId,
          );
          if (index != -1) {
            final updatedAddresses = List<Address>.from(currentAddresses);
            updatedAddresses[index] = Address(
              addressId: addressId,
              contactName: contactName,
              contactPhoneNumber: contactPhoneNumber,
              addressName: addressName,
              addressLine1: addressLine1,
              addressLine2: addressLine2,
              subDistrict: subDistrict,
              district: district,
              province: province,
              zipCode: zipCode,
              latitude: latitude,
              longitude: longitude,
              label: label,
              note: note,
            );
            state = AsyncValue.data(
              currentState.copyWith(addresses: updatedAddresses),
            );
          }
          return true;
        },
        error: (failure) {
          debugPrint('Error updating address: ${failure.message}');
          return false;
        },
      );
    } catch (error, _) {
      debugPrint('Error updating address: $error');
      return false;
    }
  }

  Future<bool> deleteAddress({required int addressId}) async {
    // Optimistic update: remove address from list immediately
    final currentState = state.valueOrNull ?? const AddressPageListState();
    final currentAddresses = currentState.addresses;
    final updatedAddresses = currentAddresses
        .where((a) => a.addressId != addressId)
        .toList();
    state = AsyncValue.data(currentState.copyWith(addresses: updatedAddresses));

    try {
      final result = await DeleteAddressUseCase(sl<AddressRepository>())(
        addressId: addressId,
      );

      return result.when(
        success: (_) {
          // Address already removed from list in optimistic update
          return true;
        },
        error: (failure) {
          // Revert optimistic update on error
          state = AsyncValue.data(
            currentState.copyWith(addresses: currentAddresses),
          );
          debugPrint('Error deleting address: ${failure.message}');
          return false;
        },
      );
    } catch (error, _) {
      // Revert optimistic update on error
      state = AsyncValue.data(
        currentState.copyWith(addresses: currentAddresses),
      );
      debugPrint('Error deleting address: $error');
      return false;
    }
  }
}
