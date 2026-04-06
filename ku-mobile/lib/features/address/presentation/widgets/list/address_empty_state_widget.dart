import 'package:flutter/material.dart';

class AddressEmptyStateWidget extends StatelessWidget {
  const AddressEmptyStateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Expanded(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'ยังไม่มีที่อยู่\nกรุณาเพิ่มที่อยู่ใหม่',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}

