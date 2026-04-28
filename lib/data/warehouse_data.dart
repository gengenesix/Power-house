import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../models/shipment.dart';
import '../models/supplier.dart';

class SearchResult {
  final String type; // 'Product', 'Order', 'Shipment'
  final String title;
  final String? subtitle;
  const SearchResult({required this.type, required this.title, this.subtitle});
}

class WarehouseData extends ChangeNotifier {
  static final WarehouseData instance = WarehouseData._();
  WarehouseData._() {
    _init();
  }

  List<Product> products = [];
  List<Order> orders = [];
  List<Shipment> shipments = [];
  List<Supplier> suppliers = [];

  // ── Init ──────────────────────────────────────────────────────────────────

  void _init() {
    _initSuppliers();
    _initProducts();
    _initOrders();
    _initShipments();
  }

  void _initSuppliers() {
    suppliers = [
      Supplier(id: 'SUP-001', name: 'Promasidor Ghana Ltd', contactPerson: 'Kwame Mensah', email: 'kwame@promasidor.com.gh', phone: '+233 30 277 8800', address: 'Tema Industrial Area, Accra', category: 'Food & Beverages'),
      Supplier(id: 'SUP-002', name: 'Nestle Ghana Ltd', contactPerson: 'Abena Asante', email: 'abena@nestle.com.gh', phone: '+233 30 221 3300', address: 'Spintex Road, Accra', category: 'Food & Beverages'),
      Supplier(id: 'SUP-003', name: 'Unilever Ghana Ltd', contactPerson: 'Kofi Boateng', email: 'kofi@unilever.com.gh', phone: '+233 30 277 5500', address: 'Achimota, Accra', category: 'Household Products'),
      Supplier(id: 'SUP-004', name: 'Kasapreko Co. Ltd', contactPerson: 'Ama Sarpong', email: 'ama@kasapreko.com', phone: '+233 30 250 6600', address: 'Spintex Road, Accra', category: 'Beverages'),
      Supplier(id: 'SUP-005', name: 'Accra Brewery Ltd', contactPerson: 'Yaw Darko', email: 'yaw@accrabrewery.com', phone: '+233 30 222 7700', address: 'Ring Road Central, Accra', category: 'Beverages'),
      Supplier(id: 'SUP-006', name: 'Fan Milk Ghana Ltd', contactPerson: 'Efua Owusu', email: 'efua@fanmilk.com.gh', phone: '+233 30 278 9900', address: 'Dzorwulu, Accra', category: 'Food & Beverages'),
      Supplier(id: 'SUP-007', name: 'Nasco Ghana Ltd', contactPerson: 'Kojo Antwi', email: 'kojo@nasco.com.gh', phone: '+233 30 221 4400', address: 'North Industrial Area, Accra', category: 'Food & Beverages'),
      Supplier(id: 'SUP-008', name: 'Decad Electronics Ltd', contactPerson: 'Fiifi Acheampong', email: 'fiifi@decad.com.gh', phone: '+233 30 266 1100', address: 'Osu, Accra', category: 'Electronics'),
    ];
  }

