import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/warehouse_data.dart';
import '../models/order.dart';
import '../widgets/ph_widgets.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _statusFilter = 'All';
  String _search = '';
  Order? _expanded;

  final _searchCtrl = TextEditingController();

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  List<Order> get _filtered {
    final data = WarehouseData.instance;
    return data.orders.where((o) {
      final matchStatus = _statusFilter == 'All' || o.status == _statusFilter;
      final matchSearch = _search.isEmpty || o.id.toLowerCase().contains(_search) || o.customer.toLowerCase().contains(_search);
      return matchStatus && matchSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: WarehouseData.instance,
      builder: (context, _) {
        final data = WarehouseData.instance;
        final filtered = _filtered;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _header(),
          _summaryRow(data),
          _filterRow(),
          Expanded(child: _orderList(filtered)),
        ]);
      },
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ORDERS', style: GoogleFonts.barlowCondensed(color: const Color(0xFFE6EDF3), fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: 2)),
          Text('${WarehouseData.instance.orders.length} total orders', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12)),
        ]),
        const Spacer(),
        PHButton('New Order', onTap: _showNewOrder, icon: Icons.add),
      ]),
    );
  }

  Widget _summaryRow(WarehouseData data) {
    final stats = [
      ('Pending', data.orders.where((o) => o.status == 'Pending').length, const Color(0xFF8B949E)),
      ('Processing', data.orders.where((o) => o.status == 'Processing').length, const Color(0xFFF59E0B)),
      ('Shipped', data.orders.where((o) => o.status == 'Shipped').length, const Color(0xFF4285F4)),
      ('Delivered', data.orders.where((o) => o.status == 'Delivered').length, const Color(0xFF3FB950)),
      ('Cancelled', data.orders.where((o) => o.status == 'Cancelled').length, const Color(0xFFF85149)),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: Row(children: stats.map((s) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: GestureDetector(
          onTap: () => setState(() => _statusFilter = _statusFilter == s.$1 ? 'All' : s.$1),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: _statusFilter == s.$1 ? s.$3.withValues(alpha: 0.15) : const Color(0xFF161B22),
              borderRadius: BorderRadius.circular(6),
              border: Border(left: BorderSide(color: s.$3, width: 3), top: BorderSide(color: _statusFilter == s.$1 ? s.$3 : const Color(0xFF30363D), width: 0.5), right: BorderSide(color: _statusFilter == s.$1 ? s.$3 : const Color(0xFF30363D), width: 0.5), bottom: BorderSide(color: _statusFilter == s.$1 ? s.$3 : const Color(0xFF30363D), width: 0.5)),
            ),
            child: Row(children: [
              Text('${s.$2}', style: GoogleFonts.barlowCondensed(color: s.$3, fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              Text(s.$1, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12)),
            ]),
          ),
        ),
      )).toList()),
    );
  }

  Widget _filterRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: SizedBox(
        width: 280,
        height: 36,
        child: TextField(
          controller: _searchCtrl,
          style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Search order # or customer…',
            hintStyle: GoogleFonts.spaceGrotesk(color: const Color(0xFF484F58), fontSize: 13),
            prefixIcon: const Icon(Icons.search, color: Color(0xFF8B949E), size: 16),
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF30363D))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFF59E0B))),
            fillColor: const Color(0xFF161B22), filled: true,
          ),
          onChanged: (v) => setState(() => _search = v.toLowerCase()),
        ),
      ),
    );
  }

  Widget _orderList(List<Order> orders) {
    if (orders.isEmpty) return const PHEmpty('No orders found', icon: Icons.receipt_long_outlined);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
      child: Container(
        decoration: BoxDecoration(color: const Color(0xFF161B22), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF30363D))),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: const Color(0xFF0D1117),
            child: Row(children: const [
              PHTableHeader('ORDER #', flex: 2),
              PHTableHeader('CUSTOMER', flex: 4),
              PHTableHeader('ITEMS', flex: 2),
              PHTableHeader('TOTAL (GHS)', flex: 2),
              PHTableHeader('STATUS', flex: 2),
              PHTableHeader('DATE', flex: 3),
              PHTableHeader('ACTIONS', flex: 3),
            ]),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: orders.length,
              itemBuilder: (_, i) {
                final o = orders[i];
                final isExpanded = _expanded?.id == o.id;
                return Column(children: [
                  _OrderRow(
                    order: o,
                    expanded: isExpanded,
                    onTap: () => setState(() => _expanded = isExpanded ? null : o),
                    onStatusChange: (s) { WarehouseData.instance.updateOrderStatus(o.id, s); setState(() {}); },
                    onDelete: () { WarehouseData.instance.deleteOrder(o.id); setState(() => _expanded = null); },
                  ),
                  if (isExpanded) _orderDetail(o),
                ]);
              },
            ),
          ),
        ]),
      ),
    );
  }

  Widget _orderDetail(Order o) {
    return Container(
      color: const Color(0xFF0D1117),
      padding: const EdgeInsets.fromLTRB(48, 12, 48, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('ORDER ITEMS', style: GoogleFonts.barlowCondensed(color: const Color(0xFF8B949E), fontSize: 12, letterSpacing: 2)),
            const SizedBox(height: 8),
            ...o.items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                Text(item.sku, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF59E0B), fontSize: 11, fontWeight: FontWeight.w500)),
                const SizedBox(width: 12),
                Expanded(child: Text(item.productName, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 12))),
                Text('${item.qty} × GHS ${item.unitPrice.toStringAsFixed(2)} = GHS ${item.subtotal.toStringAsFixed(2)}', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12)),
              ]),
            )),
            const Divider(color: Color(0xFF21262D)),
            Row(children: [
              const Spacer(),
              Text('Total: GHS ${o.total.toStringAsFixed(2)}', style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF59E0B), fontSize: 14, fontWeight: FontWeight.w700)),
            ]),
          ])),
          const SizedBox(width: 40),
          SizedBox(width: 220, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('CUSTOMER INFO', style: GoogleFonts.barlowCondensed(color: const Color(0xFF8B949E), fontSize: 12, letterSpacing: 2)),
            const SizedBox(height: 8),
            if (o.contact.isNotEmpty) _detailRow(Icons.phone_outlined, o.contact),
            if (o.address.isNotEmpty) _detailRow(Icons.location_on_outlined, o.address),
            if (o.notes.isNotEmpty) _detailRow(Icons.notes_outlined, o.notes),
          ])),
        ]),
      ]),
    );
  }

  Widget _detailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 13, color: const Color(0xFF8B949E)),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12))),
      ]),
    );
  }

  void _showNewOrder() {
    final customerCtrl = TextEditingController();
    final contactCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final items = <OrderItem>[];
    final data = WarehouseData.instance;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (ctx, ss) {
        return Dialog(
          backgroundColor: const Color(0xFF161B22),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xFF30363D))),
          child: Container(
            width: 640,
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('New Order', style: GoogleFonts.barlowCondensed(color: const Color(0xFFE6EDF3), fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 1)),
                const Spacer(),
                InkWell(onTap: () => Navigator.pop(ctx), child: const Icon(Icons.close, color: Color(0xFF8B949E), size: 18)),
              ]),
              const Divider(color: Color(0xFF30363D), height: 20),
              Row(children: [
                Expanded(child: PHField('Customer Name', customerCtrl, hint: 'e.g. Melcom Supermarket')),
                const SizedBox(width: 12),
                Expanded(child: PHField('Contact', contactCtrl, hint: '+233 xx xxx xxxx')),
              ]),
              const SizedBox(height: 12),
              PHField('Delivery Address', addressCtrl, hint: 'Full delivery address'),
              const SizedBox(height: 16),
              Text('ORDER ITEMS', style: GoogleFonts.barlowCondensed(color: const Color(0xFF8B949E), fontSize: 13, letterSpacing: 2)),
              const SizedBox(height: 8),
              ...items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(children: [
                  Expanded(child: Text('${item.sku}  ${item.productName}', style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 12), overflow: TextOverflow.ellipsis)),
                  Text('${item.qty} × GHS ${item.unitPrice.toStringAsFixed(2)}', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12)),
                  const SizedBox(width: 8),
                  InkWell(onTap: () => ss(() => items.remove(item)), child: const Icon(Icons.close, size: 14, color: Color(0xFFF85149))),
                ]),
              )),
              TextButton.icon(
                onPressed: () => _pickProduct(ctx, data, (item) => ss(() => items.add(item))),
                icon: const Icon(Icons.add, size: 14, color: Color(0xFFF59E0B)),
                label: Text('Add Product', style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF59E0B), fontSize: 12)),
              ),
              if (items.isNotEmpty) Align(alignment: Alignment.centerRight, child: Text('Total: GHS ${items.fold(0.0, (s, i) => s + i.subtotal).toStringAsFixed(2)}', style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF59E0B), fontSize: 14, fontWeight: FontWeight.w700))),
              const SizedBox(height: 12),
              PHField('Notes', notesCtrl, hint: 'Optional notes…', maxLines: 2),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                PHButton('Cancel', onTap: () => Navigator.pop(ctx), outlined: true),
                const SizedBox(width: 10),
                PHButton('Place Order', onTap: () {
                  if (customerCtrl.text.isEmpty || items.isEmpty) return;
                  data.addOrder(Order(
                    id: data.nextOrderId(),
                    customer: customerCtrl.text,
                    contact: contactCtrl.text,
                    address: addressCtrl.text,
                    items: items,
                    notes: notesCtrl.text,
                    createdAt: DateTime.now(),
                  ));
                  Navigator.pop(ctx);
                }, icon: Icons.shopping_cart_checkout_outlined),
              ]),
            ]),
          ),
        );
      }),
    );
  }

  void _pickProduct(BuildContext ctx, WarehouseData data, Function(OrderItem) onPick) {
    String? selectedSku;
    final qtyCtrl = TextEditingController(text: '1');
    showDialog(
      context: ctx,
      builder: (ctx2) => StatefulBuilder(builder: (c, ss) {
        final p = selectedSku != null ? data.products.firstWhere((p) => p.sku == selectedSku) : null;
        return Dialog(
          backgroundColor: const Color(0xFF161B22),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: const BorderSide(color: Color(0xFF30363D))),
          child: Container(
            width: 440,
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              PHDropdown('Select Product', selectedSku ?? data.products.first.sku, data.products.map((p) => '${p.sku} — ${p.name}').toList(), (v) => ss(() => selectedSku = v!.split(' — ').first)),
              const SizedBox(height: 12),
              if (p != null) Text('Price: GHS ${p.price.toStringAsFixed(2)}  |  Stock: ${p.quantity} ${p.unit}', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12)),
              const SizedBox(height: 12),
              PHField('Quantity', qtyCtrl, keyboardType: TextInputType.number),
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                PHButton('Cancel', onTap: () => Navigator.pop(ctx2), outlined: true),
                const SizedBox(width: 10),
                PHButton('Add', onTap: () {
                  final prod = p ?? data.products.first;
                  onPick(OrderItem(sku: prod.sku, productName: prod.name, qty: int.tryParse(qtyCtrl.text) ?? 1, unitPrice: prod.price));
                  Navigator.pop(ctx2);
                }),
              ]),
            ]),
          ),
        );
      }),
    );
  }
}

