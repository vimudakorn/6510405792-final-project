import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/features/store/data/models/request/store_open_time_api.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';

part 'store_create_request.freezed.dart';

@freezed
class StoreCreateRequest with _$StoreCreateRequest {
  const factory StoreCreateRequest({
    required String name,
    String? description,
    required String phoneNumber,
    required String address,
    required double latitude,
    required double longitude,
    required StoreType storeType,
    List<int>? storeCategories,
    List<OpenTime>? openTimes,
  }) = _StoreCreateRequest;

  const StoreCreateRequest._();

  Map<String, dynamic> toJson() {
    return {
      'store_name': name,
      'store_description': description ?? '',
      'phone_number': phoneNumber,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'store_type': storeType.value,
      if (storeCategories != null) 'store_categories': storeCategories,
      if (openTimes != null)
        'open_times': openTimes!
            .map(
              (e) => {
                'day_of_week': e.dayOfWeek,
                if (e.openTime != null)
                  'open_time': normalizeStoreOpenTimeForApi(e.openTime),
                if (e.closeTime != null)
                  'close_time': normalizeStoreOpenTimeForApi(e.closeTime),
              },
            )
            .toList(),
    };
  }
}

