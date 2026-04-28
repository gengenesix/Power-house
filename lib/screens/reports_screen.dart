// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/warehouse_data.dart';
import '../widgets/ph_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: WarehouseData.instance,
      builder: (context, _) {
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _header(),
          _tabs(),
          Expanded(child: TabBarView(controller: _tab, children: [
            _overviewTab(),
            _inventoryTab(),
            _ordersTab(),
            _lowStockTab(),
          ])),
        ]);
      },
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('REPORTS', style: GoogleFonts.barlowCondensed(color: const Color(0xFFE6EDF3), fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: 2)),
          Text('Analytics & export for Abels Power-House WMS', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12)),
        ]),
        const Spacer(),
        _exportMenu(),
      ]),
    );
  }

  Widget _exportMenu() {
    return PopupMenuButton<String>(
      color: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: const BorderSide(color: Color(0xFF30363D))),
      tooltip: 'Export reports',
      offset: const Offset(0, 40),
      itemBuilder: (_) => [
        _menuItem('Export Inventory CSV', Icons.inventory_2_outlined),
        _menuItem('Export Orders CSV', Icons.receipt_long_outlined),
        _menuItem('Export Low Stock CSV', Icons.warning_amber_outlined),
      ],
      onSelected: _handleExport,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(color: const Color(0xFFF59E0B), borderRadius: BorderRadius.circular(6)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.file_download_outlined, size: 15, color: Color(0xFF0D1117)),
          const SizedBox(width: 6),
          Text('Export', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF0D1117), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_drop_down, size: 16, color: Color(0xFF0D1117)),
        ]),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(String label, IconData icon) {
    return PopupMenuItem(
      value: label,
      child: Row(children: [
        Icon(icon, size: 15, color: const Color(0xFF8B949E)),
        const SizedBox(width: 10),
        Text(label, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13)),
      ]),
    );
  }

  void _handleExport(String choice) {
    final data = WarehouseData.instance;
    String csv;
    String filename;
    switch (choice) {
      case 'Export Inventory CSV':
        csv = data.inventoryCsv(); filename = 'abels_powerhouse_inventory_${_dateStr()}.csv';
      case 'Export Orders CSV':
        csv = data.ordersCsv(); filename = 'abels_powerhouse_orders_${_dateStr()}.csv';
      case 'Export Low Stock CSV':
        csv = data.lowStockCsv(); filename = 'abels_powerhouse_lowstock_${_dateStr()}.csv';
      default:
        return;
    }
    _downloadCsv(csv, filename);
  }

  void _downloadCsv(String content, String filename) {
    final bytes = utf8.encode(content);
    final blob = html.Blob([bytes], 'text/csv');
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: url)
      ..setAttribute('download', filename)
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  String _dateStr() {
    final d = DateTime.now();
    return '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
  }

  Widget _tabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: TabBar(
        controller: _tab,
        isScrollable: true,
        labelColor: const Color(0xFFF59E0B),
        unselectedLabelColor: const Color(0xFF8B949E),
        indicatorColor: const Color(0xFFF59E0B),
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: GoogleFonts.spaceGrotesk(fontSize: 13, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.spaceGrotesk(fontSize: 13),
        tabs: const [Tab(text: 'Overview'), Tab(text: 'Inventory'), Tab(text: 'Orders'), Tab(text: 'Low Stock Alert')],
      ),
    );
  }

  // ── Overview Tab ──────────────────────────────────────────────────────────

  Widget _overviewTab() {
    final data = WarehouseData.instance;
    final totalRevenue = data.orders.where((o) => o.status != 'Cancelled').fold(0.0, (s, o) => s + o.total);
    final delivered = data.orders.where((o) => o.status == 'Delivered').length;
    final valueByCategory = data.valueByCategory;
    final totalValue = data.totalInventoryValue;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // KPI cards
        Wrap(spacing: 16, runSpacing: 16, children: [
          _kpiCard('Total Inventory Value', 'GHS ${_fmt(totalValue)}', Icons.inventory_2_outlined, const Color(0xFFE6EDF3)),
          _kpiCard('Total Order Revenue', 'GHS ${_fmt(totalRevenue)}', Icons.receipt_long_outlined, const Color(0xFF3FB950)),
          _kpiCard('Total SKUs', '${data.totalSkus}', Icons.category_outlined, const Color(0xFF4285F4)),
          _kpiCard('Orders Delivered', '$delivered', Icons.check_circle_outline, const Color(0xFF3FB950)),
          _kpiCard('Pending Orders', '${data.pendingOrders}', Icons.hourglass_empty_outlined, const Color(0xFFF59E0B)),
          _kpiCard('Low Stock Alerts', '${data.lowStockCount}', Icons.warning_amber_outlined, const Color(0xFFF85149)),
        ]),
        const SizedBox(height: 28),
        const PHSectionHeader('INVENTORY VALUE BY CATEGORY'),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: const Color(0xFF161B22), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF30363D))),
          child: Column(children: (valueByCategory.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value)))
              .take(8)
              .map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _categoryBar(e.key, e.value, totalValue),
                  ))
              .toList(),
          ),
        ),
        const SizedBox(height: 28),
        const PHSectionHeader('ORDER STATUS BREAKDOWN'),
        const SizedBox(height: 16),
        _orderStatusChart(data),
      ]),
    );
  }

  Widget _kpiCard(String label, String value, IconData icon, Color accent) {
    return Container(
      width: 210,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: accent, width: 3), top: const BorderSide(color: Color(0xFF30363D), width: 0.5), right: const BorderSide(color: Color(0xFF30363D), width: 0.5), bottom: const BorderSide(color: Color(0xFF30363D), width: 0.5)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: accent, size: 15),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1))),
        ]),
        const SizedBox(height: 10),
        Text(value, style: GoogleFonts.barlowCondensed(color: const Color(0xFFE6EDF3), fontSize: 28, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  Widget _categoryBar(String name, double value, double total) {
    final pct = total > 0 ? (value / total) : 0.0;
    const colors = [Color(0xFF4285F4), Color(0xFF34A853), Color(0xFFF59E0B), Color(0xFFEA4335), Color(0xFF8B949E), Color(0xFF4285F4)];
    final color = colors[name.hashCode.abs() % colors.length];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(name, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13))),
        Text('GHS ${_fmt(value)}', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12)),
        const SizedBox(width: 10),
        SizedBox(width: 40, child: Text('${(pct * 100).toStringAsFixed(1)}%', style: GoogleFonts.spaceGrotesk(color: color, fontSize: 12, fontWeight: FontWeight.w600), textAlign: TextAlign.right)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(borderRadius: BorderRadius.circular(2), child: LinearProgressIndicator(value: pct, backgroundColor: const Color(0xFF30363D), color: color, minHeight: 6)),
    ]);
  }

  Widget _orderStatusChart(WarehouseData data) {
    const statuses = ['Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled'];
    const colors = [Color(0xFF8B949E), Color(0xFFF59E0B), Color(0xFF4285F4), Color(0xFF3FB950), Color(0xFFF85149)];
    final total = data.orders.length;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFF161B22), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF30363D))),
      child: Column(children: List.generate(statuses.length, (i) {
        final count = data.orders.where((o) => o.status == statuses[i]).length;
        final pct = total > 0 ? count / total : 0.0;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(children: [
            SizedBox(width: 100, child: Text(statuses[i], style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13))),
            Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(2), child: LinearProgressIndicator(value: pct, backgroundColor: const Color(0xFF30363D), color: colors[i], minHeight: 14))),
            const SizedBox(width: 10),
            SizedBox(width: 30, child: Text('$count', style: GoogleFonts.spaceGrotesk(color: colors[i], fontSize: 13, fontWeight: FontWeight.w600))),
          ]),
        );
      })),
    );
  }

  // ── Inventory Tab ─────────────────────────────────────────────────────────

  Widget _inventoryTab() {
    final products = WarehouseData.instance.products;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          PHButton('Export CSV', onTap: () => _downloadCsv(WarehouseData.instance.inventoryCsv(), 'inventory_${_dateStr()}.csv'), icon: Icons.file_download_outlined, outlined: true),
        ]),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Container(
            decoration: BoxDecoration(color: const Color(0xFF161B22), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF30363D))),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: const Color(0xFF0D1117),
                child: Row(children: const [
                  PHTableHeader('SKU', flex: 2),
                  PHTableHeader('PRODUCT', flex: 5),
                  PHTableHeader('CATEGORY', flex: 3),
                  PHTableHeader('QTY', flex: 2),
                  PHTableHeader('PRICE (GHS)', flex: 2),
                  PHTableHeader('VALUE (GHS)', flex: 3),
                  PHTableHeader('STATUS', flex: 2),
                ]),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (_, i) {
                    final p = products[i];
                    return Container(
                      color: i.isOdd ? const Color(0xFF0D1117).withValues(alpha: 0.3) : Colors.transparent,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Row(children: [
                        Expanded(flex: 2, child: Text(p.sku, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF59E0B), fontSize: 11))),
                        Expanded(flex: 5, child: Text(p.name, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 12), overflow: TextOverflow.ellipsis)),
                        Expanded(flex: 3, child: Text(p.category, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12))),
                        Expanded(flex: 2, child: Text('${p.quantity}', style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 12))),
                        Expanded(flex: 2, child: Text(p.price.toStringAsFixed(2), style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 12))),
                        Expanded(flex: 3, child: Text(p.totalValue.toStringAsFixed(2), style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 12))),
                        Expanded(flex: 2, child: PHBadge(p.stockStatus)),
                      ]),
                    );
                  },
                ),
              ),
            ]),
          ),
        ),
      ),
    ]);
  }

  // ── Orders Tab ────────────────────────────────────────────────────────────

  Widget _ordersTab() {
    final orders = WarehouseData.instance.orders;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          PHButton('Export CSV', onTap: () => _downloadCsv(WarehouseData.instance.ordersCsv(), 'orders_${_dateStr()}.csv'), icon: Icons.file_download_outlined, outlined: true),
        ]),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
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
                  PHTableHeader('TOTAL (GHS)', flex: 3),
                  PHTableHeader('STATUS', flex: 2),
                  PHTableHeader('DATE', flex: 3),
                ]),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (_, i) {
                    final o = orders[i];
                    return Container(
                      color: i.isOdd ? const Color(0xFF0D1117).withValues(alpha: 0.3) : Colors.transparent,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Row(children: [
                        Expanded(flex: 2, child: Text(o.id, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF59E0B), fontSize: 11))),
                        Expanded(flex: 4, child: Text(o.customer, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 12), overflow: TextOverflow.ellipsis)),
                        Expanded(flex: 2, child: Text('${o.totalItems}', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12))),
                        Expanded(flex: 3, child: Text(o.total.toStringAsFixed(2), style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 12))),
                        Expanded(flex: 2, child: PHBadge(o.status)),
                        Expanded(flex: 3, child: Text('${o.createdAt.day}/${o.createdAt.month}/${o.createdAt.year}', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12))),
                      ]),
                    );
                  },
                ),
              ),
            ]),
          ),
        ),
      ),
    ]);
  }

  // ── Low Stock Tab ─────────────────────────────────────────────────────────

  Widget _lowStockTab() {
    final items = WarehouseData.instance.products.where((p) => p.stockStatus != 'In Stock').toList()..sort((a, b) => a.quantity.compareTo(b.quantity));
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xFFF85149).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFFF85149).withValues(alpha: 0.3))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.warning_amber_outlined, color: Color(0xFFF85149), size: 14),
              const SizedBox(width: 6),
              Text('${items.length} products need restocking', style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF85149), fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ),
          const Spacer(),
          PHButton('Export CSV', onTap: () => _downloadCsv(WarehouseData.instance.lowStockCsv(), 'lowstock_${_dateStr()}.csv'), icon: Icons.file_download_outlined, outlined: true),
        ]),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: items.isEmpty
              ? const PHEmpty('All products are well-stocked', icon: Icons.check_circle_outline)
              : Container(
                  decoration: BoxDecoration(color: const Color(0xFF161B22), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF30363D))),
                  child: Column(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      color: const Color(0xFF0D1117),
                      child: Row(children: const [
                        PHTableHeader('SKU', flex: 2),
                        PHTableHeader('PRODUCT', flex: 5),
                        PHTableHeader('CATEGORY', flex: 3),
                        PHTableHeader('CURRENT STOCK', flex: 3),
                        PHTableHeader('REORDER LEVEL', flex: 3),
                        PHTableHeader('DEFICIT', flex: 2),
                        PHTableHeader('STATUS', flex: 2),
                      ]),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final p = items[i];
                          final deficit = (p.reorderLevel - p.quantity).clamp(0, 999999);
                          return Container(
                            color: i.isOdd ? const Color(0xFF0D1117).withValues(alpha: 0.3) : Colors.transparent,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            child: Row(children: [
                              Expanded(flex: 2, child: Text(p.sku, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF59E0B), fontSize: 11))),
                              Expanded(flex: 5, child: Text(p.name, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 12), overflow: TextOverflow.ellipsis)),
                              Expanded(flex: 3, child: Text(p.category, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12))),
                              Expanded(flex: 3, child: Text('${p.quantity} ${p.unit}', style: GoogleFonts.spaceGrotesk(color: p.quantity == 0 ? const Color(0xFFF85149) : const Color(0xFFF59E0B), fontSize: 12, fontWeight: FontWeight.w600))),
                              Expanded(flex: 3, child: Text('${p.reorderLevel} ${p.unit}', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12))),
                              Expanded(flex: 2, child: Text('+$deficit', style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF85149), fontSize: 12, fontWeight: FontWeight.w600))),
                              Expanded(flex: 2, child: PHBadge(p.stockStatus)),
                            ]),
                          );
                        },
                      ),
                    ),
                  ]),
                ),
        ),
      ),
    ]);
  }

  String _fmt(double v) => v >= 1000000 ? '${(v / 1000000).toStringAsFixed(2)}M' : v >= 1000 ? '${(v / 1000).toStringAsFixed(1)}K' : v.toStringAsFixed(2);
}
