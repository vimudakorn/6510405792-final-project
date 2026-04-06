import 'package:flutter/material.dart';
import 'package:mobile_app/core/theme/app_text.dart';

class ContactInfoSectionWidget extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController phoneController;

  const ContactInfoSectionWidget({
    super.key,
    required this.nameController,
    required this.phoneController,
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
                text: 'ข้อมูลติดต่อ ',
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
          controller: nameController,
          decoration: const InputDecoration(
            hintText: 'ชื่อ',
            border: OutlineInputBorder(),
            floatingLabelBehavior: FloatingLabelBehavior.never,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'กรุณากรอกชื่อผู้ติดต่อ';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: phoneController,
          decoration: const InputDecoration(
            hintText: 'เบอร์โทรศัพท์',
            border: OutlineInputBorder(),
            floatingLabelBehavior: FloatingLabelBehavior.never,
          ),
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'กรุณากรอกเบอร์โทรศัพท์';
            }
            return null;
          },
        ),
      ],
    );
  }
}

