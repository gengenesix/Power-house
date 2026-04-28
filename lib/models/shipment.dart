class Shipment {
  final String id;
  String orderId;
  String carrier;
  String trackingNumber;
  String destination;
  String status;
  final DateTime createdAt;
  DateTime? estimatedDelivery;
  String notes;

  Shipment({
    required this.id,
    required this.orderId,
    required this.carrier,
    required this.trackingNumber,
    required this.destination,
    this.status = 'Preparing',
    required this.createdAt,
    this.estimatedDelivery,
    this.notes = '',
  });
}
