import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/widget/time_picker_widget.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';

/// Callback for time changes (isOpen, openTime, closeTime)
typedef TimeChangedCallback =
    void Function(bool isOpen, String? openTime, String? closeTime);

/// Widget for managing store open times
/// This is part of "Open store with KU" section
class StoreOpenTimesWidget extends StatelessWidget {
  final List<OpenTime> openTimes;
  final ValueChanged<List<OpenTime>> onOpenTimesChanged;

  const StoreOpenTimesWidget({
    super.key,
    required this.openTimes,
    required this.onOpenTimesChanged,
  });

  static const List<Map<String, dynamic>> daysOfWeek = [
    {'id': 1, 'name': 'จันทร์'},
    {'id': 2, 'name': 'อังคาร'},
    {'id': 3, 'name': 'พุธ'},
    {'id': 4, 'name': 'พฤหัสบดี'},
    {'id': 5, 'name': 'ศุกร์'},
    {'id': 6, 'name': 'เสาร์'},
    {'id': 7, 'name': 'อาทิตย์'},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'เวลาเปิด-ปิดร้าน',
          style: AppText.h6(context).copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12.h),
        ...daysOfWeek.map((day) {
          final dayId = day['id'] as int;
          final dayName = day['name'] as String;
          final openTime = openTimes.firstWhere(
            (ot) => ot.dayOfWeek == dayId,
            orElse: () => OpenTime(dayOfWeek: dayId),
          );

          // Check if store is open on this day
          final isOpen =
              openTime.openTime != null && openTime.closeTime != null;

          return _DayTimeRow(
            dayName: dayName,
            isOpen: isOpen,
            openTime: openTime.openTime,
            closeTime: openTime.closeTime,
            onChanged: (newIsOpen, newOpenTime, newCloseTime) {
              final newOpenTimes = List<OpenTime>.from(openTimes);
              final index = newOpenTimes.indexWhere(
                (ot) => ot.dayOfWeek == dayId,
              );

              final updatedOpenTime = OpenTime(
                dayOfWeek: dayId,
                openTime: newIsOpen ? newOpenTime : null,
                closeTime: newIsOpen ? newCloseTime : null,
              );

              if (index >= 0) {
                newOpenTimes[index] = updatedOpenTime;
              } else {
                newOpenTimes.add(updatedOpenTime);
              }

              onOpenTimesChanged(newOpenTimes);
            },
          );
        }).toList(),
      ],
    );
  }
}

class _DayTimeRow extends StatefulWidget {
  final String dayName;
  final bool isOpen;
  final String? openTime;
  final String? closeTime;
  final TimeChangedCallback onChanged;

  const _DayTimeRow({
    required this.dayName,
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
    required this.onChanged,
  });

  @override
  State<_DayTimeRow> createState() => _DayTimeRowState();
}

class _DayTimeRowState extends State<_DayTimeRow> {
  late bool _isOpen;
  String? _openTime;
  String? _closeTime;

  @override
  void initState() {
    super.initState();
    _isOpen = widget.isOpen;
    _openTime = widget.openTime;
    _closeTime = widget.closeTime;
  }

  @override
  void didUpdateWidget(_DayTimeRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOpen != widget.isOpen) {
      _isOpen = widget.isOpen;
    }
    if (oldWidget.openTime != widget.openTime) {
      _openTime = widget.openTime;
    }
    if (oldWidget.closeTime != widget.closeTime) {
      _closeTime = widget.closeTime;
    }
  }

  void _onCheckboxChanged(bool? value) {
    final newValue = value ?? false;
    setState(() {
      _isOpen = newValue;
      if (!newValue) {
        // If closing, set times to null
        _openTime = null;
        _closeTime = null;
      }
      // If opening and times are null, they will be set when user picks time
    });
    widget.onChanged(
      newValue,
      newValue ? _openTime : null,
      newValue ? _closeTime : null,
    );
  }

  void _onOpenTimeChanged(String? time) {
    setState(() {
      _openTime = time;
    });
    widget.onChanged(_isOpen, _openTime, _closeTime);
  }

  void _onCloseTimeChanged(String? time) {
    setState(() {
      _closeTime = time;
    });
    widget.onChanged(_isOpen, _openTime, _closeTime);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          // Checkbox
          Checkbox(value: _isOpen, onChanged: _onCheckboxChanged),
          SizedBox(width: 8.w),
          // Day name
          SizedBox(
            width: 80.w,
            child: Text(widget.dayName, style: AppText.bodyMedium(context)),
          ),
          // Open time picker
          Expanded(
            child: TimePickerWidget(
              timeString: _openTime,
              label: 'เวลาเปิด',
              placeholder: 'เวลาเปิด',
              enabled: _isOpen,
              onTimeChanged: _onOpenTimeChanged,
            ),
          ),
          SizedBox(width: 12.w),
          // Close time picker
          Expanded(
            child: TimePickerWidget(
              timeString: _closeTime,
              label: 'เวลาปิด',
              placeholder: 'เวลาปิด',
              enabled: _isOpen,
              onTimeChanged: _onCloseTimeChanged,
            ),
          ),
        ],
      ),
    );
  }
}
