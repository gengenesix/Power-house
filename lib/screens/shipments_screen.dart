import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/warehouse_data.dart';
import '../models/shipment.dart';
import '../widgets/ph_widgets.dart';

class ShipmentsScreen extends StatefulWidget {
  const ShipmentsScreen({super.key});
  @override
  State<ShipmentsScreen> createState() => _ShipmentsScreenState();
}

class _ShipmentsScreenState extends State<ShipmentsScreen> {
  String _statusFilter = 'All';
  String _search = '';
  final _searchCtrl = TextEditingController();

  static const _carriers = ['GIG Logistics', 'DHL Ghana', 'Fedex Ghana', 'Nana Express', 'Ghana Post', 'Speedaf Express'];

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  List<Shipment> get _filtered {
    return WarehouseData.instance.shipments.where((s) {
      final ms = _statusFilter == 'All' || s.status == _statusFilter;
      final mq = _search.isEmpty || s.id.toLowerCase().contains(_search) || s.orderId.toLowerCase().contains(_search) || s.trackingNumber.toLowerCase().contains(_search) || s.destination.toLowerCase().contains(_search);
      return ms && mq;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: WarehouseData.instance,
      builder: (context, _) {
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _header(),
          _summaryRow(),
          _filterRow(),
          Expanded(child: _table()),
        ]);
      },
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('SHIPMENTS', style: GoogleFonts.barlowCondensed(color: const Color(0xFFE6EDF3), fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: 2)),
          Text('${WarehouseData.instance.shipments.length} total shipments', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12)),
        ]),
        const Spacer(),
        PHButton('Create Shipment', onTap: _showCreateShipment, icon: Icons.local_shipping_outlined),
      ]),
    );
  }

  Widget _summaryRow() {
    final data = WarehouseData.instance;
    final stats = [
      ('Preparing', data.shipments.where((s) => s.status == 'Preparing').length, const Color(0xFF8B949E)),
      ('In Transit', data.shipments.where((s) => s.status == 'In Transit').length, const Color(0xFFF59E0B)),
      ('Out for Delivery', data.shipments.where((s) => s.status == 'Out for Delivery').length, const Color(0xFF4285F4)),
      ('Delivered', data.shipments.where((s) => s.status == 'Delivered').length, const Color(0xFF3FB950)),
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
        width: 280, height: 36,
        child: TextField(
          controller: _searchCtrl,
          style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Search shipment #, order, tracking…',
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

  Widget _table() {
    final items = _filtered;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
      child: Container(
        decoration: BoxDecoration(color: const Color(0xFF161B22), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF30363D))),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: const Color(0xFF0D1117),
            child: Row(children: const [
              PHTableHeader('SHIPMENT #', flex: 2),
              PHTableHeader('ORDER #', flex: 2),
              PHTableHeader('CARRIER', flex: 3),
              PHTableHeader('TRACKING', flex: 3),
              PHTableHeader('DESTINATION', flex: 4),
              PHTableHeader('STATUS', flex: 3),
              PHTableHeader('ETA', flex: 3),
              PHTableHeader('ACTIONS', flex: 2),
            ]),
          ),
          Expanded(
            child: items.isEmpty
                ? const PHEmpty('No shipments found', icon: Icons.local_shipping_outlined)
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) => _ShipmentRow(
                      shipment: items[i],
                      alt: i.isOdd,
                      onStatusChange: (s) { WarehouseData.instance.updateShipmentStatus(items[i].id, s); setState(() {}); },
                    ),
                  ),
          ),
        ]),
      ),
    );
  }

  void _showCreateShipment() {
    final data = WarehouseData.instance;
    String carrier = _carriers.first;
    String? orderId;
    final trackCtrl = TextEditingController();
    final destCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    DateTime? eta;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (ctx, ss) {
        return Dialog(
          backgroundColor: const Color(0xFF161B22),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xFF30363D))),
          child: Container(
            width: 520,
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('Create Shipment', style: GoogleFonts.barlowCondensed(color: const Color(0xFFE6EDF3), fontSize: 20, fontWeight: FontWeight.w700)),
                const Spacer(),
                InkWell(onTap: () => Navigator.pop(ctx), child: const Icon(Icons.close, color: Color(0xFF8B949E), size: 18)),
              ]),
              const Divider(color: Color(0xFF30363D), height: 20),
              PHDropdown('Linked Order', orderId ?? data.orders.first.id, data.orders.map((o) => '${o.id} — ${o.customer}').toList(), (v) => ss(() { orderId = v!.split(' — ').first; final o = data.orders.firstWhere((o) => o.id == orderId); destCtrl.text = o.address; })),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: PHDropdown('Carrier', carrier, _carriers, (v) => ss(() => carrier = v!))),
                const SizedBox(width: 12),
                Expanded(child: PHField('Tracking Number', trackCtrl, hint: 'e.g. GIG-0001-ACR')),
              ]),
              const SizedBox(height: 12),
              PHField('Destination', destCtrl, hint: 'Full delivery address'),
              const SizedBox(height: 12),
              PHField('Notes', notesCtrl, hint: 'Optional delivery notes', maxLines: 2),
              const SizedBox(height: 12),
              Row(children: [
                Text('Estimated Delivery:', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12)),
                const SizedBox(width: 10),
                TextButton(
                  onPressed: () async {
                    final d = await showDatePicker(context: ctx, initialDate: DateTime.now().add(const Duration(days: 2)), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 30)));
                    if (d != null) ss(() => eta = d);
                  },
                  child: Text(eta != null ? '${eta!.day}/${eta!.month}/${eta!.year}' : 'Pick date', style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF59E0B), fontSize: 12)),
                ),
              ]),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                PHButton('Cancel', onTap: () => Navigator.pop(ctx), outlined: true),
                const SizedBox(width: 10),
                PHButton('Create Shipment', onTap: () {
                  final oid = orderId ?? data.orders.first.id;
                  data.addShipment(Shipment(
                    id: data.nextShipmentId(),
                    orderId: oid,
                    carrier: carrier,
                    trackingNumber: trackCtrl.text.isEmpty ? '${carrier.split(' ').first.toUpperCase()}-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}' : trackCtrl.text,
                    destination: destCtrl.text,
                    createdAt: DateTime.now(),
                    estimatedDelivery: eta,
                    notes: notesCtrl.text,
                  ));
                  Navigator.pop(ctx);
                }, icon: Icons.local_shipping_outlined),
              ]),
            ]),
          ),
        );
      }),
    );
  }
}

