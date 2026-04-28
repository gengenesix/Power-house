import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/warehouse_data.dart';
import '../models/supplier.dart';
import '../widgets/ph_widgets.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});
  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  String _search = '';
  String _categoryFilter = 'All';
  final _searchCtrl = TextEditingController();

  static const _categories = [
    'All', 'Food & Beverages', 'Beverages', 'Household Products',
    'Personal Care', 'Electronics', 'Textiles',
  ];

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  List<Supplier> get _filtered {
    return WarehouseData.instance.suppliers.where((s) {
      final mc = _categoryFilter == 'All' || s.category == _categoryFilter;
      final mq = _search.isEmpty ||
          s.name.toLowerCase().contains(_search) ||
          s.contactPerson.toLowerCase().contains(_search) ||
          s.email.toLowerCase().contains(_search) ||
          s.category.toLowerCase().contains(_search);
      return mc && mq;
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
          Expanded(child: _grid()),
        ]);
      },
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('SUPPLIERS', style: GoogleFonts.barlowCondensed(
            color: const Color(0xFFE6EDF3), fontSize: 26,
            fontWeight: FontWeight.w700, letterSpacing: 2)),
          Text('${WarehouseData.instance.suppliers.length} registered suppliers',
            style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 12)),
        ]),
        const Spacer(),
        PHButton('Add Supplier', onTap: _showAddSupplier,
            icon: Icons.add_business_outlined),
      ]),
    );
  }

  Widget _summaryRow() {
    final data = WarehouseData.instance;
    final active = data.suppliers.where((s) => s.active).length;
    final inactive = data.suppliers.where((s) => !s.active).length;
    final stats = [
      ('Active', active, const Color(0xFF3FB950)),
      ('Inactive', inactive, const Color(0xFF8B949E)),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: Row(children: stats.map((s) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF161B22),
            borderRadius: BorderRadius.circular(6),
            border: Border(
              left: BorderSide(color: s.$3, width: 3),
              top: const BorderSide(color: Color(0xFF30363D), width: 0.5),
              right: const BorderSide(color: Color(0xFF30363D), width: 0.5),
              bottom: const BorderSide(color: Color(0xFF30363D), width: 0.5),
            ),
          ),
          child: Row(children: [
            Text('${s.$2}', style: GoogleFonts.barlowCondensed(
              color: s.$3, fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(width: 8),
            Text(s.$1, style: GoogleFonts.spaceGrotesk(
              color: const Color(0xFF8B949E), fontSize: 12)),
          ]),
        ),
      )).toList()),
    );
  }

  Widget _filterRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: Row(children: [
        SizedBox(
          width: 260, height: 36,
          child: TextField(
            controller: _searchCtrl,
            style: GoogleFonts.spaceGrotesk(
              color: const Color(0xFFE6EDF3), fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Search suppliers…',
              hintStyle: GoogleFonts.spaceGrotesk(
                color: const Color(0xFF484F58), fontSize: 13),
              prefixIcon: const Icon(Icons.search,
                  color: Color(0xFF8B949E), size: 16),
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFF30363D))),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFFF59E0B))),
              fillColor: const Color(0xFF161B22), filled: true,
            ),
            onChanged: (v) => setState(() => _search = v.toLowerCase()),
          ),
        ),
        const SizedBox(width: 12),
        ..._categories.map((c) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: _FilterChip(
            label: c,
            active: _categoryFilter == c,
            onTap: () => setState(() =>
              _categoryFilter = _categoryFilter == c ? 'All' : c),
          ),
        )),
      ]),
    );
  }

  Widget _grid() {
    final items = _filtered;
    if (items.isEmpty) {
      return const PHEmpty('No suppliers found', icon: Icons.business_outlined);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
      child: LayoutBuilder(builder: (_, constraints) {
        final cols = constraints.maxWidth > 1000 ? 3 :
          constraints.maxWidth > 680 ? 2 : 1;
        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 2.0,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => _SupplierCard(
            supplier: items[i],
            onEdit: () => _showEditSupplier(items[i]),
            onToggle: () => WarehouseData.instance.toggleSupplierActive(items[i].id),
          ),
        );
      }),
    );
  }

  void _showAddSupplier() {
    _showSupplierDialog(null);
  }

  void _showEditSupplier(Supplier s) {
    _showSupplierDialog(s);
  }

  void _showSupplierDialog(Supplier? existing) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final contactCtrl = TextEditingController(text: existing?.contactPerson ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final addressCtrl = TextEditingController(text: existing?.address ?? '');
    String category = existing?.category ?? 'Food & Beverages';
    final cats = [
      'Food & Beverages', 'Beverages', 'Household Products',
      'Personal Care', 'Electronics', 'Textiles',
    ];

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (ctx, ss) {
        return Dialog(
          backgroundColor: const Color(0xFF161B22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: Color(0xFF30363D)),
          ),
          child: Container(
            width: 520,
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(existing == null ? 'Add Supplier' : 'Edit Supplier',
                  style: GoogleFonts.barlowCondensed(
                    color: const Color(0xFFE6EDF3), fontSize: 20,
                    fontWeight: FontWeight.w700)),
                const Spacer(),
                InkWell(onTap: () => Navigator.pop(ctx),
                  child: const Icon(Icons.close,
                    color: Color(0xFF8B949E), size: 18)),
              ]),
              const Divider(color: Color(0xFF30363D), height: 20),
              Row(children: [
                Expanded(child: PHField('Company Name', nameCtrl)),
                const SizedBox(width: 12),
                Expanded(child: PHField('Contact Person', contactCtrl)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: PHField('Email', emailCtrl,
                    keyboardType: TextInputType.emailAddress)),
                const SizedBox(width: 12),
                Expanded(child: PHField('Phone', phoneCtrl,
                    keyboardType: TextInputType.phone)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(flex: 3, child: PHField('Address', addressCtrl)),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: PHDropdown('Category', category, cats,
                    (v) => ss(() => category = v!))),
              ]),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                PHButton('Cancel', onTap: () => Navigator.pop(ctx),
                    outlined: true),
                const SizedBox(width: 10),
                PHButton(existing == null ? 'Add Supplier' : 'Save Changes',
                  icon: Icons.business_outlined,
                  onTap: () {
                    if (nameCtrl.text.isEmpty) return;
                    if (existing == null) {
                      WarehouseData.instance.addSupplier(Supplier(
                        id: WarehouseData.instance.nextSupplierId(),
                        name: nameCtrl.text,
                        contactPerson: contactCtrl.text,
                        email: emailCtrl.text,
                        phone: phoneCtrl.text,
                        address: addressCtrl.text,
                        category: category,
                      ));
                    } else {
                      WarehouseData.instance.updateSupplier(existing.copyWith(
                        name: nameCtrl.text,
                        contactPerson: contactCtrl.text,
                        email: emailCtrl.text,
                        phone: phoneCtrl.text,
                        address: addressCtrl.text,
                        category: category,
                      ));
                    }
                    Navigator.pop(ctx);
                  }),
              ]),
            ]),
          ),
        );
      }),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFFF59E0B).withValues(alpha: 0.15)
              : const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: active ? const Color(0xFFF59E0B) : const Color(0xFF30363D)),
        ),
        child: Text(label, style: GoogleFonts.spaceGrotesk(
          color: active ? const Color(0xFFF59E0B) : const Color(0xFF8B949E),
          fontSize: 11, fontWeight: FontWeight.w500)),
      ),
    );
  }
}

