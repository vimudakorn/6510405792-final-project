import 'package:mobile_app/core/types/transport_type.dart';

/// Path to store menu list with [orderType] query for [StoreRoutes].
String storeMenuListLocation(int storeId, TransportType orderType) =>
    '/store/$storeId?orderType=${orderType.value}';
