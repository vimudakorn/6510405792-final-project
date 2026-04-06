import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_tracking_controller.dart';
import 'package:mobile_app/features/review/domain/repositories/review_repository.dart';
import 'package:mobile_app/features/review/domain/usecases/submit_rider_review_usecase.dart';
import 'package:url_launcher/url_launcher.dart';

/// Page for customer to submit a rider review/rating after order is completed.
/// Reached via Track Order (autoRoute=true) when status becomes completed,
/// or from order detail (autoRoute=false).
class RiderReviewPage extends ConsumerStatefulWidget {
  const RiderReviewPage({
    super.key,
    required this.orderId,
    this.autoRoute = false,
  });

  final String orderId;
  final bool autoRoute;

  @override
  ConsumerState<RiderReviewPage> createState() => _RiderReviewPageState();
}

class _RiderReviewPageState extends ConsumerState<RiderReviewPage> {
  int _rating = 0;
  final TextEditingController _commentController = TextEditingController();
  final Set<_RiderReviewTag> _selectedTags = <_RiderReviewTag>{};
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_rating == 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('กรุณาให้คะแนนก่อนส่งรีวิว'),
            backgroundColor: AppColors.warning,
          ),
        );
      }
      return;
    }
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final comment = _selectedTags.isEmpty
        ? null
        : _selectedTags.map(_riderReviewTagLabelTh).join(', ');
    final result = await SubmitRiderReviewUseCase(sl<ReviewRepository>())(
      orderId: widget.orderId,
      stars: _rating,
      comment: comment,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    result.when(
      success: (_) {
        if (!widget.autoRoute && Navigator.of(context).canPop()) {
          context.pop();
          return;
        }
        final router = GoRouter.of(context);
        router.go('/history');
        Future.microtask(() {
          if (!mounted) return;
          router.push('/order/${widget.orderId}');
        });
      },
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
    final trackingState = ref.watch(
      orderTrackingControllerProvider(widget.orderId),
    );
    final riderInfo = trackingState.detail?.riderInfo;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'จัดส่งสำเร็จ',
          style:
              Theme.of(context).appBarTheme.titleTextStyle?.copyWith(
                fontWeight: FontWeight.bold,
              ) ??
              TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
        ),
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(Icons.close, size: 26.sp),
          onPressed: () => context.go('/history'),
        ),
        actions: [
          TextButton(
            onPressed: () => context.push('/order/${widget.orderId}'),
            child: Text(
              'รายละเอียด',
              style: AppText.bodyMedium(
                context,
              ).copyWith(fontWeight: FontWeight.w600, color: AppColors.primary),
            ),
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22.r,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: riderInfo?.riderImageUrl != null
                      ? NetworkImage(
                          resolveMediaUrl(riderInfo!.riderImageUrl) ?? '',
                        )
                      : null,
                  child: riderInfo?.riderImageUrl == null
                      ? Text(
                          (riderInfo?.riderFullName ?? '').isNotEmpty
                              ? riderInfo!.riderFullName[0].toUpperCase()
                              : '?',
                          style: AppText.bodyLarge(
                            context,
                          ).copyWith(fontWeight: FontWeight.bold),
                        )
                      : null,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ให้คะแนนการจัดส่ง',
                        style: AppText.bodyLarge(context).copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                      ),
                      Text(
                        riderInfo?.riderFullName ?? 'ไรเดอร์',
                        style: AppText.bodySmall(context).copyWith(
                          color: Colors.grey[700],
                          fontWeight: FontWeight.normal,
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                if (riderInfo?.riderPhoneNumber.isNotEmpty ?? false)
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        final uri = Uri.parse(
                          'tel:${riderInfo!.riderPhoneNumber}',
                        );
                        launchUrl(uri, mode: LaunchMode.externalApplication);
                      },
                      borderRadius: BorderRadius.circular(24.r),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.phone_outlined,
                          size: 22.sp,
                          color: AppColors.primaryTextLight.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 16.h),
            Divider(color: Colors.grey[300], thickness: 1, height: 1),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final star = index + 1;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: GestureDetector(
                    onTap: () => setState(() => _rating = star),
                    child: Icon(
                      star <= _rating ? Icons.star : Icons.star_border,
                      size: 32.sp,
                      color: star <= _rating
                          ? AppColors.warning
                          : Colors.grey.shade400,
                    ),
                  ),
                );
              }),
            ),
            SizedBox(height: 8.h),
            Center(
              child: Text(
                _rating == 0 ? 'แตะเพื่อให้คะแนน' : '$_rating ดาว',
                style: AppText.bodySmall(
                  context,
                ).copyWith(color: AppColors.secondaryTextLight),
              ),
            ),
            SizedBox(height: 16.h),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 4.4,
              children: _RiderReviewTag.values
                  .map((tag) => _buildTagTile(context, tag))
                  .toList(),
            ),
            SizedBox(height: 32.h),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 5.h),
          child: SizedBox(
            width: double.infinity,
            height: 42.h,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submitReview,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: _isSubmitting
                  ? SizedBox(
                      height: 20.h,
                      width: 20.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'ส่งรีวิว',
                      style: AppText.bodyLarge(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTagTile(BuildContext context, _RiderReviewTag tag) {
    final selected = _selectedTags.contains(tag);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            if (selected) {
              _selectedTags.remove(tag);
            } else {
              _selectedTags.add(tag);
            }
          });
        },
        borderRadius: BorderRadius.circular(12.r),
        child: SizedBox.expand(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.15)
                  : Colors.grey[300],
              borderRadius: BorderRadius.circular(25.r),
            ),
            child: Text(
              _riderReviewTagLabelTh(tag),
              style: AppText.bodySmall(context).copyWith(
                fontWeight: FontWeight.w600,
                color: selected
                    ? AppColors.primary
                    : AppColors.primaryTextLight,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _RiderReviewTag { care, manners, navigation, service }

String _riderReviewTagLabelTh(_RiderReviewTag tag) {
  switch (tag) {
    case _RiderReviewTag.care:
      return 'ใส่ใจ';
    case _RiderReviewTag.manners:
      return 'มารยาทดี';
    case _RiderReviewTag.navigation:
      return 'นำทางดี';
    case _RiderReviewTag.service:
      return 'บริการดี';
  }
}