class _SupplierCard extends StatefulWidget {
  final Supplier supplier;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  const _SupplierCard({required this.supplier, required this.onEdit, required this.onToggle});
  @override
  State<_SupplierCard> createState() => _SupplierCardState();
}

class _SupplierCardState extends State<_SupplierCard> {
  bool _hov = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.supplier;
    return MouseRegion(
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _hov ? const Color(0xFF1C2128) : const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _hov
              ? const Color(0xFF484F58) : const Color(0xFF30363D)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: _categoryColor(s.category).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _categoryColor(s.category).withValues(alpha: 0.3)),
              ),
              child: Icon(_categoryIcon(s.category),
                  color: _categoryColor(s.category), size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.name, style: GoogleFonts.spaceGrotesk(
                color: const Color(0xFFE6EDF3), fontSize: 13,
                fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis),
              Text(s.category, style: GoogleFonts.spaceGrotesk(
                color: const Color(0xFF8B949E), fontSize: 11)),
            ])),
            PHBadge(s.active ? 'Active' : 'Inactive'),
          ]),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFF30363D), height: 1),
          const SizedBox(height: 10),
          _detail(Icons.person_outline, s.contactPerson),
          const SizedBox(height: 4),
          _detail(Icons.email_outlined, s.email),
          const SizedBox(height: 4),
          _detail(Icons.phone_outlined, s.phone),
          const Spacer(),
          Row(children: [
            Expanded(child: Text(s.address,
              style: GoogleFonts.spaceGrotesk(
                color: const Color(0xFF484F58), fontSize: 10),
              overflow: TextOverflow.ellipsis)),
            InkWell(
              onTap: widget.onToggle,
              child: Icon(
                s.active ? Icons.toggle_on : Icons.toggle_off,
                color: s.active ? const Color(0xFF3FB950) : const Color(0xFF8B949E),
                size: 20),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: widget.onEdit,
              child: const Icon(Icons.edit_outlined,
                color: Color(0xFF8B949E), size: 16),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _detail(IconData icon, String text) {
    return Row(children: [
      Icon(icon, size: 12, color: const Color(0xFF484F58)),
      const SizedBox(width: 6),
      Expanded(child: Text(text, style: GoogleFonts.spaceGrotesk(
        color: const Color(0xFF8B949E), fontSize: 11),
        overflow: TextOverflow.ellipsis)),
    ]);
  }

  Color _categoryColor(String cat) => switch (cat) {
    'Food & Beverages' => const Color(0xFF3FB950),
    'Beverages' => const Color(0xFF4285F4),
    'Household Products' => const Color(0xFFF59E0B),
    'Personal Care' => const Color(0xFFEA4335),
    'Electronics' => const Color(0xFF9E7BFF),
    'Textiles' => const Color(0xFFE36209),
    _ => const Color(0xFF8B949E),
  };

  IconData _categoryIcon(String cat) => switch (cat) {
    'Food & Beverages' => Icons.restaurant_outlined,
    'Beverages' => Icons.local_drink_outlined,
    'Household Products' => Icons.home_outlined,
    'Personal Care' => Icons.spa_outlined,
    'Electronics' => Icons.devices_outlined,
    'Textiles' => Icons.checkroom_outlined,
    _ => Icons.business_outlined,
  };
}
