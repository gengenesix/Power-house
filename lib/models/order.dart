class OrderItem {
  String sku;
  String productName;
  int qty;
  double unitPrice;

  OrderItem({
    required this.sku,
    required this.productName,
    required this.qty,
    required this.unitPrice,
  });

  double get subtotal => qty * unitPrice;
}

class Order {
  final String id;
  String customer;
  String contact;
  String address;
  List<OrderItem> items;
  String status;
  final DateTime createdAt;
  String notes;

  Order({
    required this.id,
    required this.customer,
    this.contact = '',
    this.address = '',
    required this.items,
    this.status = 'Pending',
    required this.createdAt,
    this.notes = '',
  });

  double get total => items.fold(0.0, (s, i) => s + i.subtotal);
  int get totalItems => items.fold(0, (s, i) => s + i.qty);
}
