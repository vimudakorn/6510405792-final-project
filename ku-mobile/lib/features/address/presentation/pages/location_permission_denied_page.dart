import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/providers/location_permission_provider.dart'
    show LocationPermissionState, locationPermissionStateProvider;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../controllers/location_controller.dart';

class LocationPermissionDeniedPage extends ConsumerStatefulWidget {
  const LocationPermissionDeniedPage({super.key});

  @override
  ConsumerState<LocationPermissionDeniedPage> createState() =>
      _LocationPermissionDeniedPageState();
}

class _LocationPermissionDeniedPageState
    extends ConsumerState<LocationPermissionDeniedPage> {
  bool _isChecking = false;

  Future<void> _openAppSettings() async {
    try {
      await openAppSettings();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ไม่สามารถเปิดการตั้งค่าได้: ${e.toString()}'),
          ),
        );
      }
    }
  }

  Future<void> _checkPermissionAgain() async {
    setState(() {
      _isChecking = true;
    });

    try {
      // Invalidate location permission provider to re-check permission
      ref.invalidate(locationPermissionStateProvider);

      // Wait a bit for the provider to update
      await Future.delayed(const Duration(milliseconds: 500));

      // Check the updated permission state
      final permissionStateAsync = await ref.read(
        locationPermissionStateProvider.future,
      );

      if (permissionStateAsync == LocationPermissionState.granted) {
        // Permission granted, re-initialize location
        if (mounted) {
          await ref
              .read(locationControllerProvider.notifier)
              .initializeLocation();

          // Router will automatically redirect to home page
        }
      } else if (permissionStateAsync == LocationPermissionState.waiting) {
        // Still waiting, show message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('กรุณาอนุญาตการเข้าถึงตำแหน่ง'),
            ),
          );
        }
      } else {
        // Still denied, show message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('กรุณาอนุญาตการเข้าถึงตำแหน่งในการตั้งค่า'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('เกิดข้อผิดพลาด: ${e.toString()}'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'การเข้าถึงตำแหน่ง',
          style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_outlined, size: 28),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Icon(
                Icons.location_off,
                size: 80,
                color: AppColors.error,
              ),
              const SizedBox(height: 32),

              // Title
              Text(
                'ต้องการการเข้าถึงตำแหน่ง',
                style: AppText.h3(context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Description
              Text(
                'แอปพลิเคชันต้องการเข้าถึงตำแหน่งของคุณเพื่อ:\n'
                '• ค้นหาที่อยู่ใกล้เคียง\n'
                '• แสดงร้านค้าในพื้นที่ของคุณ\n'
                '• ให้บริการจัดส่งที่ถูกต้อง',
                style: AppText.bodyLarge(context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),

              // Open Settings Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _openAppSettings,
                  child: Text(
                    'เปิดการตั้งค่า',
                    style: AppText.button(),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Try Again Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _isChecking ? null : _checkPermissionAgain,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: _isChecking
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          'ลองอีกครั้ง',
                          style: AppText.button(AppColors.primary),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

