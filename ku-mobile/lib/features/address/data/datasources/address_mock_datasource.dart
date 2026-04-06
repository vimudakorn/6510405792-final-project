import 'dart:async';
import 'package:mobile_app/core/models/pagination_base.dart';
import 'package:mobile_app/core/models/response_header.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/address/data/datasources/address_datasource.dart';
import 'package:mobile_app/features/address/data/models/request/address_create_request.dart';
import 'package:mobile_app/features/address/data/models/request/address_update_request.dart';
import 'package:mobile_app/features/address/data/models/response/address_response.dart';
import 'package:mobile_app/features/address/domain/types/address_label_type.dart';

/// Mock implementation of AddressDatasource for testing and development
class AddressMockDatasource implements AddressDatasource {
  // Simulate network delay
  final Duration _delay = const Duration(milliseconds: 800);

  // Mock address data storage
  final List<AddressResponse> _mockAddresses = [];

  // Initialize with some mock data
  AddressMockDatasource() {
    _mockAddresses.addAll(_generateMockAddresses());
  }

  // Generate mock addresses
  List<AddressResponse> _generateMockAddresses() {
    return [
      AddressResponse(
        addressId: 1,
        contactName: 'สมชาย ใจดี',
        contactPhoneNumber: '0812345678',
        addressName: 'บ้าน',
        addressLine1: '123 ถนนพหลโยธิน',
        addressLine2: 'อาคาร ABC ชั้น 5',
        subDistrict: 'จตุจักร',
        district: 'จตุจักร',
        province: 'กรุงเทพมหานคร',
        zipCode: '10900',
        latitude: 13.7563,
        longitude: 100.5018,
        label: AddressLabelType.home,
        note: 'กรุณาโทรก่อนส่ง',
      ),
      AddressResponse(
        addressId: 2,
        contactName: 'สมหญิง รักงาน',
        contactPhoneNumber: '0823456789',
        addressName: 'ที่ทำงาน',
        addressLine1: '456 ถนนสุขุมวิท',
        addressLine2: null,
        subDistrict: 'คลองตัน',
        district: 'วัฒนา',
        province: 'กรุงเทพมหานคร',
        zipCode: '10110',
        latitude: 13.7307,
        longitude: 100.5413,
        label: AddressLabelType.work,
        note: null,
      ),
      AddressResponse(
        addressId: 3,
        contactName: 'วิชัย เรียนดี',
        contactPhoneNumber: '0834567890',
        addressName: 'หอพัก',
        addressLine1: '789 ถนนรัชดาภิเษก',
        addressLine2: 'หอพัก XYZ ห้อง 301',
        subDistrict: 'ห้วยขวาง',
        district: 'ห้วยขวาง',
        province: 'กรุงเทพมหานคร',
        zipCode: '10310',
        latitude: 13.7784,
        longitude: 100.5742,
        label: AddressLabelType.other,
        note: 'ส่งที่ล็อบบี้',
      ),
    ];
  }

  @override
  Future<ResponseVo<void>> createAddress({
    required AddressCreateRequest request,
  }) async {
    await Future.delayed(_delay);

    // Simulate creating a new address
    final newAddress = AddressResponse(
      addressId: _mockAddresses.length + 1,
      contactName: request.contactName,
      contactPhoneNumber: request.contactPhoneNumber,
      addressName: request.addressName,
      addressLine1: request.addressLine1,
      addressLine2: request.addressLine2,
      subDistrict: request.subDistrict,
      district: request.district,
      province: request.province,
      zipCode: request.zipCode,
      latitude: request.latitude,
      longitude: request.longitude,
      label: request.label,
      note: request.note,
    );

    _mockAddresses.add(newAddress);

    return ResponseVo(
      header: ResponseHeader(
        statusCode: 201,
        message: 'Address created successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponseVo<void>> updateAddress({
    required int addressId,
    required AddressUpdateRequest request,
  }) async {
    await Future.delayed(_delay);

    // Find and update the address
    final index = _mockAddresses.indexWhere((a) => a.addressId == addressId);
    if (index == -1) {
      return ResponseVo(
        header: ResponseHeader(
          statusCode: 404,
          message: 'Address not found',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    _mockAddresses[index] = AddressResponse(
      addressId: addressId,
      contactName: request.contactName,
      contactPhoneNumber: request.contactPhoneNumber,
      addressName: request.addressName,
      addressLine1: request.addressLine1,
      addressLine2: request.addressLine2,
      subDistrict: request.subDistrict,
      district: request.district,
      province: request.province,
      zipCode: request.zipCode,
      latitude: request.latitude,
      longitude: request.longitude,
      label: request.label,
      note: request.note,
    );

    return ResponseVo(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Address updated successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponsePaging<AddressResponse>> findAddressPagination({
    required int offset,
    required int size,
    String? search,
    String? sortBy,
    String? sortType,
  }) async {
    await Future.delayed(_delay);

    // Filter by search query if provided
    var filteredAddresses = _mockAddresses;
    if (search != null && search.isNotEmpty) {
      final searchLower = search.toLowerCase();
      filteredAddresses = _mockAddresses.where((address) {
        return address.addressLine1.toLowerCase().contains(searchLower) ||
            address.subDistrict.toLowerCase().contains(searchLower) ||
            address.district.toLowerCase().contains(searchLower) ||
            address.province.toLowerCase().contains(searchLower) ||
            (address.label?.displayName.toLowerCase().contains(searchLower) ??
                false);
      }).toList();
    }

    // Sort if provided
    if (sortBy != null && sortBy.isNotEmpty) {
      filteredAddresses = List<AddressResponse>.from(filteredAddresses);
      filteredAddresses.sort((a, b) {
        int comparison = 0;
        switch (sortBy) {
          case 'label':
            final aLabel = a.label?.value ?? '';
            final bLabel = b.label?.value ?? '';
            comparison = aLabel.compareTo(bLabel);
            break;
          case 'province':
            comparison = a.province.compareTo(b.province);
            break;
          case 'district':
            comparison = a.district.compareTo(b.district);
            break;
          default:
            comparison = a.addressId.compareTo(b.addressId);
        }
        return sortType == 'desc' ? -comparison : comparison;
      });
    }

    // Apply pagination
    final totalRows = filteredAddresses.length;
    final startIndex = offset;
    final endIndex = (offset + size).clamp(0, filteredAddresses.length);
    final paginatedAddresses = filteredAddresses.sublist(
      startIndex.clamp(0, filteredAddresses.length),
      endIndex,
    );

    // Calculate pagination info
    final totalPages = (totalRows / size).ceil();
    final currentPage = (offset / size).floor() + 1;

    return ResponsePaging(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Success',
        timestamp: DateTime.now(),
      ),
      data: paginatedAddresses,
      pagination: PaginationBase(
        page: currentPage,
        pageSize: size,
        totalPage: totalPages,
        totalRow: totalRows,
      ),
    );
  }

  @override
  Future<ResponseVo<void>> deleteAddress({required int addressId}) async {
    await Future.delayed(_delay);

    final index = _mockAddresses.indexWhere((a) => a.addressId == addressId);
    if (index == -1) {
      return ResponseVo(
        header: ResponseHeader(
          statusCode: 404,
          message: 'Address not found',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    _mockAddresses.removeAt(index);

    return ResponseVo(
      header: ResponseHeader(
        statusCode: 204,
        message: 'Address deleted successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }
}
