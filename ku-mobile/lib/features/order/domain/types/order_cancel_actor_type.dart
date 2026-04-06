/// Who is cancelling the order (maps to API query/body `type`: store | rider).
enum OrderCancelActorType {
  store('store'),
  rider('rider');

  const OrderCancelActorType(this.apiValue);
  final String apiValue;
}