  void _initProducts() {
    products = [
      // ── Food & Beverages ──────────────────────────────────────────────────
      Product(sku: 'FBV-001', name: 'Indomie Chicken Flavour (5-pack)', category: 'Food & Beverages', quantity: 450, reorderLevel: 80, price: 15.50, supplier: 'Promasidor Ghana Ltd', location: 'A1-01', unit: 'Pack'),
      Product(sku: 'FBV-002', name: 'Indomie Onion Chicken (5-pack)', category: 'Food & Beverages', quantity: 380, reorderLevel: 80, price: 15.50, supplier: 'Promasidor Ghana Ltd', location: 'A1-02', unit: 'Pack'),
      Product(sku: 'FBV-003', name: 'Milo Chocolate Drink 400g', category: 'Food & Beverages', quantity: 280, reorderLevel: 50, price: 52.00, supplier: 'Nestle Ghana Ltd', location: 'A2-01', unit: 'Tin'),
      Product(sku: 'FBV-004', name: 'Milo Energy Bars (6-pack)', category: 'Food & Beverages', quantity: 190, reorderLevel: 40, price: 24.00, supplier: 'Nestle Ghana Ltd', location: 'A2-02', unit: 'Pack'),
      Product(sku: 'FBV-005', name: 'Nescafé Classic 200g', category: 'Food & Beverages', quantity: 165, reorderLevel: 30, price: 48.00, supplier: 'Nestle Ghana Ltd', location: 'A2-03', unit: 'Jar'),
      Product(sku: 'FBV-006', name: 'Cowbell Coffee Creamer 400g', category: 'Food & Beverages', quantity: 320, reorderLevel: 60, price: 35.00, supplier: 'Promasidor Ghana Ltd', location: 'A2-04', unit: 'Tin'),
      Product(sku: 'FBV-007', name: 'Nasco Cornflakes 500g', category: 'Food & Beverages', quantity: 210, reorderLevel: 40, price: 38.00, supplier: 'Nasco Ghana Ltd', location: 'A3-01', unit: 'Box'),
      Product(sku: 'FBV-008', name: 'Blue Band Margarine 500g', category: 'Food & Beverages', quantity: 390, reorderLevel: 70, price: 28.00, supplier: 'Unilever Ghana Ltd', location: 'A3-02', unit: 'Tub'),
      Product(sku: 'FBV-009', name: 'Gino Tomato Mix 70g', category: 'Food & Beverages', quantity: 1200, reorderLevel: 200, price: 4.50, supplier: 'Promasidor Ghana Ltd', location: 'A4-01', unit: 'Sachet'),
      Product(sku: 'FBV-010', name: 'Melanie Tomato Paste 70g', category: 'Food & Beverages', quantity: 980, reorderLevel: 200, price: 4.00, supplier: 'Promasidor Ghana Ltd', location: 'A4-02', unit: 'Sachet'),
      Product(sku: 'FBV-011', name: "Mama's Kitchen Palm Oil 1L", category: 'Food & Beverages', quantity: 420, reorderLevel: 80, price: 25.00, supplier: 'Promasidor Ghana Ltd', location: 'A4-03', unit: 'Bottle'),
      Product(sku: 'FBV-012', name: 'Tropiway Plantain Fufu Flour 1kg', category: 'Food & Beverages', quantity: 18, reorderLevel: 30, price: 32.00, supplier: 'Promasidor Ghana Ltd', location: 'A5-01', unit: 'Pack'),
      Product(sku: 'FBV-013', name: 'Bel Aqua Still Water 1.5L', category: 'Food & Beverages', quantity: 840, reorderLevel: 150, price: 8.50, supplier: 'Promasidor Ghana Ltd', location: 'A5-02', unit: 'Bottle'),
      Product(sku: 'FBV-014', name: 'Voltic Pure Water (30-pack)', category: 'Food & Beverages', quantity: 620, reorderLevel: 100, price: 12.00, supplier: 'Nestle Ghana Ltd', location: 'A5-03', unit: 'Pack'),
      // ── Beverages ─────────────────────────────────────────────────────────
      Product(sku: 'BEV-001', name: 'Club Beer Bottles (24-pack)', category: 'Beverages', quantity: 85, reorderLevel: 20, price: 195.00, supplier: 'Accra Brewery Ltd', location: 'B1-01', unit: 'Crate'),
      Product(sku: 'BEV-002', name: 'Star Beer Bottles (24-pack)', category: 'Beverages', quantity: 72, reorderLevel: 20, price: 185.00, supplier: 'Accra Brewery Ltd', location: 'B1-02', unit: 'Crate'),
      Product(sku: 'BEV-003', name: 'Guinness Extra Stout (24-pack)', category: 'Beverages', quantity: 60, reorderLevel: 15, price: 210.00, supplier: 'Accra Brewery Ltd', location: 'B1-03', unit: 'Crate'),
      Product(sku: 'BEV-004', name: 'Alvaro Pear Drink (24-can)', category: 'Beverages', quantity: 95, reorderLevel: 20, price: 168.00, supplier: 'Accra Brewery Ltd', location: 'B1-04', unit: 'Crate'),
      Product(sku: 'BEV-005', name: 'Kasapreko Alomo Bitters 200ml', category: 'Beverages', quantity: 180, reorderLevel: 40, price: 22.00, supplier: 'Kasapreko Co. Ltd', location: 'B2-01', unit: 'Bottle'),
      Product(sku: 'BEV-006', name: 'Kasapreko Papaye Cocktail 275ml', category: 'Beverages', quantity: 240, reorderLevel: 50, price: 18.00, supplier: 'Kasapreko Co. Ltd', location: 'B2-02', unit: 'Bottle'),
      // ── Household Products ────────────────────────────────────────────────
      Product(sku: 'HHP-001', name: 'Sunlight Dish Soap 750ml', category: 'Household Products', quantity: 480, reorderLevel: 80, price: 28.00, supplier: 'Unilever Ghana Ltd', location: 'C1-01', unit: 'Bottle'),
      Product(sku: 'HHP-002', name: 'Omo Washing Powder 1kg', category: 'Household Products', quantity: 320, reorderLevel: 60, price: 45.00, supplier: 'Unilever Ghana Ltd', location: 'C1-02', unit: 'Pack'),
      Product(sku: 'HHP-003', name: 'Ariel Detergent 500g', category: 'Household Products', quantity: 12, reorderLevel: 50, price: 32.00, supplier: 'Unilever Ghana Ltd', location: 'C1-03', unit: 'Pack'),
      Product(sku: 'HHP-004', name: 'Key Soap 400g Bar', category: 'Household Products', quantity: 640, reorderLevel: 100, price: 8.00, supplier: 'Unilever Ghana Ltd', location: 'C2-01', unit: 'Bar'),
      Product(sku: 'HHP-005', name: 'Dettol Antiseptic Liquid 500ml', category: 'Household Products', quantity: 175, reorderLevel: 35, price: 55.00, supplier: 'Unilever Ghana Ltd', location: 'C2-02', unit: 'Bottle'),
      Product(sku: 'HHP-006', name: 'Harpic Toilet Cleaner 500ml', category: 'Household Products', quantity: 210, reorderLevel: 40, price: 38.00, supplier: 'Unilever Ghana Ltd', location: 'C2-03', unit: 'Bottle'),
      // ── Personal Care ─────────────────────────────────────────────────────
      Product(sku: 'PCA-001', name: 'Movit Petroleum Jelly 250ml', category: 'Personal Care', quantity: 360, reorderLevel: 60, price: 18.00, supplier: 'Unilever Ghana Ltd', location: 'D1-01', unit: 'Jar'),
      Product(sku: 'PCA-002', name: "Fair & White Body Lotion 500ml", category: 'Personal Care', quantity: 130, reorderLevel: 25, price: 85.00, supplier: 'Unilever Ghana Ltd', location: 'D1-02', unit: 'Bottle'),
      Product(sku: 'PCA-003', name: 'Pears Baby Powder 200g', category: 'Personal Care', quantity: 195, reorderLevel: 40, price: 35.00, supplier: 'Unilever Ghana Ltd', location: 'D1-03', unit: 'Tin'),
      Product(sku: 'PCA-004', name: 'Lux Beauty Soap (4-pack)', category: 'Personal Care', quantity: 450, reorderLevel: 80, price: 22.00, supplier: 'Unilever Ghana Ltd', location: 'D1-04', unit: 'Pack'),
      Product(sku: 'PCA-005', name: 'Close-Up Toothpaste 150ml', category: 'Personal Care', quantity: 380, reorderLevel: 70, price: 18.00, supplier: 'Unilever Ghana Ltd', location: 'D2-01', unit: 'Tube'),
      // ── Electronics ───────────────────────────────────────────────────────
      Product(sku: 'ELE-001', name: 'Syinix 43" FHD Smart TV', category: 'Electronics', quantity: 12, reorderLevel: 5, price: 2850.00, supplier: 'Decad Electronics Ltd', location: 'E1-01', unit: 'Unit'),
      Product(sku: 'ELE-002', name: 'Nexus Power Strip 4-Outlet', category: 'Electronics', quantity: 64, reorderLevel: 15, price: 85.00, supplier: 'Decad Electronics Ltd', location: 'E1-02', unit: 'Unit'),
      Product(sku: 'ELE-003', name: 'Transcend 32GB Flash Drive', category: 'Electronics', quantity: 89, reorderLevel: 20, price: 72.00, supplier: 'Decad Electronics Ltd', location: 'E1-03', unit: 'Unit'),
      // ── Textiles ──────────────────────────────────────────────────────────
      Product(sku: 'TXT-001', name: 'Kente Print Fabric (2 yards)', category: 'Textiles', quantity: 48, reorderLevel: 10, price: 145.00, supplier: 'Promasidor Ghana Ltd', location: 'F1-01', unit: 'Roll'),
      Product(sku: 'TXT-002', name: 'Ankara Print Fabric (2 yards)', category: 'Textiles', quantity: 73, reorderLevel: 15, price: 85.00, supplier: 'Promasidor Ghana Ltd', location: 'F1-02', unit: 'Roll'),
    ];
  }

