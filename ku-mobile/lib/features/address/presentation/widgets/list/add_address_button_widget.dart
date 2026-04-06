import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/features/address/domain/entities/address.dart';
import 'package:mobile_app/features/address/presentation/controllers/address_controller.dart';

class AddAddressButtonWidget extends ConsumerWidget {
  const AddAddressButtonWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ElevatedButton.icon(
        onPressed: () async {
          final savedAddress = await context.push<Address>('/address/form');
          if (savedAddress == null) return;

          await ref.read(addressControllerProvider.notifier).getAddresses(
                offset: 0,
                size: 10,
                search: '',
                sortBy: 'address_id',
                sortType: 'desc',
              );
        },
        icon: const Icon(
          Iconsax.add_circle_copy,
          color: AppColors.primaryTextLight,
        ),
        label: const Text(
          'เพิ่มที่อยู่จัดส่งใหม่',
          style: TextStyle(color: AppColors.primaryTextLight),
        ),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 48),
          backgroundColor: Colors.grey.shade300,
          foregroundColor: AppColors.primaryTextLight,
        ),
      ),
    );
  }
}

