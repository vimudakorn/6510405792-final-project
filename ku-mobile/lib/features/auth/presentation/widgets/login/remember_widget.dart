import 'package:flutter/material.dart';
import 'package:mobile_app/core/theme/app_text.dart';

class RememberWidget extends StatefulWidget {
  const RememberWidget({super.key});

  @override
  State<RememberWidget> createState() => _RememberWidgetState();
}

class _RememberWidgetState extends State<RememberWidget> {
  bool _isChecked = false;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(-10, 0),
      child: Row(
        children: [
          Checkbox(
            value: _isChecked,
            onChanged: (value) {
              setState(() {
                _isChecked = value ?? false;
              });
            },
          ),
          Transform.translate(
            offset: const Offset(-5, 0),
            child: Text('จำรหัสผ่าน', style: AppText.labelMedium()),
          ),
        ],
      ),
    );
  }
}