  void _initOrders() {
    orders = [
      Order(id: '#PH-2847', customer: 'Melcom Supermarket', contact: '+233 30 222 5566', address: 'Accra Mall, Accra', items: [OrderItem(sku: 'FBV-001', productName: 'Indomie Chicken Flavour (5-pack)', qty: 50, unitPrice: 15.50), OrderItem(sku: 'FBV-003', productName: 'Milo Chocolate Drink 400g', qty: 20, unitPrice: 52.00), OrderItem(sku: 'HHP-001', productName: 'Sunlight Dish Soap 750ml', qty: 30, unitPrice: 28.00)], status: 'Shipped', createdAt: DateTime.now().subtract(const Duration(hours: 5))),
      Order(id: '#PH-2846', customer: 'Palace Hypermarket', contact: '+233 30 277 3344', address: 'Osu, Accra', items: [OrderItem(sku: 'BEV-001', productName: 'Club Beer Bottles (24-pack)', qty: 10, unitPrice: 195.00), OrderItem(sku: 'BEV-002', productName: 'Star Beer Bottles (24-pack)', qty: 8, unitPrice: 185.00)], status: 'Processing', createdAt: DateTime.now().subtract(const Duration(hours: 9))),
      Order(id: '#PH-2845', customer: 'Koala Shopping Center', contact: '+233 24 445 5566', address: 'East Legon, Accra', items: [OrderItem(sku: 'FBV-009', productName: 'Gino Tomato Mix 70g', qty: 200, unitPrice: 4.50), OrderItem(sku: 'FBV-010', productName: 'Melanie Tomato Paste 70g', qty: 150, unitPrice: 4.00), OrderItem(sku: 'FBV-008', productName: 'Blue Band Margarine 500g', qty: 60, unitPrice: 28.00)], status: 'Pending', createdAt: DateTime.now().subtract(const Duration(days: 1))),
      Order(id: '#PH-2844', customer: 'MaxMart Ghana', contact: '+233 26 677 8899', address: 'Tema, Greater Accra', items: [OrderItem(sku: 'HHP-002', productName: 'Omo Washing Powder 1kg', qty: 40, unitPrice: 45.00), OrderItem(sku: 'HHP-003', productName: 'Ariel Detergent 500g', qty: 35, unitPrice: 32.00), OrderItem(sku: 'PCA-004', productName: 'Lux Beauty Soap (4-pack)', qty: 50, unitPrice: 22.00)], status: 'Delivered', createdAt: DateTime.now().subtract(const Duration(days: 3))),
      Order(id: '#PH-2843', customer: 'Accra Mall FoodCourt', contact: '+233 30 233 1122', address: 'Accra Mall, Spintex Road', items: [OrderItem(sku: 'FBV-013', productName: 'Bel Aqua Still Water 1.5L', qty: 200, unitPrice: 8.50), OrderItem(sku: 'FBV-014', productName: 'Voltic Pure Water (30-pack)', qty: 100, unitPrice: 12.00)], status: 'Pending', createdAt: DateTime.now().subtract(const Duration(days: 2))),
      Order(id: '#PH-2842', customer: 'Franke Restaurant Accra', contact: '+233 50 112 3344', address: 'Airport City, Accra', items: [OrderItem(sku: 'BEV-005', productName: 'Kasapreko Alomo Bitters 200ml', qty: 30, unitPrice: 22.00), OrderItem(sku: 'BEV-006', productName: 'Kasapreko Papaye Cocktail 275ml', qty: 40, unitPrice: 18.00)], status: 'Shipped', createdAt: DateTime.now().subtract(const Duration(days: 3))),
      Order(id: '#PH-2841', customer: 'KFC Ghana Ltd', contact: '+233 30 267 4455', address: 'Dzorwulu, Accra', items: [OrderItem(sku: 'FBV-011', productName: "Mama's Kitchen Palm Oil 1L", qty: 60, unitPrice: 25.00), OrderItem(sku: 'FBV-006', productName: 'Cowbell Coffee Creamer 400g', qty: 25, unitPrice: 35.00)], status: 'Delivered', createdAt: DateTime.now().subtract(const Duration(days: 5))),
      Order(id: '#PH-2840', customer: 'Papaye Fast Food', contact: '+233 24 500 0066', address: 'Oxford Street, Osu, Accra', items: [OrderItem(sku: 'ELE-001', productName: 'Syinix 43" FHD Smart TV', qty: 2, unitPrice: 2850.00)], status: 'Processing', createdAt: DateTime.now().subtract(const Duration(days: 4))),
      Order(id: '#PH-2839', customer: 'Nana Ama Enterprises', contact: '+233 54 777 8899', address: 'Kumasi Central Market', items: [OrderItem(sku: 'TXT-001', productName: 'Kente Print Fabric (2 yards)', qty: 20, unitPrice: 145.00), OrderItem(sku: 'TXT-002', productName: 'Ankara Print Fabric (2 yards)', qty: 30, unitPrice: 85.00)], status: 'Delivered', createdAt: DateTime.now().subtract(const Duration(days: 6))),
      Order(id: '#PH-2838', customer: 'Kwame Asante Trading', contact: '+233 27 334 5566', address: 'Kejetia Market, Kumasi', items: [OrderItem(sku: 'PCA-001', productName: 'Movit Petroleum Jelly 250ml', qty: 50, unitPrice: 18.00), OrderItem(sku: 'PCA-002', productName: "Fair & White Body Lotion 500ml", qty: 20, unitPrice: 85.00), OrderItem(sku: 'PCA-005', productName: 'Close-Up Toothpaste 150ml', qty: 60, unitPrice: 18.00)], status: 'Shipped', createdAt: DateTime.now().subtract(const Duration(days: 7))),
      Order(id: '#PH-2837', customer: 'Game Stores Ghana', contact: '+233 30 278 2233', address: 'Accra Mall, Spintex Road', items: [OrderItem(sku: 'ELE-002', productName: 'Nexus Power Strip 4-Outlet', qty: 20, unitPrice: 85.00), OrderItem(sku: 'ELE-003', productName: 'Transcend 32GB Flash Drive', qty: 30, unitPrice: 72.00)], status: 'Cancelled', createdAt: DateTime.now().subtract(const Duration(days: 8))),
      Order(id: '#PH-2836', customer: 'Shoprite Ghana', contact: '+233 30 266 7788', address: 'Accra Mall, Spintex Road', items: [OrderItem(sku: 'FBV-007', productName: 'Nasco Cornflakes 500g', qty: 80, unitPrice: 38.00), OrderItem(sku: 'FBV-005', productName: 'Nescafé Classic 200g', qty: 40, unitPrice: 48.00), OrderItem(sku: 'HHP-004', productName: 'Key Soap 400g Bar', qty: 100, unitPrice: 8.00)], status: 'Delivered', createdAt: DateTime.now().subtract(const Duration(days: 10))),
    ];
  }