// ── Order row ─────────────────────────────────────────────────────────────────

class _OrderRow extends StatefulWidget {
  final Order order;
  final bool expanded;
  final VoidCallback onTap;
  final ValueChanged<String> onStatusChange;
  final VoidCallback onDelete;
  const _OrderRow({required this.order, required this.expanded, required this.onTap, required this.onStatusChange, required this.onDelete});
  @override
  State<_OrderRow> createState() => _OrderRowState();
}

class _OrderRowState extends State<_OrderRow> {
  bool _hov = false;

  String _fmt(DateTime d) {
    final now = DateTime.now();
    final diff = now.difference(d);
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${d.day}/${d.month}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    return MouseRegion(
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        color: widget.expanded ? const Color(0xFF1C2128) : (_hov ? const Color(0xFF1A1F27) : Colors.transparent),
        child: InkWell(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(children: [
              Expanded(flex: 2, child: Text(o.id, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF59E0B), fontSize: 12, fontWeight: FontWeight.w500))),
              Expanded(flex: 4, child: Text(o.customer, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13), overflow: TextOverflow.ellipsis)),
              Expanded(flex: 2, child: Text('${o.totalItems} items', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12))),
              Expanded(flex: 2, child: Text(o.total.toStringAsFixed(2), style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13))),
              Expanded(flex: 2, child: PHBadge(o.status)),
              Expanded(flex: 3, child: Text(_fmt(o.createdAt), style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12))),
              Expanded(flex: 3, child: Row(children: [
                _statusMenu(o),
                const SizedBox(width: 4),
                InkWell(onTap: widget.onDelete, borderRadius: BorderRadius.circular(4), child: Padding(padding: const EdgeInsets.all(4), child: const Icon(Icons.delete_outline, size: 14, color: Color(0xFFF85149)))),
                const SizedBox(width: 4),
                Icon(widget.expanded ? Icons.expand_less : Icons.expand_more, color: const Color(0xFF8B949E), size: 16),
              ])),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _statusMenu(Order o) {
    const statuses = ['Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled'];
    return PopupMenuButton<String>(
      color: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6), side: const BorderSide(color: Color(0xFF30363D))),
      tooltip: 'Update status',
      itemBuilder: (_) => statuses.map((s) => PopupMenuItem(value: s, child: Text(s, style: GoogleFonts.spaceGrotesk(color: s == o.status ? const Color(0xFFF59E0B) : const Color(0xFFE6EDF3), fontSize: 13)))).toList(),
      onSelected: widget.onStatusChange,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: const Color(0xFF161B22), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFF30363D))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('Status', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 11)),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_drop_down, color: Color(0xFF8B949E), size: 14),
        ]),
      ),
    );
  }
}
