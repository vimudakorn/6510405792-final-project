import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';

/// Widget for selecting time using native OS time picker
class TimePickerWidget extends StatelessWidget {
  final String? timeString;
  final String label;
  final String placeholder;
  final bool enabled;
  final ValueChanged<String?> onTimeChanged;

  const TimePickerWidget({
    super.key,
    this.timeString,
    required this.label,
    this.placeholder = 'เลือกเวลา',
    this.enabled = true,
    required this.onTimeChanged,
  });

  TimeOfDay? _parseTimeOfDay(String? timeString) {
    if (timeString == null || timeString.isEmpty) return null;
    try {
      // Parse ISO8601 string or HH:mm format
      DateTime dateTime;
      if (timeString.contains('T')) {
        dateTime = DateTime.parse(timeString).toLocal();
      } else {
        final parts = timeString.split(':');
        if (parts.length >= 2) {
          dateTime = DateTime(
            2024,
            1,
            1,
            int.parse(parts[0]),
            int.parse(parts[1]),
          );
        } else {
          return null;
        }
      }
      return TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
    } catch (e) {
      return null;
    }
  }

  String _formatTimeOfDay(TimeOfDay? time) {
    if (time == null) return '';
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String? _formatTimeOfDayForApi(TimeOfDay? time) {
    if (time == null) return null;
    // Format as HH:mm string (e.g., "16:00")
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _selectTime(BuildContext context) async {
    if (!enabled) return;

    final currentTime = _parseTimeOfDay(timeString);
    final initialTime = currentTime ?? const TimeOfDay(hour: 9, minute: 0);

    // Use Cupertino time picker for both iOS and Android
    final picked = await showCupertinoModalPopup<TimeOfDay>(
      context: context,
      builder: (context) => _CupertinoTimePicker(initialTime: initialTime),
    );

    if (picked != null) {
      onTimeChanged(_formatTimeOfDayForApi(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inputTheme = theme.inputDecorationTheme;
    final timeOfDay = _parseTimeOfDay(timeString);
    final displayText = timeOfDay != null
        ? _formatTimeOfDay(timeOfDay)
        : placeholder;

    // Get border color from theme (same as FormIconWidget)
    final borderColor = enabled
        ? (inputTheme.enabledBorder as OutlineInputBorder?)?.borderSide.color ??
              theme.dividerColor
        : Colors.grey.shade300;

    // Get fill color from theme (same as FormIconWidget) - only when enabled
    final fillColor = enabled
        ? (inputTheme.fillColor ?? Colors.transparent)
        : Colors.transparent;

    // Get text style (same as FormIconWidget)
    final textStyle =
        theme.textTheme.bodyMedium?.copyWith(fontSize: 14.sp, height: 1.25) ??
        AppText.bodyMedium(context);

    return InkWell(
      onTap: enabled ? () => _selectTime(context) : null,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: fillColor,
          border: Border.all(color: borderColor),
          borderRadius:
              (inputTheme.border as OutlineInputBorder?)?.borderRadius ??
              BorderRadius.circular(20.r),
        ),
        child: Text(
          displayText,
          textAlign: TextAlign.center,
          style: textStyle.copyWith(
            color: timeOfDay != null && enabled
                ? null
                : (inputTheme.hintStyle?.color ?? Colors.grey),
          ),
        ),
      ),
    );
  }
}

/// Native Cupertino time picker for iOS
class _CupertinoTimePicker extends StatefulWidget {
  final TimeOfDay initialTime;

  const _CupertinoTimePicker({required this.initialTime});

  @override
  State<_CupertinoTimePicker> createState() => _CupertinoTimePickerState();
}

class _CupertinoTimePickerState extends State<_CupertinoTimePicker> {
  late DateTime _selectedDateTime;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      widget.initialTime.hour,
      widget.initialTime.minute,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      padding: const EdgeInsets.only(top: 6.0),
      margin: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color: CupertinoColors.systemBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // Header with Done button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  child: const Text('ยกเลิก'),
                  onPressed: () => Navigator.pop(context),
                ),
                // Text(
                //   'Select time',
                //   style: TextStyle(
                //     fontSize: 16,
                //     fontWeight: FontWeight.w600,
                //     color: AppColors.primaryTextLight,
                //   ),
                // ),
                CupertinoButton(
                  child: const Text('เสร็จ'),
                  onPressed: () {
                    Navigator.pop(
                      context,
                      TimeOfDay(
                        hour: _selectedDateTime.hour,
                        minute: _selectedDateTime.minute,
                      ),
                    );
                  },
                ),
              ],
            ),
            // Native CupertinoDatePicker in time mode
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                initialDateTime: _selectedDateTime,
                use24hFormat: true,
                showTimeSeparator: true, // Show ":" between hour and minute
                onDateTimeChanged: (DateTime newDateTime) {
                  setState(() {
                    _selectedDateTime = newDateTime;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
