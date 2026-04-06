import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/core/utils/page_transitions.dart';
import 'package:mobile_app/features/address/domain/entities/address.dart';
import 'package:mobile_app/features/address/presentation/pages/address_form_page.dart';
import 'package:mobile_app/features/address/presentation/pages/address_list_page.dart';
import 'package:mobile_app/features/address/presentation/pages/address_map_picker_page.dart';
import 'package:mobile_app/features/address/presentation/pages/location_permission_denied_page.dart';

class MapPickerParams {
  final LatLng? initialLocation;
  final bool returnLocation;

  const MapPickerParams({this.initialLocation, this.returnLocation = false});
}

/// Address-related routes
class AddressRoutes {
  AddressRoutes._();

  static List<RouteBase> getRoutes() {
    return [
      GoRoute(
        path: '/address',
        pageBuilder: (context, state) {
          final extra = state.extra;
          bool shouldUpdateCurrentLocation = true;

          // Check if shouldUpdateCurrentLocation is provided in extra
          if (extra is Map) {
            shouldUpdateCurrentLocation =
                extra['shouldUpdateCurrentLocation'] as bool? ?? true;
          }

          return PageTransitions.createTransitionPage(
            context: context,
            state: state,
            child: AddressListPage(
              shouldUpdateCurrentLocation: shouldUpdateCurrentLocation,
            ),
            transitionType: PageTransitionType.slideRight,
            reverseTransitionDuration: const Duration(milliseconds: 300),
          );
        },
      ),
      GoRoute(
        path: '/address/form',
        pageBuilder: (context, state) {
          final extra = state.extra;
          Address? address;
          bool noteOnly = false;

          bool hideAddressName = false;

          int? cartId;

          // Handle different extra formats
          if (extra is Address) {
            address = extra;
          } else if (extra is Map) {
            address = extra['address'] as Address?;
            noteOnly = extra['noteOnly'] as bool? ?? false;
            hideAddressName = extra['hideAddressName'] as bool? ?? false;
            cartId = extra['cartId'] as int?;
          } else {
            address = extra as Address?;
          }

          // Also check query parameters
          final noteOnlyParam = state.uri.queryParameters['noteOnly'];
          if (noteOnlyParam != null) {
            noteOnly = noteOnlyParam.toLowerCase() == 'true';
          }
          final hideAddressNameParam =
              state.uri.queryParameters['hideAddressName'];
          if (hideAddressNameParam != null) {
            hideAddressName = hideAddressNameParam.toLowerCase() == 'true';
          }

          return PageTransitions.createTransitionPage(
            context: context,
            state: state,
            child: AddressFormPage(
              address: address,
              noteOnly: noteOnly,
              hideAddressName: hideAddressName,
              cartId: cartId,
            ),
            transitionType: PageTransitionType.slideRight,
            reverseTransitionDuration: const Duration(milliseconds: 300),
          );
        },
      ),
      GoRoute(
        path: '/address/map-picker',
        pageBuilder: (context, state) {
          // Support both old format (LatLng?) and new format (MapPickerParams)
          final extra = state.extra;
          LatLng? initialLocation;
          bool returnLocation = false;

          if (extra is MapPickerParams) {
            initialLocation = extra.initialLocation;
            returnLocation = extra.returnLocation;
          } else if (extra is LatLng) {
            initialLocation = extra;
          } else if (extra is Map) {
            initialLocation = extra['initialLocation'] as LatLng?;
            returnLocation = extra['returnLocation'] as bool? ?? false;
          }

          return PageTransitions.createTransitionPage(
            context: context,
            state: state,
            child: AddressMapPickerPage(
              initialLocation: initialLocation,
              returnLocation: returnLocation,
            ),
            transitionType: PageTransitionType.slideRight,
            reverseTransitionDuration: const Duration(milliseconds: 300),
          );
        },
      ),
      GoRoute(
        path: '/address/location-permission-denied',
        pageBuilder: (context, state) => PageTransitions.createTransitionPage(
          context: context,
          state: state,
          child: const LocationPermissionDeniedPage(),
          transitionType: PageTransitionType.slideRight,
          reverseTransitionDuration: const Duration(milliseconds: 300),
        ),
      ),
    ];
  }
}
