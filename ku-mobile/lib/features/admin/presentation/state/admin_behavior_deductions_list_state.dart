import 'package:mobile_app/features/admin/domain/entities/behavior_score_deduction_item.dart';

class AdminBehaviorDeductionsListState {
  const AdminBehaviorDeductionsListState({
    this.items = const [],
    this.pageSize = 10,
    this.currentPage = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  final List<BehaviorScoreDeductionItem> items;
  final int pageSize;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;

  AdminBehaviorDeductionsListState copyWith({
    List<BehaviorScoreDeductionItem>? items,
    int? pageSize,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return AdminBehaviorDeductionsListState(
      items: items ?? this.items,
      pageSize: pageSize ?? this.pageSize,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}
