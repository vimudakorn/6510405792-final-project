import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/widget/confirmation_bottom_sheet.dart';

/// Reusable slide-to-confirm bar with overlay bottom sheet for confirm/cancel.
/// When user slides to the threshold, a bottom sheet is shown to confirm or cancel the action.
class SlideConfirmBarWidget extends StatefulWidget {
  const SlideConfirmBarWidget({
    super.key,
    required this.label,
    required this.onConfirm,
    this.confirmTitle = 'ยืนยันการเปลี่ยนสถานะ',
    this.confirmMessage,
    this.confirmButtonText = 'ยืนยัน',
    this.cancelButtonText = 'ยกเลิก',
  });

  /// Text shown on the slide bar (e.g. 'Confirm order').
  final String label;

  /// Called when user taps confirm in the bottom sheet. Typically updates status.
  final Future<void> Function() onConfirm;

  /// Title of the confirmation bottom sheet
  final String confirmTitle;

  /// Optional description in the bottom sheet (defaults to [label] if null)
  final String? confirmMessage;

  /// Confirm button text in the bottom sheet
  final String confirmButtonText;

  /// Cancel button text in the bottom sheet
  final String cancelButtonText;

  @override
  State<SlideConfirmBarWidget> createState() => _SlideConfirmBarWidgetState();
}

class _SlideConfirmBarWidgetState extends State<SlideConfirmBarWidget> {
  static const double _triggerThreshold = 0.85;
  double _slideProgress = 0.0;

  void _resetSlide() {
    if (_slideProgress != 0.0) {
      setState(() => _slideProgress = 0.0);
    }
  }

  Future<void> _onDragEnd() async {
    if (_slideProgress < _triggerThreshold) {
      _resetSlide();
      return;
    }
    _resetSlide();
    final confirmed = await ConfirmationBottomSheet.show(
      context: context,
      title: widget.confirmTitle,
      description: widget.confirmMessage ?? widget.label,
      confirmText: widget.confirmButtonText,
      cancelText: widget.cancelButtonText,
      isDestructive: false,
    );
    if (confirmed == true && mounted) {
      await widget.onConfirm();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final trackWidth = constraints.maxWidth;
        final trackHeight = 44.h;
        final thumbWidth = 44.w;
        final thumbHeight = 36.h;
        final cornerRadius = 10.r;
        final insetW = 5.w;
        final rightEdge = trackWidth - (2 * thumbWidth) + insetW;
        final leftEdge = insetW;
        final maxThumbTravel = (rightEdge - leftEdge).clamp(
          0.0,
          double.infinity,
        );
        final distanceFromRight =
            (1.0 - _slideProgress.clamp(0.0, 1.0)) * maxThumbTravel;
        final thumbX = (rightEdge - distanceFromRight).clamp(
          leftEdge,
          rightEdge,
        );

        return Container(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0.h),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            border: Border(top: BorderSide(color: Colors.grey[300]!)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onHorizontalDragUpdate: (details) {
                  final progress = maxThumbTravel > 0
                      ? ((details.localPosition.dx - leftEdge) / maxThumbTravel)
                            .clamp(0.0, 1.0)
                      : 0.0;
                  setState(() => _slideProgress = progress);
                },
                onHorizontalDragEnd: (_) => _onDragEnd(),
                child: SizedBox(
                  height: trackHeight,
                  width: trackWidth,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Container(
                        height: trackHeight,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(cornerRadius),
                        ),
                      ),
                      Container(
                        height: trackHeight,
                        width: trackWidth,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(cornerRadius),
                          color: Colors.white.withOpacity(
                            0.2 * _slideProgress.clamp(0.0, 1.0),
                          ),
                        ),
                      ),
                      Center(
                        child: Opacity(
                          opacity: (1.0 - _slideProgress.clamp(0.0, 1.0)),
                          child: Text(
                            widget.label,
                            style: AppText.bodyMedium(context).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 18.sp,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: thumbX,
                        top: (trackHeight - thumbHeight) / 2,
                        child: Container(
                          width: thumbWidth,
                          height: thumbHeight,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(cornerRadius),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.chevron_right,
                            color: AppColors.primary,
                            size: 30.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
