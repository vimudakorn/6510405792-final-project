import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order_cancel_behavior_option.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';
import 'package:mobile_app/features/order/domain/types/order_cancel_actor_type.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/domain/usecases/get_cancel_behavior_options_usecase.dart';
import 'package:mobile_app/features/order/domain/usecases/update_order_status_usecase.dart';

const String _kOtherReasonCode = '__other__';

/// Store or rider cancel flow: pick API reason (title only) or อื่นๆ, then confirm.
Future<void> showStoreRiderOrderCancelBottomSheet({
  required BuildContext context,
  required int orderId,
  required OrderCancelActorType actorType,
  VoidCallback? onSuccess,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (_) {
      return _StoreRiderOrderCancelSheetBody(
        anchorContext: context,
        orderId: orderId,
        actorType: actorType,
        onFlowFinished: () => onSuccess?.call(),
      );
    },
  );
}

class _StoreRiderOrderCancelSheetBody extends StatefulWidget {
  const _StoreRiderOrderCancelSheetBody({
    required this.anchorContext,
    required this.orderId,
    required this.actorType,
    required this.onFlowFinished,
  });

  /// Context below the modal (e.g. page) — used to show the confirm sheet after the first sheet closes.
  final BuildContext anchorContext;
  final int orderId;
  final OrderCancelActorType actorType;
  final VoidCallback onFlowFinished;

  @override
  State<_StoreRiderOrderCancelSheetBody> createState() =>
      _StoreRiderOrderCancelSheetBodyState();
}

