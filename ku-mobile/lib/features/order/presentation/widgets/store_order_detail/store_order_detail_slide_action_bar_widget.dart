import 'package:flutter/material.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/widget/slide_confirm_bar_widget.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';

/// Bottom bar: slide to trigger, then confirm/cancel via overlay.
/// Computes label, confirmTitle, confirmMessage and next status from order.
class StoreOrderDetailSlideActionBarWidget extends StatelessWidget {
  const StoreOrderDetailSlideActionBarWidget({
    super.key,
    required this.order,
    required this.onConfirm,
  });

  final Order order;
  final ValueChanged<OrderStatus> onConfirm;

  @override
  Widget build(BuildContext context) {
    final orderStatus = order.status;
    final orderType = order.orderType;
    final String label;
    final String confirmTitle;
    final String confirmMessage;
    final OrderStatus nextStatus;
    switch (orderStatus) {
      case OrderStatus.pending:
        label = 'ยืนยันรับออเดอร์';
        confirmTitle = 'ยืนยันการรับคำสั่งซื้อ?';
        confirmMessage =
            'กรุณากดยืนยันเมื่อร้านค้ารับคำสั่งซื้อนี้และพร้อมเริ่มจัดเตรียมอาหารให้ลูกค้าแล้ว';
        nextStatus = orderType == TransportType.pickup
            ? OrderStatus.preparing
            : OrderStatus.finding;
        break;
      case OrderStatus.preparing:
        label = 'อาหารพร้อมแล้ว';
        confirmTitle = 'ยืนยันอาหารพร้อมแล้ว?';
        confirmMessage = orderType == TransportType.delivery
            ? 'กรุณากดยืนยันเมื่ออาหารในคำสั่งซื้อนี้จัดเตรียมครบและพร้อมสำหรับให้ไรเดอร์มารับไปส่งลูกค้าแล้ว'
            : 'กรุณากดยืนยันเมื่ออาหารในคำสั่งซื้อนี้จัดเตรียมครบและพร้อมสำหรับให้ลูกค้ามารับที่ร้านแล้ว';
        nextStatus = OrderStatus.pickingUp;
        break;
      default:
        label = '';
        confirmTitle = 'ยืนยันการเปลี่ยนสถานะ';
        confirmMessage = label;
        nextStatus = orderStatus;
    }
    return SlideConfirmBarWidget(
      label: label,
      confirmTitle: confirmTitle,
      confirmMessage: confirmMessage,
      onConfirm: () async => onConfirm(nextStatus),
    );
  }
}
