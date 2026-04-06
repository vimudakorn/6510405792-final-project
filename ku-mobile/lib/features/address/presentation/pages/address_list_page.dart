import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/address/presentation/controllers/address_controller.dart';
import 'package:mobile_app/features/address/presentation/widgets/address_list_widget.dart';
import 'package:mobile_app/features/address/presentation/widgets/list/map_picker_button_widget.dart';

class AddressListPage extends ConsumerStatefulWidget {
  final bool shouldUpdateCurrentLocation;

  const AddressListPage({super.key, this.shouldUpdateCurrentLocation = true});

  @override
  ConsumerState<AddressListPage> createState() => _AddressListPageState();
}

class _AddressListPageState extends ConsumerState<AddressListPage> {
  @override
  void initState() {
    super.initState();
    // Fetch addresses when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(addressControllerProvider.notifier)
          .getAddresses(
            offset: 0,
            size: 10,
            search: '',
            sortBy: 'address_id',
            sortType: 'desc',
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_outlined, size: 28),
          onPressed: () {
            context.pop();
          },
        ),
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'เลือกที่อยู่',
            style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: AddressListWidget(
        mapPickerButton: const MapPickerButtonWidget(),
        shouldUpdateCurrentLocation: widget.shouldUpdateCurrentLocation,
      ),
    );
  }
}
