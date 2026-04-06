import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/features/order/presentation/controllers/rider_finding_socket_controller.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_finding/rider_order_finding_app_bar_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_finding/rider_order_finding_body_widget.dart';

/// Page for riders to view and accept orders in finding status.
/// List is from [job_offer] socket events only (no pagination); state is cleared when entering.
class RiderOrderFindingPage extends ConsumerWidget {
  const RiderOrderFindingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final socketState = ref.watch(riderFindingSocketControllerProvider);

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: RiderOrderFindingAppBarWidget(
        todayEarnings: 1658.86,
        acceptCredit: 300,
        onStopPressed: () {
          ref
              .read(riderFindingSocketControllerProvider.notifier)
              .leaveRiderPool();
          if (context.mounted) context.pop();
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (socketState.riderPoolJoinError != null)
            Material(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        socketState.riderPoolJoinError!,
                        style: TextStyle(
                          color:
                              Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      color: Theme.of(context).colorScheme.onErrorContainer,
                      onPressed: () {
                        ref
                            .read(riderFindingSocketControllerProvider.notifier)
                            .clearRiderPoolJoinError();
                      },
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: RiderOrderFindingBodyWidget(
              offeredOrders: socketState.offeredOrders
                  .where((o) => !socketState.isOfferExpired(o.orderId))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
