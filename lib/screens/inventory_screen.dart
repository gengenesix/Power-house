import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/warehouse_data.dart';
import '../models/product.dart';
import '../widgets/ph_widgets.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _search = '';
  String _categoryFilter = 'All';
  String _statusFilter = 'All';
  int _page = 0;
  static const _perPage = 12;

  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Product> get _filtered {
    final data = WarehouseData.instance;
    return data.products.where((p) {
      final matchSearch = _search.isEmpty || p.name.toLowerCase().contains(_search) || p.sku.toLowerCase().contains(_search) || p.supplier.toLowerCase().contains(_search);
      final matchCat = _categoryFilter == 'All' || p.category == _categoryFilter;
      final matchStatus = _statusFilter == 'All' || p.stockStatus == _statusFilter;
      return matchSearch && matchCat && matchStatus;
    }).toList();
  }

  List<String> get _categories => ['All', ...{...WarehouseData.instance.products.map((p) => p.category)}];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: WarehouseData.instance,
      builder: (context, _) {
        final filtered = _filtered;
        final totalPages = (filtered.length / _perPage).ceil().clamp(1, 9999);
        if (_page >= totalPages) _page = totalPages - 1;
        final pageItems = filtered.skip(_page * _perPage).take(_perPage).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            _statsRow(),
            _filterRow(),
            Expanded(child: _table(pageItems)),
            _pagination(filtered.length, totalPages),
          ],
        );
      },
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('INVENTORY', style: GoogleFonts.barlowCondensed(color: const Color(0xFFE6EDF3), fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: 2)),
          Text('${WarehouseData.instance.products.length} SKUs  ·  GHS ${_fmt(WarehouseData.instance.totalInventoryValue)} total value', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12)),
        ]),
        const Spacer(),
        PHButton('Scan SKU', onTap: _showScanner, icon: Icons.qr_code_scanner_outlined, outlined: true),
        const SizedBox(width: 10),
        PHButton('Add Product', onTap: _showAddProduct, icon: Icons.add),
      ]),
    );
  }

  Widget _statsRow() {
    final data = WarehouseData.instance;
    final inStock = data.products.where((p) => p.stockStatus == 'In Stock').length;
    final low = data.products.where((p) => p.stockStatus == 'Low Stock').length;
    final out = data.products.where((p) => p.stockStatus == 'Out of Stock').length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(children: [
        _miniStat('In Stock', '$inStock', const Color(0xFF3FB950)),
        const SizedBox(width: 12),
        _miniStat('Low Stock', '$low', const Color(0xFFF59E0B)),
        const SizedBox(width: 12),
        _miniStat('Out of Stock', '$out', const Color(0xFFF85149)),
      ]),
    );
  }

  Widget _miniStat(String label, String val, Color c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(6),
        border: Border(left: BorderSide(color: c, width: 3), top: const BorderSide(color: Color(0xFF30363D), width: 0.5), right: const BorderSide(color: Color(0xFF30363D), width: 0.5), bottom: const BorderSide(color: Color(0xFF30363D), width: 0.5)),
      ),
      child: Row(children: [
        Text(val, style: GoogleFonts.barlowCondensed(color: c, fontSize: 24, fontWeight: FontWeight.w700)),
        const SizedBox(width: 8),
        Text(label, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12)),
      ]),
    );
  }

  Widget _filterRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: Row(children: [
        // Search
        SizedBox(
          width: 260,
          height: 36,
          child: TextField(
            controller: _searchCtrl,
            style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Search SKU, name, supplier…',
              hintStyle: GoogleFonts.spaceGrotesk(color: const Color(0xFF484F58), fontSize: 13),
              prefixIcon: const Icon(Icons.search, color: Color(0xFF8B949E), size: 16),
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF30363D))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFF59E0B))),
              fillColor: const Color(0xFF161B22),
              filled: true,
            ),
            onChanged: (v) => setState(() { _search = v.toLowerCase(); _page = 0; }),
          ),
        ),
        const SizedBox(width: 10),
        _filterChip('All', _statusFilter == 'All', () => setState(() { _statusFilter = 'All'; _page = 0; })),
        const SizedBox(width: 6),
        _filterChip('In Stock', _statusFilter == 'In Stock', () => setState(() { _statusFilter = 'In Stock'; _page = 0; })),
        const SizedBox(width: 6),
        _filterChip('Low Stock', _statusFilter == 'Low Stock', () => setState(() { _statusFilter = 'Low Stock'; _page = 0; })),
        const SizedBox(width: 6),
        _filterChip('Out of Stock', _statusFilter == 'Out of Stock', () => setState(() { _statusFilter = 'Out of Stock'; _page = 0; })),
        const Spacer(),
        SizedBox(
          height: 36,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: const Color(0xFF161B22), borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFF30363D))),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _categoryFilter,
                dropdownColor: const Color(0xFF161B22),
                style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 12),
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() { _categoryFilter = v!; _page = 0; }),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _filterChip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFF59E0B).withValues(alpha: 0.15) : const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: active ? const Color(0xFFF59E0B) : const Color(0xFF30363D)),
        ),
        child: Text(label, style: GoogleFonts.spaceGrotesk(color: active ? const Color(0xFFF59E0B) : const Color(0xFF8B949E), fontSize: 11, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _table(List<Product> items) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: Container(
        decoration: BoxDecoration(color: const Color(0xFF161B22), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF30363D))),
        child: Column(children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: const Color(0xFF0D1117),
            child: Row(children: const [
              PHTableHeader('SKU', flex: 2),
              PHTableHeader('PRODUCT NAME', flex: 5),
              PHTableHeader('CATEGORY', flex: 3),
              PHTableHeader('QTY', flex: 2),
              PHTableHeader('UNIT', flex: 2),
              PHTableHeader('PRICE (GHS)', flex: 2),
              PHTableHeader('VALUE (GHS)', flex: 2),
              PHTableHeader('STATUS', flex: 2),
              PHTableHeader('ACTIONS', flex: 2),
            ]),
          ),
          Expanded(
            child: items.isEmpty
                ? const PHEmpty('No products match your search')
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) => _row(items[i], i.isOdd),
                  ),
          ),
        ]),
      ),
    );
  }

  Widget _row(Product p, bool alt) {
    return _HoverRow(
      alt: alt,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(children: [
          Expanded(flex: 2, child: Text(p.sku, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF59E0B), fontSize: 12, fontWeight: FontWeight.w500))),
          Expanded(flex: 5, child: Text(p.name, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13), overflow: TextOverflow.ellipsis)),
          Expanded(flex: 3, child: Text(p.category, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12), overflow: TextOverflow.ellipsis)),
          Expanded(flex: 2, child: Text('${p.quantity}', style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13))),
          Expanded(flex: 2, child: Text(p.unit, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12))),
          Expanded(flex: 2, child: Text(_fmt(p.price), style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13))),
          Expanded(flex: 2, child: Text(_fmt(p.totalValue), style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13))),
          Expanded(flex: 2, child: PHBadge(p.stockStatus)),
          Expanded(flex: 2, child: Row(children: [
            _iconBtn(Icons.edit_outlined, const Color(0xFF8B949E), () => _showEditProduct(p)),
            const SizedBox(width: 4),
            _iconBtn(Icons.add_circle_outline, const Color(0xFF3FB950), () => _showAdjustStock(p)),
            const SizedBox(width: 4),
            _iconBtn(Icons.delete_outline, const Color(0xFFF85149), () => _confirmDelete(p)),
          ])),
        ]),
      ),
    );
  }

  Widget _iconBtn(IconData icon, Color c, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(padding: const EdgeInsets.all(4), child: Icon(icon, size: 15, color: c)),
    );
  }

  Widget _pagination(int total, int totalPages) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(children: [
        Text('Showing ${(_page * _perPage + 1).clamp(1, total)}–${((_page + 1) * _perPage).clamp(1, total)} of $total products', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12)),
        const Spacer(),
        _pageBtn(Icons.chevron_left, _page > 0, () => setState(() => _page--)),
        const SizedBox(width: 8),
        Text('${_page + 1} / $totalPages', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12)),
        const SizedBox(width: 8),
        _pageBtn(Icons.chevron_right, _page < totalPages - 1, () => setState(() => _page++)),
      ]),
    );
  }

  Widget _pageBtn(IconData icon, bool enabled, VoidCallback onTap) {
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: const Color(0xFF161B22), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFF30363D))),
        child: Icon(icon, size: 16, color: enabled ? const Color(0xFF8B949E) : const Color(0xFF30363D)),
      ),
    );
  }

  // ── Dialogs ────────────────────────────────────────────────────────────────

  void _showAddProduct() {
    final data = WarehouseData.instance;
    String cat = 'Food & Beverages';
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '0');
    final reorderCtrl = TextEditingController(text: '20');
    final supplierCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: 'pcs');
    final skuCtrl = TextEditingController(text: data.generateSku(cat));

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (ctx, ss) {
        return _darkDialog(
          title: 'Add Product',
          width: 560,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Expanded(child: PHField('SKU', skuCtrl, hint: 'Auto-generated')),
              const SizedBox(width: 12),
              Expanded(child: PHDropdown('Category', cat, ['Food & Beverages', 'Beverages', 'Household Products', 'Personal Care', 'Electronics', 'Textiles', 'General'], (v) { ss(() { cat = v!; skuCtrl.text = data.generateSku(cat); }); })),
            ]),
            const SizedBox(height: 12),
            PHField('Product Name', nameCtrl, hint: 'e.g. Indomie Chicken Flavour (5-pack)'),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: PHField('Price (GHS)', priceCtrl, hint: '0.00', keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: PHField('Initial Quantity', qtyCtrl, hint: '0', keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: PHField('Reorder Level', reorderCtrl, hint: '20', keyboardType: TextInputType.number)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: PHField('Unit of Measure', unitCtrl, hint: 'pcs, kg, litre…')),
              const SizedBox(width: 12),
              Expanded(child: PHField('Bin Location', locationCtrl, hint: 'e.g. A1-01')),
              const SizedBox(width: 12),
              Expanded(child: PHField('Supplier', supplierCtrl, hint: 'Supplier name')),
            ]),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              PHButton('Cancel', onTap: () => Navigator.pop(ctx), outlined: true),
              const SizedBox(width: 10),
              PHButton('Add Product', onTap: () {
                if (nameCtrl.text.isEmpty) return;
                data.addProduct(Product(
                  sku: skuCtrl.text.isEmpty ? data.generateSku(cat) : skuCtrl.text,
                  name: nameCtrl.text,
                  category: cat,
                  quantity: int.tryParse(qtyCtrl.text) ?? 0,
                  reorderLevel: int.tryParse(reorderCtrl.text) ?? 20,
                  price: double.tryParse(priceCtrl.text) ?? 0,
                  supplier: supplierCtrl.text,
                  location: locationCtrl.text,
                  unit: unitCtrl.text.isEmpty ? 'pcs' : unitCtrl.text,
                ));
                Navigator.pop(ctx);
              }, icon: Icons.add),
            ]),
          ]),
        );
      }),
    );
  }

  void _showEditProduct(Product p) {
    final nameCtrl = TextEditingController(text: p.name);
    final priceCtrl = TextEditingController(text: p.price.toStringAsFixed(2));
    final qtyCtrl = TextEditingController(text: p.quantity.toString());
    final reorderCtrl = TextEditingController(text: p.reorderLevel.toString());
    final supplierCtrl = TextEditingController(text: p.supplier);
    final locationCtrl = TextEditingController(text: p.location);
    final unitCtrl = TextEditingController(text: p.unit);
    String cat = p.category;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (ctx, ss) {
        return _darkDialog(
          title: 'Edit Product — ${p.sku}',
          width: 560,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            PHField('Product Name', nameCtrl),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: PHDropdown('Category', cat, ['Food & Beverages', 'Beverages', 'Household Products', 'Personal Care', 'Electronics', 'Textiles', 'General'], (v) => ss(() => cat = v!))),
              const SizedBox(width: 12),
              Expanded(child: PHField('Price (GHS)', priceCtrl, keyboardType: TextInputType.number)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: PHField('Quantity', qtyCtrl, keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: PHField('Reorder Level', reorderCtrl, keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: PHField('Unit', unitCtrl)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: PHField('Supplier', supplierCtrl)),
              const SizedBox(width: 12),
              Expanded(child: PHField('Bin Location', locationCtrl)),
            ]),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              PHButton('Cancel', onTap: () => Navigator.pop(ctx), outlined: true),
              const SizedBox(width: 10),
              PHButton('Save Changes', onTap: () {
                WarehouseData.instance.updateProduct(p.copyWith(
                  name: nameCtrl.text,
                  category: cat,
                  price: double.tryParse(priceCtrl.text) ?? p.price,
                  quantity: int.tryParse(qtyCtrl.text) ?? p.quantity,
                  reorderLevel: int.tryParse(reorderCtrl.text) ?? p.reorderLevel,
                  supplier: supplierCtrl.text,
                  location: locationCtrl.text,
                  unit: unitCtrl.text,
                ));
                Navigator.pop(ctx);
              }, icon: Icons.save_outlined),
            ]),
          ]),
        );
      }),
    );
  }

  void _showAdjustStock(Product p) {
    final ctrl = TextEditingController();
    String type = 'Add';
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (ctx, ss) {
        return _darkDialog(
          title: 'Adjust Stock — ${p.name}',
          width: 380,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Expanded(child: Text('Current stock: ${p.quantity} ${p.unit}', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 13))),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _radioOpt('Add', type, (v) => ss(() => type = v!))),
              Expanded(child: _radioOpt('Remove', type, (v) => ss(() => type = v!))),
            ]),
            const SizedBox(height: 12),
            PHField('Quantity', ctrl, hint: 'Enter amount', keyboardType: TextInputType.number),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              PHButton('Cancel', onTap: () => Navigator.pop(ctx), outlined: true),
              const SizedBox(width: 10),
              PHButton('Apply', onTap: () {
                final qty = int.tryParse(ctrl.text) ?? 0;
                WarehouseData.instance.adjustStock(p.sku, type == 'Add' ? qty : -qty);
                Navigator.pop(ctx);
              }),
            ]),
          ]),
        );
      }),
    );
  }

  Widget _radioOpt(String label, String group, ValueChanged<String?> onChanged) {
    return Row(children: [
      Radio<String>(value: label, groupValue: group, onChanged: onChanged, activeColor: const Color(0xFFF59E0B)),
      Text(label, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13)),
    ]);
  }

  void _confirmDelete(Product p) {
    showDialog(
      context: context,
      builder: (ctx) => _darkDialog(
        title: 'Delete Product',
        width: 380,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Are you sure you want to delete "${p.name}" (${p.sku})?', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 13)),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            PHButton('Cancel', onTap: () => Navigator.pop(ctx), outlined: true),
            const SizedBox(width: 10),
            _dangerBtn('Delete', () { WarehouseData.instance.deleteProduct(p.sku); Navigator.pop(ctx); }),
          ]),
        ]),
      ),
    );
  }

  Widget _dangerBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(color: const Color(0xFFF85149).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFFF85149))),
        child: Text(label, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF85149), fontSize: 13, fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _showScanner() {
    showDialog(context: context, builder: (_) => _ScannerDialog());
  }

  Widget _darkDialog({required String title, required Widget child, double width = 500}) {
    return Dialog(
      backgroundColor: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xFF30363D))),
      child: Container(
        width: width,
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(title, style: GoogleFonts.barlowCondensed(color: const Color(0xFFE6EDF3), fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 1)),
            const Spacer(),
            InkWell(onTap: () => Navigator.pop(context), child: const Icon(Icons.close, color: Color(0xFF8B949E), size: 18)),
          ]),
          const SizedBox(height: 4),
          const Divider(color: Color(0xFF30363D), height: 20),
          child,
        ]),
      ),
    );
  }

  String _fmt(double v) => v >= 1000 ? '${(v / 1000).toStringAsFixed(1)}K' : v.toStringAsFixed(2);
}