  void _initShipments() {
    shipments = [
      Shipment(id: '#SH-0847', orderId: '#PH-2847', carrier: 'GIG Logistics', trackingNumber: 'GIG-4829-ACR', destination: 'Accra Mall, Accra', status: 'In Transit', createdAt: DateTime.now().subtract(const Duration(hours: 4)), estimatedDelivery: DateTime.now().add(const Duration(hours: 8))),
      Shipment(id: '#SH-0842', orderId: '#PH-2842', carrier: 'DHL Ghana', trackingNumber: 'DHL-7841-ACR', destination: 'Airport City, Accra', status: 'Out for Delivery', createdAt: DateTime.now().subtract(const Duration(days: 2)), estimatedDelivery: DateTime.now().add(const Duration(hours: 2))),
      Shipment(id: '#SH-0841', orderId: '#PH-2841', carrier: 'Nana Express', trackingNumber: 'NE-3320-ACR', destination: 'Dzorwulu, Accra', status: 'Delivered', createdAt: DateTime.now().subtract(const Duration(days: 5)), estimatedDelivery: DateTime.now().subtract(const Duration(days: 4))),
      Shipment(id: '#SH-0840', orderId: '#PH-2840', carrier: 'Speedaf Express', trackingNumber: 'SPD-9934-ACR', destination: 'Dzorwulu, Accra', status: 'Preparing', createdAt: DateTime.now().subtract(const Duration(hours: 3)), estimatedDelivery: DateTime.now().add(const Duration(days: 2))),
      Shipment(id: '#SH-0839', orderId: '#PH-2839', carrier: 'Ghana Post', trackingNumber: 'GP-5512-KUM', destination: 'Kumasi Central Market', status: 'Delivered', createdAt: DateTime.now().subtract(const Duration(days: 5)), estimatedDelivery: DateTime.now().subtract(const Duration(days: 3))),
      Shipment(id: '#SH-0838', orderId: '#PH-2838', carrier: 'GIG Logistics', trackingNumber: 'GIG-6671-KUM', destination: 'Kejetia Market, Kumasi', status: 'In Transit', createdAt: DateTime.now().subtract(const Duration(days: 6)), estimatedDelivery: DateTime.now().add(const Duration(days: 1))),
      Shipment(id: '#SH-0836', orderId: '#PH-2836', carrier: 'Fedex Ghana', trackingNumber: 'FDX-2245-ACR', destination: 'Accra Mall, Spintex Road', status: 'Delivered', createdAt: DateTime.now().subtract(const Duration(days: 9)), estimatedDelivery: DateTime.now().subtract(const Duration(days: 8))),
      Shipment(id: '#SH-0846', orderId: '#PH-2846', carrier: 'DHL Ghana', trackingNumber: 'DHL-8820-OSU', destination: 'Osu, Accra', status: 'Preparing', createdAt: DateTime.now().subtract(const Duration(hours: 2)), estimatedDelivery: DateTime.now().add(const Duration(days: 1))),
    ];
  }

