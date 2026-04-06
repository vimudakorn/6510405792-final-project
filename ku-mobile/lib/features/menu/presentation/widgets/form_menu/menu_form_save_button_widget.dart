import 'package:flutter/material.dart';
import 'package:mobile_app/core/theme/app_text.dart';

class MenuFormSaveButtonWidget extends StatelessWidget {
  final bool isEditMode;
  final VoidCallback onPressed;

  const MenuFormSaveButtonWidget({
    super.key,
    required this.isEditMode,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        child: Text(
          isEditMode ? 'บันทึกการแก้ไข' : 'สร้างเมนู',
          style: AppText.button(),
        ),
      ),
    );
  }
}