class _ShipmentRow extends StatefulWidget {
  final Shipment shipment;
  final bool alt;
  final ValueChanged<String> onStatusChange;
  const _ShipmentRow({required this.shipment, required this.alt, required this.onStatusChange});
  @override
  State<_ShipmentRow> createState() => _ShipmentRowState();
}

class _ShipmentRowState extends State<_ShipmentRow> {
  bool _hov = false;

  String _fmtDate(DateTime? d) {
    if (d == null) return '—';
    return '${d.day}/${d.month}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.shipment;
    const statuses = ['Preparing', 'In Transit', 'Out for Delivery', 'Delivered'];
    return MouseRegion(
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        color: _hov ? const Color(0xFF1C2128) : (widget.alt ? const Color(0xFF0D1117).withValues(alpha: 0.4) : Colors.transparent),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(children: [
            Expanded(flex: 2, child: Text(s.id, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFF59E0B), fontSize: 12, fontWeight: FontWeight.w500))),
            Expanded(flex: 2, child: Text(s.orderId, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12))),
            Expanded(flex: 3, child: Text(s.carrier, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 12))),
            Expanded(flex: 3, child: Text(s.trackingNumber, style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 11), overflow: TextOverflow.ellipsis)),
            Expanded(flex: 4, child: Text(s.destination, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12), overflow: TextOverflow.ellipsis)),
            Expanded(flex: 3, child: PHBadge(s.status)),
            Expanded(flex: 3, child: Text(_fmtDate(s.estimatedDelivery), style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12))),
            Expanded(flex: 2, child: PopupMenuButton<String>(
              color: const Color(0xFF161B22),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6), side: const BorderSide(color: Color(0xFF30363D))),
              tooltip: 'Update status',
              itemBuilder: (_) => statuses.map((st) => PopupMenuItem(value: st, child: Text(st, style: GoogleFonts.spaceGrotesk(color: st == s.status ? const Color(0xFFF59E0B) : const Color(0xFFE6EDF3), fontSize: 12)))).toList(),
              onSelected: widget.onStatusChange,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF0D1117), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFF30363D))),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.edit_outlined, size: 12, color: Color(0xFF8B949E)),
                  const SizedBox(width: 4),
                  Text('Track', style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 11)),
                ]),
              ),
            )),
          ]),
        ),
      ),
    );
  }
}