  // ── Products CRUD ─────────────────────────────────────────────────────────

  void addProduct(Product p) {
    products.add(p);
    notifyListeners();
  }

  void updateProduct(Product updated) {
    final i = products.indexWhere((p) => p.sku == updated.sku);
    if (i != -1) { products[i] = updated; notifyListeners(); }
  }

  void deleteProduct(String sku) {
    products.removeWhere((p) => p.sku == sku);
    notifyListeners();
  }

  void adjustStock(String sku, int delta) {
    final i = products.indexWhere((p) => p.sku == sku);
    if (i != -1) {
      products[i].quantity = (products[i].quantity + delta).clamp(0, 999999);
      notifyListeners();
    }
  }

  String generateSku(String category) {
    final prefix = switch (category) {
      'Food & Beverages' => 'FBV',
      'Beverages' => 'BEV',
      'Household Products' => 'HHP',
      'Personal Care' => 'PCA',
      'Electronics' => 'ELE',
      'Textiles' => 'TXT',
      _ => 'GEN',
    };
    final existing = products.where((p) => p.sku.startsWith(prefix)).length + 1;
    return '$prefix-${existing.toString().padLeft(3, '0')}';
  }

  // ── Orders CRUD ───────────────────────────────────────────────────────────

  void addOrder(Order o) {
    orders.insert(0, o);
    notifyListeners();
  }

