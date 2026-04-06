import 'package:flutter/material.dart';
import 'package:mobile_app/core/theme/app_text.dart';

class NoteSectionWidget extends StatelessWidget {
  final TextEditingController controller;

  const NoteSectionWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ระบุโน้ตถึงไรเดอร์',
          style: AppText.h6(context).copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'ตัวอย่าง บ้านสีขาว หลังคาสีเขียว',
            border: OutlineInputBorder(),
            floatingLabelBehavior: FloatingLabelBehavior.never,
          ),
          maxLines: 3,
        ),
      ],
    );
  }
}

