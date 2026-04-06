import 'package:flutter/material.dart';
import 'package:mobile_app/core/theme/app_text.dart';

class AddressNameSectionWidget extends StatelessWidget {
  final TextEditingController controller;

  const AddressNameSectionWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'ชื่อของที่อยู่ ',
                style: AppText.h6(context).copyWith(fontWeight: FontWeight.bold),
              ),
              TextSpan(
                text: '*',
                style: AppText.h6(context).copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'เช่น บ้าน, ที่ทำงาน, โรงเรียน',
            border: OutlineInputBorder(),
            floatingLabelBehavior: FloatingLabelBehavior.never,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'กรุณากรอกชื่อของที่อยู่';
            }
            return null;
          },
        ),
      ],
    );
  }
}