  void updateOrderStatus(String id, String status) {
    final i = orders.indexWhere((o) => o.id == id);
    if (i != -1) { orders[i].status = status; notifyListeners(); }
  }

  void deleteOrder(String id) {
    orders.removeWhere((o) => o.id == id);
    notifyListeners();
  }

  String nextOrderId() {
    if (orders.isEmpty) return '#PH-0001';
    final nums = orders.map((o) => int.tryParse(o.id.replaceAll('#PH-', '')) ?? 0);
    return '#PH-${(nums.reduce((a, b) => a > b ? a : b) + 1).toString().padLeft(4, '0')}';
  }

  // ── Shipments CRUD ────────────────────────────────────────────────────────

  void addShipment(Shipment s) {
    shipments.insert(0, s);
    notifyListeners();
  }

  void updateShipmentStatus(String id, String status) {
    final i = shipments.indexWhere((s) => s.id == id);
    if (i != -1) { shipments[i].status = status; notifyListeners(); }
  }

  String nextShipmentId() {
    if (shipments.isEmpty) return '#SH-0001';
    final nums = shipments.map((s) => int.tryParse(s.id.replaceAll('#SH-', '')) ?? 0);
    return '#SH-${(nums.reduce((a, b) => a > b ? a : b) + 1).toString().padLeft(4, '0')}';
  }

  // ── Suppliers CRUD ────────────────────────────────────────────────────────

  void addSupplier(Supplier s) {
    suppliers.add(s);
    notifyListeners();
  }

  void updateSupplier(Supplier updated) {
    final i = suppliers.indexWhere((s) => s.id == updated.id);
    if (i != -1) { suppliers[i] = updated; notifyListeners(); }
  }

  void toggleSupplierActive(String id) {
    final i = suppliers.indexWhere((s) => s.id == id);
    if (i != -1) { suppliers[i].active = !suppliers[i].active; notifyListeners(); }
  }

