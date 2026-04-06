import 'dart:convert';
import 'response_header.dart';
import 'response_vo.dart';
import 'response_list.dart';
import 'response_lov.dart';
import 'response_paging.dart';
import 'lov_base.dart';
import 'pagination_base.dart';

/// Factory class for creating API response objects
class ApiResponseFactory {
  /// When the API returns a flat envelope (`statusCode`, `message`, `data` list at root)
  /// instead of `{ "header": { ... }, "data": [...] }`, reuse the root map as `header`
  /// so [createResponseList] can parse it.
  static Map<String, dynamic> withListResponseHeader(
    Map<String, dynamic> json,
  ) {
    if (json['header'] is Map<String, dynamic>) return json;
    if (json.containsKey('statusCode')) {
      return {...json, 'header': json};
    }
    return json;
  }

  /// Helper method to safely parse int from dynamic value
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return null;
  }

  /// Create ResponseHeader from JSON
  static ResponseHeader _createHeader(Map<String, dynamic> headerData) {
    return ResponseHeader.fromJson(headerData);
  }

  /// Create ResponseVo from JSON
  static ResponseVo<T> createResponseVo<T>(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final headerData = json['header'] as Map<String, dynamic>;
    final header = _createHeader(headerData);

    T? data;
    if (json['data'] != null && header.isSuccess) {
      final dataValue = json['data'];
      // Handle case where data is a Map (normal case)
      if (dataValue is Map<String, dynamic>) {
        data = fromJson(dataValue);
      }
      // Handle case where data is a String or other type (e.g., for void responses)
      // In this case, data remains null which is acceptable for void type
      // or we can skip parsing since we don't need the data
    }

    return ResponseVo<T>(header: header, data: data);
  }

  /// Create ResponseVo with list data from a key inside data (e.g. data.recommendations).
  static ResponseVo<List<T>> createResponseVoListFromKey<T>(
    Map<String, dynamic> json,
    String dataKey,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final header = _createHeader(json['header'] as Map<String, dynamic>);
    List<T>? data;
    if (json['data'] != null && header.isSuccess) {
      final dataObj = json['data'] as Map<String, dynamic>;
      final list = dataObj[dataKey] as List<dynamic>?;
      data = list
          ?.map((e) => fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return ResponseVo<List<T>>(header: header, data: data);
  }

  /// Create ResponseList from JSON
  static ResponseList<T> createResponseList<T>(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final headerData = json['header'] as Map<String, dynamic>;
    final header = _createHeader(headerData);

    List<T>? data;
    if (json['data'] != null && header.isSuccess) {
      final dataList = json['data'] as List<dynamic>;
      data = dataList
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return ResponseList<T>(header: header, data: data);
  }

  /// Create ResponseLov from JSON
  static ResponseLov createResponseLov(Map<String, dynamic> json) {
    final headerData = json['header'] as Map<String, dynamic>;
    final header = _createHeader(headerData);

    List<LovBase>? data;
    if (json['data'] != null && header.isSuccess) {
      final dataList = json['data'] as List<dynamic>;
      data = dataList.map((item) {
        final itemMap = item as Map<String, dynamic>;
        return LovBase(
          code: itemMap['code'] as String,
          name: itemMap['name'] as String,
        );
      }).toList();
    }

    return ResponseLov(header: header, data: data);
  }

  /// Create ResponsePaging from JSON
  static ResponsePaging<T> createResponsePaging<T>(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final headerData = json['header'] as Map<String, dynamic>;
    final header = _createHeader(headerData);

    List<T>? data;
    PaginationBase? pagination;

    if (json['data'] != null && header.isSuccess) {
      final dataList = json['data'] as List<dynamic>;
      data = dataList
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (json['pagination'] != null) {
      try {
        final paginationData = json['pagination'] as Map<String, dynamic>;
        // Support both field name formats
        final page =
            _parseInt(paginationData['page']) ??
            _parseInt(paginationData['current_page']) ??
            1;
        final pageSize =
            _parseInt(paginationData['pageSize']) ??
            _parseInt(paginationData['limit']) ??
            10;
        final totalRow =
            _parseInt(paginationData['totalRow']) ??
            _parseInt(paginationData['total_records']) ??
            0;
        final totalAll = _parseInt(paginationData['totalAll']);
        final totalPage =
            _parseInt(paginationData['totalPage']) ??
            _parseInt(paginationData['total_pages']) ??
            1;
        final sortField = paginationData['sortField'] as String?;
        final sortType = paginationData['sortType'] as String?;

        pagination = PaginationBase(
          page: page,
          pageSize: pageSize,
          totalRow: totalRow,
          totalAll: totalAll,
          totalPage: totalPage,
          sortField: sortField,
          sortType: sortType,
        );
      } catch (e) {
        // If pagination parsing fails, continue without pagination
        pagination = null;
      }
    }

    return ResponsePaging<T>(
      header: header,
      data: data,
      pagination: pagination,
    );
  }

  /// Parse response string to determine response type and create appropriate object
  static dynamic parseResponse(String responseString) {
    final json = jsonDecode(responseString) as Map<String, dynamic>;

    // Check if it has pagination - it's a ResponsePaging
    if (json.containsKey('pagination')) {
      return createResponsePaging<Map<String, dynamic>>(json, (item) => item);
    }

    // Check if data is a list
    if (json['data'] is List) {
      // Check if it's LOV data (contains code and name fields)
      final dataList = json['data'] as List<dynamic>;
      if (dataList.isNotEmpty &&
          dataList.first is Map<String, dynamic> &&
          (dataList.first as Map<String, dynamic>).containsKey('code') &&
          (dataList.first as Map<String, dynamic>).containsKey('name')) {
        return createResponseLov(json);
      }

      // Regular list response
      return createResponseList<Map<String, dynamic>>(json, (item) => item);
    }

    // Single object response
    return createResponseVo<Map<String, dynamic>>(json, (item) => item);
  }
}
