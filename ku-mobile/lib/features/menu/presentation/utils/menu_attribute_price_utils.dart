import 'package:mobile_app/features/menu/domain/entities/menu.dart';

/// Sum of option prices for each attribute value the user selected on [menu].
double sumSelectedAttributePrices(Menu menu, Map<int, Set<int>> selected) {
  if (menu.menuAttributes == null) return 0;
  double sum = 0;
  for (final attr in menu.menuAttributes!) {
    final valueIds = selected[attr.attributeId] ?? {};
    for (final v in attr.attributeValues) {
      if (valueIds.contains(v.attributeValueId)) sum += v.price;
    }
  }
  return sum;
}