  String nextSupplierId() {
    if (suppliers.isEmpty) return 'SUP-001';
    final nums = suppliers.map((s) => int.tryParse(s.id.replaceAll('SUP-', '')) ?? 0);
    return 'SUP-${(nums.reduce((a, b) => a > b ? a : b) + 1).toString().padLeft(3, '0')}';
  }

  void resetToDefaults() {
    products = [];
    orders = [];
    shipments = [];
    suppliers = [];
    _init();
    notifyListeners();
  }

  // ── Search ────────────────────────────────────────────────────────────────

  List<SearchResult> search(String query) {
    if (query.trim().isEmpty) return [];
    final q = query.toLowerCase();
    final results = <SearchResult>[];
    for (final p in products) {
      if (p.name.toLowerCase().contains(q) || p.sku.toLowerCase().contains(q) || p.category.toLowerCase().contains(q)) {
        results.add(SearchResult(type: 'Product', title: p.name, subtitle: '${p.sku} · ${p.category} · ${p.stockStatus}'));
      }
    }
    for (final o in orders) {
      if (o.id.toLowerCase().contains(q) || o.customer.toLowerCase().contains(q)) {
        results.add(SearchResult(type: 'Order', title: '${o.id} — ${o.customer}', subtitle: '${o.totalItems} items · GHS ${o.total.toStringAsFixed(2)} · ${o.status}'));
      }
    }
    for (final s in shipments) {
      if (s.id.toLowerCase().contains(q) || s.trackingNumber.toLowerCase().contains(q) || s.destination.toLowerCase().contains(q)) {
        results.add(SearchResult(type: 'Shipment', title: '${s.id} · ${s.carrier}', subtitle: '${s.trackingNumber} → ${s.destination} · ${s.status}'));
      }
    }
    return results.take(12).toList();
  }

  // ── Stats ─────────────────────────────────────────────────────────────────

  int get totalSkus => products.length;
  int get pendingOrders => orders.where((o) => o.status == 'Pending').length;
  int get processingOrders => orders.where((o) => o.status == 'Processing').length;
  int get shippedToday => shipments.where((s) => s.status == 'In Transit' || s.status == 'Out for Delivery').length;
  int get lowStockCount => products.where((p) => p.stockStatus == 'Low Stock' || p.stockStatus == 'Out of Stock').length;
  double get totalInventoryValue => products.fold(0.0, (s, p) => s + p.totalValue);

  Map<String, double> get valueByCategory {
    final map = <String, double>{};
    for (final p in products) {
      map[p.category] = (map[p.category] ?? 0) + p.totalValue;
    }
    return map;
  }

  // ── CSV Export ────────────────────────────────────────────────────────────

  String inventoryCsv() {
    final sb = StringBuffer();
    sb.writeln('SKU,Product Name,Category,Quantity,Unit,Price (GHS),Total Value (GHS),Reorder Level,Status,Supplier,Location');
    for (final p in products) {
      sb.writeln('${p.sku},"${p.name}",${p.category},${p.quantity},${p.unit},${p.price.toStringAsFixed(2)},${p.totalValue.toStringAsFixed(2)},${p.reorderLevel},${p.stockStatus},"${p.supplier}",${p.location}');
    }
    return sb.toString();
  }

  String ordersCsv() {
    final sb = StringBuffer();
    sb.writeln('Order ID,Customer,Contact,Items,Total (GHS),Status,Date');
    for (final o in orders) {
      final items = o.items.map((i) => '${i.qty}x ${i.productName}').join('; ');
      final date = '${o.createdAt.day}/${o.createdAt.month}/${o.createdAt.year}';
      sb.writeln('${o.id},"${o.customer}","${o.contact}","$items",${o.total.toStringAsFixed(2)},${o.status},$date');
    }
    return sb.toString();
  }

  String lowStockCsv() {
    final sb = StringBuffer();
    sb.writeln('SKU,Product Name,Category,Current Stock,Reorder Level,Deficit,Price (GHS)');
    for (final p in products.where((p) => p.stockStatus != 'In Stock')) {
      final deficit = (p.reorderLevel - p.quantity).clamp(0, 999999);
      sb.writeln('${p.sku},"${p.name}",${p.category},${p.quantity},${p.reorderLevel},$deficit,${p.price.toStringAsFixed(2)}');
    }
    return sb.toString();
  }
}
