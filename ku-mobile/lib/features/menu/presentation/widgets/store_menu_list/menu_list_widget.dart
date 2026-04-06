import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_shimmer.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/providers/cart_provider.dart';
import 'package:mobile_app/core/providers/profile_provider.dart';
import 'package:mobile_app/core/utils/customer_behavior_score_utils.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';
import 'package:mobile_app/features/menu/presentation/controllers/menu_controller.dart';
import 'package:mobile_app/features/menu/presentation/widgets/store_menu_list/menu_card_widget.dart';
import 'package:mobile_app/features/menu/presentation/widgets/store_menu_list/store_menu_list_store_info_header_widget.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';

class MenuListWidget extends ConsumerStatefulWidget {
  /// Store cover image URL, shown at the top of the section (border and radius at top)
  final String? storeCoverImageUrl;

  /// Store name, shown in the overlapping content header
  final String? storeName;

  /// Store data (used to show rating, reviews, delivery price, distance, delivery time, heart icon)
  final Store? store;

  /// When true, show shimmer placeholders for cover and store info
  final bool isStoreLoading;

  /// Vertical scroll controller owned by the page.
  final ScrollController scrollController;

  /// Store ID (for navigation to menu detail and cart display)
  final String storeId;

  /// Order type (delivery/pickup) for navigation to menu detail
  final TransportType orderType;

  const MenuListWidget({
    super.key,
    this.storeCoverImageUrl,
    this.storeName,
    this.store,
    this.isStoreLoading = false,
    required this.scrollController,
    required this.storeId,
    required this.orderType,
  });

  @override
  ConsumerState<MenuListWidget> createState() => _MenuListWidgetState();

  /// Group menus by menuTopic (empty topic uses "Other")
  static Map<String, List<Menu>> _groupMenusByTopic(List<Menu> menus) {
    final Map<String, List<Menu>> grouped = {};
    for (final menu in menus) {
      final topic = menu.menuTopic.trim().isEmpty ? 'อื่นๆ' : menu.menuTopic;
      grouped.putIfAbsent(topic, () => []).add(menu);
    }
    return grouped;
  }
}

class _MenuListWidgetState extends ConsumerState<MenuListWidget> {
  final GlobalKey _topicBarKey = GlobalKey(debugLabel: 'topic_bar');
  final GlobalKey _storeHeaderMeasureKey = GlobalKey(
    debugLabel: 'store_header_measure',
  );

  final Map<String, GlobalKey> _topicSectionKeys = {};
  List<String> _topics = const [];
  String? _selectedTopic;

