import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/features/store/data/models/request/store_open_time_api.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';
import 'package:mobile_app/features/store/domain/types/store_status.dart';

class StoreUpdateRequest {
  const StoreUpdateRequest({
    required this.storeType,
    required this.storeStatus,
    required this.storeName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phoneNumber,
    this.storeCategoryIds,
    this.openTimes,
  });

  final StoreType storeType;
  final StoreStatus storeStatus;
  final String storeName;
  final String address;
  final double latitude;
  final double longitude;
  final String phoneNumber;
  final List<int>? storeCategoryIds;
  final List<OpenTime>? openTimes;

  Map<String, dynamic> toJson() {
    return {
      'store_type': storeType.value,
      'store_status': storeStatus.value,
      'store_name': storeName,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'phone_number': phoneNumber,
      if (storeCategoryIds != null) 'store_category_id': storeCategoryIds,
      if (openTimes != null)
        'open_times': openTimes!
            .map(
              (openTime) => {
                'day_of_week': openTime.dayOfWeek,
                if (openTime.openTime != null)
                  'open_time': normalizeStoreOpenTimeForApi(openTime.openTime),
                if (openTime.closeTime != null)
                  'close_time': normalizeStoreOpenTimeForApi(
                    openTime.closeTime,
                  ),
              },
            )
            .toList(),
    };
  }
}