class _StoreRiderOrderCancelSheetBodyState
    extends State<_StoreRiderOrderCancelSheetBody> {
  List<OrderCancelBehaviorOption>? _options;
  String? _loadError;
  bool _loadingOptions = true;
  String? _selectedCode;
  final TextEditingController _otherController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadOptions();
    _otherController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _otherController.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    setState(() {
      _loadingOptions = true;
      _loadError = null;
    });
    final result = await GetCancelBehaviorOptionsUseCase(sl<OrderRepository>())(
      orderId: widget.orderId,
      actorType: widget.actorType,
    );
    if (!mounted) return;
    result.when(
      success: (list) {
        setState(() {
          _options = list;
          _loadingOptions = false;
        });
      },
      error: (failure) {
        setState(() {
          _loadError = failure.userMessage;
          _loadingOptions = false;
        });
      },
    );
  }

  bool get _canProceed {
    final sel = _selectedCode;
    if (sel == null) return false;
    if (sel == _kOtherReasonCode) {
      return _otherController.text.trim().isNotEmpty;
    }
    return true;
  }

  String _summaryReasonTitle() {
    final sel = _selectedCode;
    if (sel == null) return '';
    if (sel == _kOtherReasonCode) return 'อื่นๆ';
    final list = _options;
    if (list == null) return '';
    for (final o in list) {
      if (o.code == sel) return o.title;
    }
    return '';
  }

  void _openFinalConfirmSheet() {
    if (!_canProceed) return;
    final sel = _selectedCode!;
    final String? behaviorCode = sel == _kOtherReasonCode ? null : sel;
    final String? comment = sel == _kOtherReasonCode
        ? _otherController.text.trim()
        : null;
    final String? cancelType = sel == _kOtherReasonCode
        ? widget.actorType.apiValue
        : null;
    final reasonTitle = _summaryReasonTitle();
    final anchor = widget.anchorContext;

    Navigator.of(context).pop();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!anchor.mounted) return;
      showModalBottomSheet<void>(
        context: anchor,
        isScrollControlled: true,
        useRootNavigator: true,
        backgroundColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        builder: (confirmContext) {
          return _CancelFinalConfirmSheet(
            reasonTitle: reasonTitle,
            detailText: sel == _kOtherReasonCode ? comment : null,
            orderId: widget.orderId,
            behaviorEventCode: behaviorCode,
            comment: comment,
            cancelType: cancelType,
            onBack: () => Navigator.of(confirmContext).pop(),
            onWorkflowSuccess: () {
              Navigator.of(confirmContext).pop();
              widget.onFlowFinished();
            },
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 8.h),
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 8.h),
                child: Text(
                  'เลือกเหตุผลการยกเลิก',
                  style: AppText.h6(
                    context,
                  ).copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
              Flexible(child: _buildBody(context)),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
                child: FilledButton(
                  onPressed: _canProceed ? _openFinalConfirmSheet : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: const Text('ยืนยัน'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loadingOptions) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (_loadError != null) {
      return Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _loadError!,
              textAlign: TextAlign.center,
              style: AppText.bodyMedium(
                context,
              ).copyWith(color: AppColors.error),
            ),
            SizedBox(height: 16.h),
            OutlinedButton(
              onPressed: _loadOptions,
              child: const Text('ลองอีกครั้ง'),
            ),
          ],
        ),
      );
    }
    final options = _options ?? [];
    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      children: [
        ...options.map(
          (o) => ListTile(
            title: Text(o.title, style: AppText.bodyMedium(context)),
            trailing: Icon(
              _selectedCode == o.code
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: _selectedCode == o.code
                  ? AppColors.primary
                  : AppColors.secondaryTextLight,
            ),
            onTap: () => setState(() => _selectedCode = o.code),
            contentPadding: EdgeInsets.symmetric(horizontal: 8.w),
          ),
        ),
        ListTile(
          title: Text('อื่นๆ', style: AppText.bodyMedium(context)),
          trailing: Icon(
            _selectedCode == _kOtherReasonCode
                ? Icons.radio_button_checked
                : Icons.radio_button_off,
            color: _selectedCode == _kOtherReasonCode
                ? AppColors.primary
                : AppColors.secondaryTextLight,
          ),
          onTap: () => setState(() => _selectedCode = _kOtherReasonCode),
          contentPadding: EdgeInsets.symmetric(horizontal: 8.w),
        ),
        if (_selectedCode == _kOtherReasonCode) ...[
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
            child: TextField(
              controller: _otherController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'กรุณาระบุเหตุผล',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignLabelWithHint: true,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Second-step sheet: show chosen reason, then submit cancel to API.
class _CancelFinalConfirmSheet extends StatefulWidget {
  const _CancelFinalConfirmSheet({
    required this.reasonTitle,
    this.detailText,
    required this.orderId,
    this.behaviorEventCode,
    this.comment,
    this.cancelType,
    required this.onBack,
    required this.onWorkflowSuccess,
  });

  final String reasonTitle;
  final String? detailText;
  final int orderId;
  final String? behaviorEventCode;
  final String? comment;
  final String? cancelType;
  final VoidCallback onBack;
  final VoidCallback onWorkflowSuccess;

  @override
  State<_CancelFinalConfirmSheet> createState() =>
      _CancelFinalConfirmSheetState();
}

class _CancelFinalConfirmSheetState extends State<_CancelFinalConfirmSheet> {
  bool _submitting = false;

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    final result = await UpdateOrderStatusUseCase(sl<OrderRepository>())(
      orderId: widget.orderId,
      status: OrderStatus.canceled,
      behaviorEventCode: widget.behaviorEventCode,
      comment: widget.comment,
      cancelType: widget.cancelType,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    result.when(
      success: (_) => widget.onWorkflowSuccess(),
      error: (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.userMessage),
            backgroundColor: AppColors.error,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'ยืนยันการยกเลิก',
                textAlign: TextAlign.center,
                style: AppText.h6(
                  context,
                ).copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12.h),
              Text(
                'เหตุผลที่เลือก',
                style: AppText.labelMedium(
                  context,
                ).copyWith(color: AppColors.secondaryTextLight),
              ),
              SizedBox(height: 4.h),
              Text(
                widget.reasonTitle,
                style: AppText.bodyLarge(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
              if (widget.detailText != null &&
                  widget.detailText!.isNotEmpty) ...[
                SizedBox(height: 12.h),
                Text(
                  'รายละเอียด',
                  style: AppText.labelMedium(
                    context,
                  ).copyWith(color: AppColors.secondaryTextLight),
                ),
                SizedBox(height: 4.h),
                Text(widget.detailText!, style: AppText.bodyMedium(context)),
              ],
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _submitting ? null : widget.onBack,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryTextLight,
                        side: const BorderSide(
                          color: AppColors.primaryTextLight,
                        ),
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: const Text('ย้อนกลับ'),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: FilledButton(
                      onPressed: _submitting ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: _submitting
                          ? SizedBox(
                              height: 22.h,
                              width: 22.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('ยกเลิกออเดอร์'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
