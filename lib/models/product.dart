class Product {
  String sku;
  String name;
  String category;
  int quantity;
  int reorderLevel;
  double price;
  String supplier;
  String location;
  String unit;

  Product({
    required this.sku,
    required this.name,
    required this.category,
    required this.quantity,
    this.reorderLevel = 20,
    required this.price,
    this.supplier = '',
    this.location = '',
    this.unit = 'pcs',
  });

  String get stockStatus {
    if (quantity == 0) return 'Out of Stock';
    if (quantity <= reorderLevel) return 'Low Stock';
    return 'In Stock';
  }

  double get totalValue => quantity * price;

  Product copyWith({
    String? sku,
    String? name,
    String? category,
    int? quantity,
    int? reorderLevel,
    double? price,
    String? supplier,
    String? location,
    String? unit,
  }) => Product(
        sku: sku ?? this.sku,
        name: name ?? this.name,
        category: category ?? this.category,
        quantity: quantity ?? this.quantity,
        reorderLevel: reorderLevel ?? this.reorderLevel,
        price: price ?? this.price,
        supplier: supplier ?? this.supplier,
        location: location ?? this.location,
        unit: unit ?? this.unit,
      );
}