// ── SKU Scanner dialog ────────────────────────────────────────────────────────

class _ScannerDialog extends StatefulWidget {
  @override
  State<_ScannerDialog> createState() => _ScannerDialogState();
}

class _ScannerDialogState extends State<_ScannerDialog> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  bool _scanned = false;
  Product? _found;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat(reverse: true);
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (!mounted) return;
      final all = WarehouseData.instance.products;
      setState(() { _scanned = true; _found = all[math.Random().nextInt(all.length)]; });
      _ctrl.stop();
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xFF30363D))),
      child: SizedBox(
        width: 340,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Text('SKU SCANNER', style: GoogleFonts.barlowCondensed(color: const Color(0xFFE6EDF3), fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 2)),
              const Spacer(),
              InkWell(onTap: () => Navigator.pop(context), child: const Icon(Icons.close, color: Color(0xFF8B949E), size: 18)),
            ]),
            const Divider(color: Color(0xFF30363D), height: 20),
            if (!_scanned) ...[
              Container(
                height: 200,
                decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(8)),
                child: Stack(children: [
                  Center(
                    child: Container(
                      width: 200, height: 120,
                      decoration: BoxDecoration(border: Border.all(color: const Color(0xFFF59E0B), width: 2), borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _ctrl,
                    builder: (_, __) => Positioned(
                      top: 40 + _ctrl.value * 120,
                      left: 70, right: 70,
                      child: Container(height: 2, color: const Color(0xFFF59E0B).withValues(alpha: 0.8)),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 12),
              Text('Align barcode within frame…', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 13)),
            ] else if (_found != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFF0D1117), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF3FB950).withValues(alpha: 0.3))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.check_circle, color: Color(0xFF3FB950), size: 16),
                    const SizedBox(width: 8),
                    Text('Product Found', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF3FB950), fontSize: 12, fontWeight: FontWeight.w600)),
                  ]),
                  const SizedBox(height: 10),
                  Text(_found!.sku, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF59E0B), fontSize: 12)),
                  Text(_found!.name, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(children: [
                    _scanDetail('Stock', '${_found!.quantity} ${_found!.unit}'),
                    const SizedBox(width: 16),
                    _scanDetail('Price', 'GHS ${_found!.price.toStringAsFixed(2)}'),
                    const SizedBox(width: 16),
                    _scanDetail('Location', _found!.location),
                  ]),
                ]),
              ),
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                PHButton('Done', onTap: () => Navigator.pop(context), outlined: true),
                const SizedBox(width: 10),
                PHButton('Adjust Stock', onTap: () { Navigator.pop(context); }, icon: Icons.edit_outlined),
              ]),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _scanDetail(String label, String value) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 10)),
      Text(value, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 12, fontWeight: FontWeight.w600)),
    ]);
  }
}

// ── Hover row ─────────────────────────────────────────────────────────────────

class _HoverRow extends StatefulWidget {
  final Widget child;
  final bool alt;
  const _HoverRow({required this.child, required this.alt});
  @override
  State<_HoverRow> createState() => _HoverRowState();
}

class _HoverRowState extends State<_HoverRow> {
  bool _hov = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        color: _hov ? const Color(0xFF1C2128) : (widget.alt ? const Color(0xFF0D1117).withValues(alpha: 0.4) : Colors.transparent),
        child: widget.child,
      ),
    );
  }
}
