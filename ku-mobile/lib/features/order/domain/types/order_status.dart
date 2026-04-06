import 'package:flutter/material.dart';
import 'package:mobile_app/core/theme/app_colors.dart';

/// Order status enumeration
///
/// Represents the status of an order:
/// - [OrderStatus.pending]: Waiting for store confirmation
/// - [OrderStatus.finding]: Finding Rider
/// - [OrderStatus.preparing]: Preparing order
/// - [OrderStatus.pickingUp]: Ready for pickup
/// - [OrderStatus.delivering]: Delivering
/// - [OrderStatus.arrived]: Arrived
/// - [OrderStatus.completed]: Completed
/// - [OrderStatus.canceled]: Canceled
enum OrderStatus {
  /// Waiting for store confirmation
  pending('pending'),

  /// Finding Rider
  finding('finding'),

  /// Preparing order
  preparing('preparing'),

  /// Ready for pickup
  pickingUp('picking_up'),

  /// Delivering
  delivering('delivering'),

  /// Arrived
  arrived('arrived'),

  /// Completed
  completed('completed'),

  /// Canceled
  canceled('canceled');

  const OrderStatus(this.value);

  /// The string value of the order status (matches backend API)
  final String value;

  /// Creates an [OrderStatus] from a string value
  ///
  /// Returns `null` if the value is not a valid order status
  static OrderStatus? fromString(String? value) {
    if (value == null) return null;

    for (final status in OrderStatus.values) {
      if (status.value == value) {
        return status;
      }
    }
    return null;
  }

  /// Checks if the string value is a valid order status
  static bool isValid(String? value) {
    return fromString(value) != null;
  }

  /// Returns all valid order status string values
  static List<String> allValues() {
    return OrderStatus.values.map((e) => e.value).toList();
  }

  /// Returns the display text for this order status
  String get displayText {
    switch (this) {
      case OrderStatus.pending:
        return 'รอร้านค้ายืนยัน';
      case OrderStatus.finding:
        return 'กำลังค้นหาไรเดอร์';
      case OrderStatus.preparing:
        return 'กำลังเตรียมอาหาร';
      case OrderStatus.pickingUp:
        return 'ไรเดอร์กำลังไปรับ';
      case OrderStatus.delivering:
        return 'ไรเดอร์กำลังส่ง';
      case OrderStatus.arrived:
        return 'คนขับมาถึงแล้ว';
      case OrderStatus.completed:
        return 'เสร็จสิ้น';
      case OrderStatus.canceled:
        return 'คำสั่งซื้อถูกยกเลิก';
    }
  }

  /// Returns the display color for this order status
  Color get displayColor {
    switch (this) {
      case OrderStatus.pending:
        return AppColors.warning;
      case OrderStatus.finding:
      case OrderStatus.preparing:
      case OrderStatus.pickingUp:
      case OrderStatus.delivering:
        return AppColors.info;
      case OrderStatus.arrived:
      case OrderStatus.completed:
        return AppColors.success;
      case OrderStatus.canceled:
        return AppColors.error;
    }
  }

  /// Returns a short description for this order status (for store/customer view)
  String get statusDescription {
    switch (this) {
      case OrderStatus.pending:
        return 'รอการยืนยันจากร้านค้า';
      case OrderStatus.finding:
        return 'ระบบกำลังค้นหาไรเดอร์ให้คุณ';
      case OrderStatus.preparing:
        return 'ร้านค้ากำลังจัดเตรียมอาหาร';
      case OrderStatus.pickingUp:
        return 'ไรเดอร์กำลังเดินทางมารับอาหารที่ร้าน';
      case OrderStatus.delivering:
        return 'ไรเดอร์กำลังนำอาหารไปส่งคุณ';
      case OrderStatus.arrived:
        return 'ไรเดอร์ถึงจุดส่งมอบแล้ว';
      case OrderStatus.completed:
        return 'ส่งมอบคำสั่งซื้อเรียบร้อยแล้ว';
      case OrderStatus.canceled:
        return 'คำสั่งซื้อนี้ถูกยกเลิกแล้ว';
    }
  }
}
