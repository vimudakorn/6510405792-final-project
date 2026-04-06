/// A selectable cancel reason from GET .../cancel/behavior/options.
class OrderCancelBehaviorOption {
  const OrderCancelBehaviorOption({
    required this.code,
    required this.title,
  });

  final String code;
  final String title;
}