  bool _scrollUpdateScheduled = false;
  double _measuredHeaderHeight = 10.0;
  String?
  _forcedSelectedTopic; // keep tapped topic active during programmatic scroll
  bool _isProgrammaticScroll = false;
  int _programmaticScrollToken = 0;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant MenuListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.storeId != widget.storeId) {
      _topics = const [];
      _selectedTopic = null;
      _topicSectionKeys.clear();
    }

    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_onScroll);
      widget.scrollController.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (_scrollUpdateScheduled) return;
    _scrollUpdateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollUpdateScheduled = false;
      _updateSelectedTopicFromScroll();
    });
  }

  void _scheduleHeaderMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = _storeHeaderMeasureKey.currentContext;
      if (ctx == null) return;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) return;
      final next = box.size.height;
      // Avoid rebuild loops from tiny float differences.
      if ((next - _measuredHeaderHeight).abs() < 1.0) return;
      setState(() => _measuredHeaderHeight = next);
    });
  }

  bool _listEquals(List<String> a, List<String> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _syncTopicsAndKeys(List<String> topics) {
    if (!_listEquals(_topics, topics)) {
      _topics = List.of(topics);
      _topicSectionKeys..clear();
      for (final topic in topics) {
        _topicSectionKeys[topic] = GlobalKey(
          debugLabel: 'topic_section_$topic',
        );
      }
      if (_selectedTopic == null || !_topics.contains(_selectedTopic)) {
        _selectedTopic = _topics.isNotEmpty ? _topics.first : null;
      }
    } else {
      for (final topic in topics) {
        _topicSectionKeys.putIfAbsent(
          topic,
          () => GlobalKey(debugLabel: 'topic_section_$topic'),
        );
      }
    }
  }

  void _updateSelectedTopicFromScroll() {
    // Keep the tapped topic active while we're animating/step-scrolling to it.
    if (_isProgrammaticScroll && _forcedSelectedTopic != null) return;
    if (_topics.isEmpty) return;

    final barContext = _topicBarKey.currentContext;
    if (barContext == null) return;

    final barBox = barContext.findRenderObject() as RenderBox?;
    if (barBox == null || !barBox.hasSize) return;

    // Use the *bottom* of the pinned topic bar as the reference line.
    // The active topic is the latest section whose top has crossed under this line.
    final barTopY = barBox.localToGlobal(Offset.zero).dy;
    final barBottomY = barTopY + barBox.size.height;
    const hysteresisPx = 6.0;

    String? bestBelow;
    double bestBelowY = double.negativeInfinity;
    String? closestUnder;
    double closestUnderDiff = double.infinity;

    for (final topic in _topics) {
      final key = _topicSectionKeys[topic];
      final ctx = key?.currentContext;
      if (ctx == null) continue;
      final sectionBox = ctx.findRenderObject() as RenderBox?;
      if (sectionBox == null || !sectionBox.hasSize) continue;

      final topY = sectionBox.localToGlobal(Offset.zero).dy;
      final diff = topY - barBottomY;

      // Candidate: header already reached (top <= barBottom + epsilon)
      if (diff <= hysteresisPx) {
        if (bestBelow == null || topY > bestBelowY) {
          bestBelow = topic;
          bestBelowY = topY;
        }
      } else {
        // Fallback: closest one just below the bar.
        if (diff < closestUnderDiff) {
          closestUnder = topic;
          closestUnderDiff = diff;
        }
      }
    }

    final nextTopic = bestBelow ?? closestUnder ?? _topics.first;
    if (nextTopic != _selectedTopic && mounted) {
      setState(() => _selectedTopic = nextTopic);
    }
  }

  void _handleTopicTap(String topic) {
    final previousTopic = _selectedTopic;
    _programmaticScrollToken++;
    final token = _programmaticScrollToken;
    setState(() {
      _selectedTopic = topic;
      _forcedSelectedTopic = topic;
      _isProgrammaticScroll = true;
    });

    _scrollToTopic(topic, fromTopic: previousTopic, token: token).whenComplete(
      () {
        if (!mounted) return;
        if (token != _programmaticScrollToken) return;
        setState(() {
          _isProgrammaticScroll = false;
          _forcedSelectedTopic = null;
        });
        _updateSelectedTopicFromScroll();
      },
    );
  }

  Future<void> _alignMountedTopicToBar(
    BuildContext topicContext, {
    required bool isLastTopic,
  }) async {
    if (!widget.scrollController.hasClients) return;
    final barContext = _topicBarKey.currentContext;
    if (barContext == null) return;

    final topicBox = topicContext.findRenderObject() as RenderBox?;
    final barBox = barContext.findRenderObject() as RenderBox?;
    if (topicBox == null ||
        !topicBox.hasSize ||
        barBox == null ||
        !barBox.hasSize) {
      return;
    }

    final position = widget.scrollController.position;
    final endPadding = isLastTopic ? position.viewportDimension * 0.15 : 0.0;
    final allowedMax = (position.maxScrollExtent - endPadding).clamp(
      0.0,
      position.maxScrollExtent,
    );

    // Two-pass adjustment to reduce alignment drift after sliver relayout.
    var finalDelta = 0.0;
    for (var pass = 0; pass < 2; pass++) {
      final topicTopY = topicBox.localToGlobal(Offset.zero).dy;
      final barBottomY =
          barBox.localToGlobal(Offset.zero).dy + barBox.size.height;
      final delta = topicTopY - barBottomY;
      finalDelta = delta;
      if (delta.abs() < 1.5) break;

      final target = (widget.scrollController.offset + delta).clamp(
        0.0,
        allowedMax,
      );
      if ((target - widget.scrollController.offset).abs() < 0.5) break;

      await widget.scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
      );
      if (!mounted) return;
      await WidgetsBinding.instance.endOfFrame;
    }

    // Fallback for last topic: if ideal anchor cannot be reached due to extent bounds,
    // force scrolling to absolute bottom.
    if (isLastTopic &&
        finalDelta.abs() > 6.0 &&
        widget.scrollController.hasClients) {
      await widget.scrollController.animateTo(
        widget.scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
      );
    }

    // Post-align verify: run one extra correction if still outside tolerance.
    final reTopicBox = topicContext.findRenderObject() as RenderBox?;
    final reBarBox = barContext.findRenderObject() as RenderBox?;
    if (reTopicBox != null &&
        reTopicBox.hasSize &&
        reBarBox != null &&
        reBarBox.hasSize &&
        widget.scrollController.hasClients) {
      final verifyDelta =
          reTopicBox.localToGlobal(Offset.zero).dy -
          (reBarBox.localToGlobal(Offset.zero).dy + reBarBox.size.height);
      if (verifyDelta.abs() > 8.0) {
        final correctedTarget = (widget.scrollController.offset + verifyDelta)
            .clamp(0.0, allowedMax);
        if ((correctedTarget - widget.scrollController.offset).abs() > 0.5) {
          await widget.scrollController.animateTo(
            correctedTarget,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutCubic,
          );
        }
      }
    }
  }

  ({int? minIndex, int? maxIndex}) _mountedTopicRange() {
    int? minIdx;
    int? maxIdx;
    for (var i = 0; i < _topics.length; i++) {
      final topic = _topics[i];
      if (_topicSectionKeys[topic]?.currentContext == null) continue;
      minIdx = minIdx == null ? i : (i < minIdx ? i : minIdx);
      maxIdx = maxIdx == null ? i : (i > maxIdx ? i : maxIdx);
    }
    return (minIndex: minIdx, maxIndex: maxIdx);
  }

  Future<void> _scrollToTopic(
    String topic, {
    String? fromTopic,
    required int token,
  }) async {
    final key = _topicSectionKeys[topic];
    if (_topics.isEmpty) return;
    final targetIndex = _topics.indexOf(topic);
    if (targetIndex < 0) return;
    final isLastTopic = targetIndex == _topics.length - 1;
    bool cancelled() => !mounted || token != _programmaticScrollToken;

    BuildContext? getTargetContext() => key?.currentContext;

    // Phase A: if already mounted, align and finish.
    final ctx = getTargetContext();
    if (ctx != null) {
      await _alignMountedTopicToBar(ctx, isLastTopic: isLastTopic);
      return;
    }

    final currentTopic = fromTopic ?? _selectedTopic ?? _topics.first;
    final currentIndex = _topics.indexOf(currentTopic);
    final targetDirection =
        targetIndex >= (currentIndex >= 0 ? currentIndex : 0) ? 1.0 : -1.0;

    final max = widget.scrollController.position.maxScrollExtent;
    final viewport = widget.scrollController.position.viewportDimension;

    if (!widget.scrollController.hasClients) return;

    // Phase B: bracket/midpoint convergence seek.
    var lowOffset = 0.0;
    var highOffset = max;
    var probeOffset = widget.scrollController.offset.clamp(
      lowOffset,
      highOffset,
    );
    var usedTargetDirectionAtLeastOnce = false;

    for (var i = 0; i < 24; i++) {
      if (cancelled()) return;

      final ctx2 = getTargetContext();
      if (ctx2 != null) {
        await _alignMountedTopicToBar(ctx2, isLastTopic: isLastTopic);
        return;
      }

      widget.scrollController.jumpTo(probeOffset);
      await WidgetsBinding.instance.endOfFrame;

      if (cancelled()) return;
      final range = _mountedTopicRange();
      final minIdx = range.minIndex;
      final maxIdx = range.maxIndex;

      final mountedCtx = getTargetContext();
      if (mountedCtx != null) {
        await _alignMountedTopicToBar(mountedCtx, isLastTopic: isLastTopic);
        return;
      }

      // If nothing mounted is detected (rare transient), nudge in target direction.
      if (minIdx == null || maxIdx == null) {
        final step = viewport;
        final nudged = (probeOffset + targetDirection * step).clamp(
          lowOffset,
          highOffset,
        );
        if ((nudged - probeOffset).abs() < 1.0) break;
        probeOffset = nudged;
        continue;
      }

      if (targetIndex > maxIdx) {
        lowOffset = probeOffset;
        usedTargetDirectionAtLeastOnce = true;
      } else if (targetIndex < minIdx) {
        highOffset = probeOffset;
        usedTargetDirectionAtLeastOnce = true;
      } else {
        // Target index is inside mounted index window but context still missing:
        // nudge toward target direction to force mount.
        final nudge = viewport * (usedTargetDirectionAtLeastOnce ? 0.35 : 0.6);
        final nudged = (probeOffset + targetDirection * nudge).clamp(
          lowOffset,
          highOffset,
        );
        if ((nudged - probeOffset).abs() < 1.0) break;
        probeOffset = nudged;
        continue;
      }

      final nextProbe = ((lowOffset + highOffset) / 2.0).clamp(0.0, max);
      if ((nextProbe - probeOffset).abs() < 1.0) break;
      probeOffset = nextProbe;
    }

    if (cancelled()) return;

    // Phase C: generic fallback for any index if target is still unmounted.
    var ctxFinal = getTargetContext();
    if (ctxFinal == null) {
      final midOffset = ((lowOffset + highOffset) / 2.0).clamp(0.0, max);
      final fallbackCandidates = <double>[
        widget.scrollController.offset.clamp(0.0, max),
        lowOffset.clamp(0.0, max),
        highOffset.clamp(0.0, max),
        midOffset,
      ];

      for (final candidate in fallbackCandidates) {
        if (cancelled()) return;
        if ((widget.scrollController.offset - candidate).abs() > 0.5) {
          widget.scrollController.jumpTo(candidate);
          await WidgetsBinding.instance.endOfFrame;
        }
        ctxFinal = getTargetContext();
        if (ctxFinal != null) break;
      }

      // Final boundary fallback by target side.
      if (ctxFinal == null) {
        final boundary = targetDirection > 0
            ? widget.scrollController.position.maxScrollExtent
            : 0.0;
        widget.scrollController.jumpTo(boundary);
        await WidgetsBinding.instance.endOfFrame;
      }
      if (cancelled()) return;
      ctxFinal = getTargetContext();
    }

    // Phase D: final align if mounted.
    if (ctxFinal != null) {
      await _alignMountedTopicToBar(ctxFinal, isLastTopic: isLastTopic);
      if (cancelled()) return;
      // Post-condition verify for last topic: if still not close enough, force bottom once.
      if (isLastTopic) {
        final barContext = _topicBarKey.currentContext;
        final topicBox = ctxFinal.findRenderObject() as RenderBox?;
        final barBox = barContext?.findRenderObject() as RenderBox?;
        if (topicBox != null &&
            topicBox.hasSize &&
            barBox != null &&
            barBox.hasSize &&
            widget.scrollController.hasClients) {
          final delta =
              topicBox.localToGlobal(Offset.zero).dy -
              (barBox.localToGlobal(Offset.zero).dy + barBox.size.height);
          if (delta.abs() > 8.0) {
            await widget.scrollController.animateTo(
              widget.scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
            );
          }
        }
      }
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final menuState = ref.watch(menuControllerProvider);
    final cartState = ref.watch(cartControllerProvider);
    final profile = ref.watch(getProfileControllerProvider).valueOrNull;
    final canAddToCart = customerMeetsMinimumBehaviorScore(profile);
    final translateUp = kToolbarHeight + MediaQuery.paddingOf(context).top;

    // Cover image height (aspect ratio ~5:2.2 from screen width)
    final coverImageHeight = MediaQuery.sizeOf(context).width * (2.5 / 5);
    final overlap = 24.h; // Overlap amount for content over image
    final sectionRadius = BorderRadius.vertical(top: Radius.circular(24.r));
    final sectionBg = Theme.of(context).scaffoldBackgroundColor;

    return menuState.when(
      data: (menus) {
        _scheduleHeaderMeasure();
        if (menus.isEmpty) {
          return SliverToBoxAdapter(
            child: Transform.translate(
              offset: Offset(0, -translateUp),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: coverImageHeight,
                    child: _StoreCoverImage(
                      imageUrl: widget.storeCoverImageUrl,
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(top: coverImageHeight - overlap),
                    padding: EdgeInsets.only(top: 18.r),
                    decoration: BoxDecoration(
                      color: sectionBg,
                      borderRadius: sectionRadius,
                    ),
                    child: ClipRRect(
                      borderRadius: sectionRadius,
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 5.h),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 32.h,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.restaurant_menu_outlined,
                                  size: 48.sp,
                                  color: AppText.secondaryTextColor(context),
                                ),
                                SizedBox(height: 12.h),
                                Text(
                                  'ไม่พบเมนู',
                                  style: AppText.bodyMedium(context).copyWith(
                                    color: AppText.secondaryTextColor(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final grouped = MenuListWidget._groupMenusByTopic(menus);
        final stripColor =
            Color.lerp(
              Theme.of(context).scaffoldBackgroundColor,
              Colors.black,
              0.05,
            ) ??
            Theme.of(context).scaffoldBackgroundColor;

        final cartQtyByMenuId = <int, int>{};
        final storeIdInt =
            int.tryParse(widget.storeId) ?? widget.store?.storeId;
        final carts = cartState.valueOrNull ?? const <Cart>[];
        if (storeIdInt != null && carts.isNotEmpty) {
          final storeCarts = carts
              .where((c) => c.storeId == storeIdInt)
              .toList();
          if (storeCarts.isNotEmpty) {
            final storeCart = storeCarts.first;
            for (final item in storeCart.items) {
              cartQtyByMenuId.update(
                item.menuId,
                (v) => v + item.quantity,
                ifAbsent: () => item.quantity,
              );
            }
          }
        }

        final topics = grouped.keys.toList();
        _syncTopicsAndKeys(topics);

        final topicBarHeight = 2.h + 32.h;
        final sliver1Height =
            (coverImageHeight - overlap) + 5.r + _measuredHeaderHeight;
        final sliver1ReservedHeight = sliver1Height - translateUp;

        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(
                height: sliver1ReservedHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: -translateUp,
                      left: 0,
                      right: 0,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: coverImageHeight,
                            child: widget.isStoreLoading
                                ? _StoreCoverShimmer(height: coverImageHeight)
                                : _StoreCoverImage(
                                    imageUrl: widget.storeCoverImageUrl,
                                  ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(
                              top: coverImageHeight - overlap,
                            ),
                            child: Container(
                              key: _storeHeaderMeasureKey,
                              padding: EdgeInsets.only(top: 18.r),
                              decoration: BoxDecoration(
                                color: sectionBg,
                                borderRadius: sectionRadius,
                              ),
                              child: ClipRRect(
                                borderRadius: sectionRadius,
                                clipBehavior: Clip.antiAlias,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    widget.isStoreLoading
                                        ? _StoreInfoHeaderShimmer()
                                        : StoreMenuListStoreInfoHeaderWidget(
                                            storeName:
                                                widget.store?.storeName ??
                                                widget.storeName ??
                                                'เมนูร้านค้า',
                                            store: widget.store,
                                            storeId:
                                                int.tryParse(widget.storeId) ??
                                                widget.store?.storeId,
                                          ),
                                    Container(
                                      width: double.infinity,
                                      height: 7.h,
                                      color: stripColor,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _TopicBarDelegate(
                topics: topics,
                selectedTopic: _selectedTopic,
                onTopicTap: _handleTopicTap,
                barHeight: topicBarHeight,
                topicBarKey: _topicBarKey,
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.only(bottom: 5.h),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  if (index == topics.length) {
                    return SizedBox(height: 24.h);
                  }

                  final topic = topics[index];
                  final topicMenus = grouped[topic] ?? const <Menu>[];
                  final isLast = index == topics.length - 1;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TopicSection(
                        key: _topicSectionKeys[topic],
                        topic: topic,
                        topicMenus: topicMenus,
                        isFirstSection: index == 0,
                        storeId:
                            int.tryParse(widget.storeId) ??
                            widget.store?.storeId,
                        orderType: widget.orderType,
                        cartQtyByMenuId: cartQtyByMenuId,
                        canAddToCart: canAddToCart,
                      ),
                      if (!isLast)
                        Container(
                          width: double.infinity,
                          height: 7.h,
                          color: stripColor,
                        ),
                    ],
                  );
                }, childCount: topics.length + 1),
              ),
            ),
          ],
        );
      },
      loading: () => SliverToBoxAdapter(
        child: Transform.translate(
          offset: Offset(0, -translateUp),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              SizedBox(
                width: double.infinity,
                height: coverImageHeight,
                child: widget.isStoreLoading
                    ? _StoreCoverShimmer(height: coverImageHeight)
                    : _StoreCoverImage(imageUrl: widget.storeCoverImageUrl),
              ),
              Container(
                margin: EdgeInsets.only(top: coverImageHeight - overlap),
                padding: EdgeInsets.only(top: 18.r),
                decoration: BoxDecoration(
                  color: sectionBg,
                  borderRadius: sectionRadius,
                ),
                child: ClipRRect(
                  borderRadius: sectionRadius,
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 5.h),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        widget.isStoreLoading
                            ? _StoreInfoHeaderShimmer()
                            : StoreMenuListStoreInfoHeaderWidget(
                                storeName:
                                    widget.store?.storeName ??
                                    widget.storeName ??
                                    'เมนูร้านค้า',
                                store: widget.store,
                                storeId:
                                    int.tryParse(widget.storeId) ??
                                    widget.store?.storeId,
                              ),
                        Container(
                          width: double.infinity,
                          height: 7.h,
                          color:
                              Color.lerp(
                                Theme.of(context).scaffoldBackgroundColor,
                                Colors.black,
                                0.06,
                              ) ??
                              Theme.of(context).scaffoldBackgroundColor,
                        ),
                        _TopicBarShimmer(),
                        ...() {
                          final shimmerStripColor =
                              Color.lerp(
                                Theme.of(context).scaffoldBackgroundColor,
                                Colors.black,
                                0.06,
                              ) ??
                              Theme.of(context).scaffoldBackgroundColor;
                          return List.generate(5, (i) {
                            final isLast = i == 4;
                            return [
                              const MenuCardWidget(),
                              if (!isLast)
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  indent: 16.w,
                                  endIndent: 16.w,
                                  color: shimmerStripColor,
                                ),
                            ];
                          }).expand((e) => e);
                        }(),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      error: (error, stackTrace) => SliverToBoxAdapter(
        child: Transform.translate(
          offset: Offset(0, -translateUp),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              SizedBox(
                width: double.infinity,
                height: coverImageHeight,
                child: _StoreCoverImage(imageUrl: widget.storeCoverImageUrl),
              ),
              Container(
                margin: EdgeInsets.only(top: coverImageHeight - overlap),
                padding: EdgeInsets.only(top: 18.r),
                decoration: BoxDecoration(
                  color: sectionBg,
                  borderRadius: sectionRadius,
                ),
                child: ClipRRect(
                  borderRadius: sectionRadius,
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 5.h),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 32.h,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: AppColors.error,
                              size: 48.sp,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'เกิดข้อผิดพลาด',
                              style: AppText.bodyMedium(context).copyWith(
                                color: AppColors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              '$error',
                              style: AppText.bodySmall(context).copyWith(
                                color: AppText.secondaryTextColor(context),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Builds menu content with keys for measuring topic section positions; reports offsets to parent.
/// When [sectionsOnly] is true, builds only the sections column (for use as sliver 3; baseScrollOffset = sliver1Height + sliver2Height).
class _MenuListContentWithMeasurement extends StatefulWidget {
  final Map<String, List<Menu>> grouped;
  final double baseScrollOffset;
  final Color stripColor;
  final String storeName;
  final Store? store;
  final String? selectedTopic;
  final void Function(String topic)? onTopicTap;
  final void Function(Map<String, double> offsets)? onTopicOffsetsMeasured;
  final bool sectionsOnly;
  final String storeId;
  final TransportType orderType;
  final bool canAddToCart;

  const _MenuListContentWithMeasurement({
    required this.grouped,
    required this.baseScrollOffset,
    required this.stripColor,
    required this.storeName,
    this.store,
    this.selectedTopic,
    this.onTopicTap,
    this.onTopicOffsetsMeasured,
    this.sectionsOnly = false,
    required this.storeId,
    required this.orderType,
    this.canAddToCart = true,
  });

  @override
  State<_MenuListContentWithMeasurement> createState() =>
      _MenuListContentWithMeasurementState();
}

class _MenuListContentWithMeasurementState
    extends State<_MenuListContentWithMeasurement> {
  final GlobalKey _contentKey = GlobalKey();
  final Map<String, GlobalKey> _sectionKeys = {};

  @override
  void didUpdateWidget(covariant _MenuListContentWithMeasurement oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final topic in widget.grouped.keys) {
      _sectionKeys.putIfAbsent(topic, () => GlobalKey(debugLabel: topic));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureAndReport());
  }

  @override
  Widget build(BuildContext context) {
    for (final topic in widget.grouped.keys) {
      _sectionKeys.putIfAbsent(topic, () => GlobalKey(debugLabel: topic));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureAndReport());

    final topics = widget.grouped.keys.toList();
    if (widget.sectionsOnly) {
      final entries = widget.grouped.entries.toList();
      return Container(
        key: _contentKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...entries.asMap().entries.expand((item) {
              final index = item.key;
              final entry = item.value;
              final topic = entry.key;
              final topicMenus = entry.value;
              final isLastSection = index == entries.length - 1;
              return [
                _TopicSection(
                  key: _sectionKeys[topic]!,
                  topic: topic,
                  topicMenus: topicMenus,
                  isFirstSection: index == 0,
                  storeId:
                      int.tryParse(widget.storeId) ?? widget.store?.storeId,
                  orderType: widget.orderType,
                  canAddToCart: widget.canAddToCart,
                ),
                if (!isLastSection)
                  Container(
                    width: double.infinity,
                    height: 7.h,
                    color: widget.stripColor,
                  ),
              ];
            }),
            SizedBox(height: 24.h),
          ],
        ),
      );
    }
    return Container(
      key: _contentKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StoreMenuListStoreInfoHeaderWidget(
            storeName: widget.storeName,
            store: widget.store,
            storeId: int.tryParse(widget.storeId) ?? widget.store?.storeId,
          ),
          Container(
            width: double.infinity,
            height: 7.h,
            color: widget.stripColor,
          ),
          _MenuTopicScrollRow(
            topics: topics,
            selectedTopic: widget.selectedTopic,
            onTopicTap: widget.onTopicTap,
          ),
          ...() {
            final groupEntries = widget.grouped.entries.toList();
            return groupEntries.asMap().entries.expand((item) {
              final index = item.key;
              final entry = item.value;
              final topic = entry.key;
              final topicMenus = entry.value;
              final isLastSection = index == groupEntries.length - 1;
              return [
                _TopicSection(
                  key: _sectionKeys[topic]!,
                  topic: topic,
                  topicMenus: topicMenus,
                  isFirstSection: index == 0,
                  storeId:
                      int.tryParse(widget.storeId) ?? widget.store?.storeId,
                  orderType: widget.orderType,
                  canAddToCart: widget.canAddToCart,
                ),
                if (!isLastSection)
                  Container(
                    width: double.infinity,
                    height: 7.h,
                    color: widget.stripColor,
                  ),
              ];
            });
          }(),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  void _measureAndReport() {
    final contentContext = _contentKey.currentContext;
    final onReport = widget.onTopicOffsetsMeasured;
    if (contentContext == null || onReport == null) return;

    final contentBox = contentContext.findRenderObject() as RenderBox?;
    if (contentBox == null || !contentBox.hasSize) return;

    final offsets = <String, double>{};
    for (final topic in widget.grouped.keys) {
      final key = _sectionKeys[topic];
      if (key?.currentContext == null) continue;
      final sectionBox = key!.currentContext!.findRenderObject() as RenderBox?;
      if (sectionBox == null || !sectionBox.hasSize) continue;
      try {
        final sectionTop = sectionBox
            .localToGlobal(Offset.zero, ancestor: contentBox)
            .dy;
        offsets[topic] = widget.baseScrollOffset + sectionTop;
      } catch (_) {}
    }
    if (offsets.isNotEmpty) onReport(offsets);
  }
}

class _TopicSection extends StatelessWidget {
  final String topic;
  final List<Menu> topicMenus;
  final bool isFirstSection;
  final int? storeId;
  final TransportType orderType;
  final Map<int, int> cartQtyByMenuId;
  final bool canAddToCart;

  const _TopicSection({
    super.key,
    required this.topic,
    required this.topicMenus,
    this.isFirstSection = false,
    this.storeId,
    required this.orderType,
    this.cartQtyByMenuId = const <int, int>{},
    this.canAddToCart = true,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = isFirstSection ? 6.h : 6.h;
    final stripColor =
        Color.lerp(
          Theme.of(context).scaffoldBackgroundColor,
          Colors.black,
          0.05,
        ) ??
        Theme.of(context).scaffoldBackgroundColor;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, topPadding, 16.w, 6.h),
          child: Text(
            topic,
            style: AppText.h5(context).copyWith(
              fontWeight: FontWeight.w600,
              color: AppText.primaryTextColor(context),
            ),
          ),
        ),
        ...topicMenus.asMap().entries.expand((entry) {
          final index = entry.key;
          final menu = entry.value;
          final isLast = index == topicMenus.length - 1;
          return [
            MenuCardWidget(
              menu: menu,
              storeId: storeId,
              orderType: orderType,
              cartQty: cartQtyByMenuId[menu.menuId] ?? 0,
              canAddToCart: canAddToCart,
            ),
            if (!isLast)
              Divider(
                height: 1,
                thickness: 1,
                indent: 16.w,
                endIndent: 16.w,
                color: stripColor,
              ),
          ];
        }),
      ],
    );
  }
}

/// Delegate for pinned topic bar below AppBar (fixed height, builds _MenuTopicScrollRow).
class _TopicBarDelegate extends SliverPersistentHeaderDelegate {
  final List<String> topics;
  final String? selectedTopic;
  final void Function(String topic)? onTopicTap;
  final double barHeight;
  final GlobalKey topicBarKey;

  _TopicBarDelegate({
    required this.topics,
    this.selectedTopic,
    this.onTopicTap,
    required this.barHeight,
    required this.topicBarKey,
  });

  @override
  double get minExtent => barHeight;

  @override
  double get maxExtent => barHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(
      key: topicBarKey,
      child: ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Keep the same visual treatment as the review star filter header.
            Padding(
              padding: EdgeInsets.only(bottom: 2.h),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[300]!, width: 1),
                  ),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _MenuTopicScrollRow(
                    topics: topics,
                    selectedTopic: selectedTopic,
                    onTopicTap: onTopicTap,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _TopicBarDelegate oldDelegate) {
    return oldDelegate.topics != topics ||
        oldDelegate.selectedTopic != selectedTopic ||
        oldDelegate.barHeight != barHeight;
  }
}

/// Horizontal scroll row: Iconsax search, Iconsax list, then topic names (overflow scroll x).
/// When [selectedTopic] changes, scrolls to bring the active chip into view.
class _MenuTopicScrollRow extends StatefulWidget {
  final List<String> topics;
  final String? selectedTopic;
  final void Function(String topic)? onTopicTap;

  const _MenuTopicScrollRow({
    required this.topics,
    this.selectedTopic,
    this.onTopicTap,
  });

  @override
  State<_MenuTopicScrollRow> createState() => _MenuTopicScrollRowState();
}

class _MenuTopicScrollRowState extends State<_MenuTopicScrollRow> {
  final Map<String, GlobalKey> _topicKeys = {};
  final GlobalKey _rowKey = GlobalKey(debugLabel: 'topic_row');
  late final ScrollController _horizontalController = ScrollController();

  @override
  void dispose() {
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _MenuTopicScrollRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final topic in widget.topics) {
      _topicKeys.putIfAbsent(
        topic,
        () => GlobalKey(debugLabel: 'topic_$topic'),
      );
    }
    if (widget.selectedTopic != null &&
        widget.selectedTopic != oldWidget.selectedTopic) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToSelectedTopic(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    for (final topic in widget.topics) {
      _topicKeys.putIfAbsent(
        topic,
        () => GlobalKey(debugLabel: 'topic_$topic'),
      );
    }
    return SingleChildScrollView(
      controller: _horizontalController,
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 0.h),
      child: Row(
        key: _rowKey,
        mainAxisSize: MainAxisSize.min,
        children: [
          _ScrollRowIcon(icon: Iconsax.search_normal_1_copy, onTap: () {}),
          SizedBox(width: 1.w),
          _ScrollRowIcon(icon: Iconsax.task_copy, onTap: () {}),
          ...widget.topics.map(
            (topic) => Padding(
              key: _topicKeys[topic],
              padding: EdgeInsets.only(left: 12.w),
              child: IntrinsicWidth(
                child: _TopicChip(
                  label: topic,
                  isActive: topic == widget.selectedTopic,
                  onTap: widget.onTopicTap != null
                      ? () => widget.onTopicTap!(topic)
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _scrollToSelectedTopic() {
    final topic = widget.selectedTopic;
    if (topic == null || !mounted) return;
    final key = _topicKeys[topic];
    if (key?.currentContext == null) return;
    final chipBox = key!.currentContext!.findRenderObject() as RenderBox?;
    final rowContext = _rowKey.currentContext;
    if (chipBox == null || !chipBox.hasSize || rowContext == null) return;
    final rowBox = rowContext.findRenderObject() as RenderBox?;
    if (rowBox == null || !rowBox.hasSize) return;
    if (!_horizontalController.hasClients) return;

    final position = _horizontalController.position;
    final viewportWidth = position.viewportDimension;
    final chipOffsetInRow = rowBox
        .globalToLocal(chipBox.localToGlobal(Offset.zero))
        .dx;
    final chipWidth = chipBox.size.width;
    final targetOffset =
        (chipOffsetInRow - (viewportWidth / 2) + (chipWidth / 2)).clamp(
          0.0,
          position.maxScrollExtent,
        );

    _horizontalController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }
}

class _ScrollRowIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _ScrollRowIcon({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = AppText.primaryTextColor(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap ?? () {},
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Icon(icon, size: 22.sp, color: color),
        ),
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  const _TopicChip({required this.label, this.isActive = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap ?? () {},
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 0.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                label,
                style: AppText.bodyLarge(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: isActive
                      ? AppColors.primary
                      : Colors.black.withOpacity(0.45),
                ),
              ),
              SizedBox(height: 4.h),
              Container(
                height: 3,
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shimmer placeholder for store cover image (loading state)
class _StoreCoverShimmer extends StatelessWidget {
  final double height;

  const _StoreCoverShimmer({required this.height});

  @override
  Widget build(BuildContext context) {
    final shimmerColors = AppShimmer.colors(context);
    return AppShimmer.pattern(
      context: context,
      pattern: ShimmerAnimationPattern.shimmerLtr,
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(color: shimmerColors.skeleton),
      ),
    );
  }
}

/// Shimmer placeholder for store info header (loading state).
/// Layout matches [StoreMenuListStoreInfoHeaderWidget]: row1 = name + chevron | heart, row2 = star + rating | delivery | distance.
class _StoreInfoHeaderShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final shimmerColors = AppShimmer.colors(context);
    return AppShimmer.pattern(
      context: context,
      pattern: ShimmerAnimationPattern.shimmerLtr,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 0.h, 16.w, 8.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Row 1: store name (h5, max 2 lines) + chevron 16.sp, heart 20.sp with top 2.h
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Container(
                          height: 24.h,
                          decoration: BoxDecoration(
                            color: shimmerColors.skeleton,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Container(
                          width: 16.w,
                          height: 16.h,
                          decoration: BoxDecoration(
                            color: shimmerColors.skeleton,
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 2.h),
                  child: Container(
                    width: 20.w,
                    height: 20.h,
                    decoration: BoxDecoration(
                      color: shimmerColors.skeleton,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
              ],
            ),
            // Row 2: star 14.sp, gap 2.w, rating, gap 8.w, delivery, gap 8.w, distance
            SizedBox(height: 6.h),
            Row(
              children: [
                Container(
                  width: 14.w,
                  height: 14.h,
                  decoration: BoxDecoration(
                    color: shimmerColors.skeleton,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(width: 2.w),
                Container(
                  height: 14.h,
                  width: 44.w,
                  decoration: BoxDecoration(
                    color: shimmerColors.skeleton,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  height: 14.h,
                  width: 32.w,
                  decoration: BoxDecoration(
                    color: shimmerColors.skeleton,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  height: 14.h,
                  width: 75.w,
                  decoration: BoxDecoration(
                    color: shimmerColors.skeleton,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer placeholder for topic bar (loading state).
/// Height and padding match [_TopicBarDelegate]: barHeight = 2.h + 32.h, padding bottom 2.h, bottom border.
class _TopicBarShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final shimmerColors = AppShimmer.colors(context);
    final topicBarHeight = 2.h + 32.h;
    final chipHeight = 28.h;
    return Container(
      height: topicBarHeight,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(bottom: BorderSide(color: Colors.grey[300]!, width: 1)),
      ),
      padding: EdgeInsets.only(bottom: 2.h),
      alignment: Alignment.bottomLeft,
      child: AppShimmer.pattern(
        context: context,
        pattern: ShimmerAnimationPattern.shimmerLtr,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 8.h),
          child: Row(
            children: [
              ...List.generate(
                5,
                (i) => Padding(
                  padding: EdgeInsets.only(right: i < 4 ? 16.w : 0),
                  child: Container(
                    height: chipHeight,
                    width: 56.w,
                    decoration: BoxDecoration(
                      color: shimmerColors.skeleton,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Store cover image, full width, aspect ratio 5:2.2
class _StoreCoverImage extends StatelessWidget {
  final String? imageUrl;

  const _StoreCoverImage({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholderColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final iconColor = isDark ? Colors.grey[600]! : Colors.grey[400]!;

    final resolvedUrl = resolveMediaUrl(imageUrl);
    if (resolvedUrl == null || resolvedUrl.isEmpty) {
      return Container(
        width: double.infinity,
        color: placeholderColor,
        child: Center(child: Icon(Icons.store, color: iconColor, size: 48)),
      );
    }

    return Image.network(
      resolvedUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: double.infinity,
          color: placeholderColor,
          child: Center(
            child: Icon(Icons.broken_image, color: iconColor, size: 48),
          ),
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: double.infinity,
          color: placeholderColor,
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
              strokeWidth: 2,
            ),
          ),
        );
      },
    );
  }
}
