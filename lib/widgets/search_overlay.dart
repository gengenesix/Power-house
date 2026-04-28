import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/warehouse_data.dart';

class SearchOverlay extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  const SearchOverlay({super.key, required this.onNavigate});
  @override
  State<SearchOverlay> createState() => _SearchOverlayState();
}

class _SearchOverlayState extends State<SearchOverlay>
    with SingleTickerProviderStateMixin {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  List<SearchResult> _results = [];
  late AnimationController _anim;
  late Animation<double> _fade;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 180));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _anim, curve: Curves.easeOut));
    _anim.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    _anim.dispose();
    super.dispose();
  }

  void _onQuery(String q) {
    if (q.trim().isEmpty) {
      setState(() => _results = []);
      return;
    }
    setState(() => _results = WarehouseData.instance.search(q));
  }

  void _dismiss() {
    _anim.reverse().then((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: _dismiss,
        child: Container(
          color: const Color(0xFF0D1117).withValues(alpha: 0.85),
          child: Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: GestureDetector(
                  onTap: () {}, // absorb taps inside
                  child: Container(
                    width: 600,
                    constraints: const BoxConstraints(maxHeight: 520),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161B22),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF30363D)),
                      boxShadow: [BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 40, offset: const Offset(0, 16))],
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      _searchBar(),
                      if (_results.isNotEmpty) ...[
                        const Divider(color: Color(0xFF30363D), height: 1),
                        Flexible(child: _resultsList()),
                      ] else if (_ctrl.text.isNotEmpty) ...[
                        const Divider(color: Color(0xFF30363D), height: 1),
                        _emptyState(),
                      ] else
                        _hints(),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        const Icon(Icons.search, color: Color(0xFFF59E0B), size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: KeyboardListener(
            focusNode: FocusNode(),
            onKeyEvent: (e) {
              if (e is KeyDownEvent &&
                  e.logicalKey == LogicalKeyboardKey.escape) {
                _dismiss();
              }
            },
            child: TextField(
              controller: _ctrl,
              focusNode: _focus,
              style: GoogleFonts.spaceGrotesk(
                color: const Color(0xFFE6EDF3), fontSize: 15),
              decoration: InputDecoration.collapsed(
                hintText: 'Search products, orders, shipments…',
                hintStyle: GoogleFonts.spaceGrotesk(
                  color: const Color(0xFF484F58), fontSize: 15)),
              onChanged: _onQuery,
            ),
          ),
        ),
        if (_ctrl.text.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.close, color: Color(0xFF8B949E), size: 16),
            onPressed: () { _ctrl.clear(); _onQuery(''); },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFF0D1117),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFF30363D)),
          ),
          child: Text('ESC', style: GoogleFonts.spaceGrotesk(
            color: const Color(0xFF484F58), fontSize: 10)),
        ),
      ]),
    );
  }

  Widget _resultsList() {
    final grouped = <String, List<SearchResult>>{};
    for (final r in _results) {
      grouped.putIfAbsent(r.type, () => []).add(r);
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 8),
      shrinkWrap: true,
      children: grouped.entries.map((e) {
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(e.key.toUpperCase(), style: GoogleFonts.spaceGrotesk(
              color: const Color(0xFF484F58), fontSize: 10,
              fontWeight: FontWeight.w700, letterSpacing: 1.5)),
          ),
          ...e.value.take(5).map((r) => _ResultTile(
            result: r,
            onTap: () {
              _dismiss();
              widget.onNavigate(_navIndex(r.type));
            },
          )),
        ]);
      }).toList(),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.search_off, color: Color(0xFF30363D), size: 40),
        const SizedBox(height: 12),
        Text('No results for "${_ctrl.text}"', style: GoogleFonts.spaceGrotesk(
          color: const Color(0xFF484F58), fontSize: 13)),
      ]),
    );
  }

  Widget _hints() {
    const hints = [
      (Icons.inventory_2_outlined, 'Search products by name or SKU'),
      (Icons.receipt_long_outlined, 'Search orders by ID or customer'),
      (Icons.local_shipping_outlined, 'Search shipments by tracking number'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text('QUICK TIPS', style: GoogleFonts.spaceGrotesk(
            color: const Color(0xFF484F58), fontSize: 10,
            fontWeight: FontWeight.w700, letterSpacing: 1.5)),
        ),
        ...hints.map((h) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Icon(h.$1, size: 14, color: const Color(0xFF484F58)),
            const SizedBox(width: 10),
            Text(h.$2, style: GoogleFonts.spaceGrotesk(
              color: const Color(0xFF8B949E), fontSize: 12)),
          ]),
        )),
      ]),
    );
  }

  int _navIndex(String type) => switch (type) {
    'Product' => 1,
    'Order' => 2,
    'Shipment' => 3,
    _ => 0,
  };
}

class _ResultTile extends StatefulWidget {
  final SearchResult result;
  final VoidCallback onTap;
  const _ResultTile({required this.result, required this.onTap});
  @override
  State<_ResultTile> createState() => _ResultTileState();
}

class _ResultTileState extends State<_ResultTile> {
  bool _hov = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    return MouseRegion(
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          color: _hov ? const Color(0xFF1C2128) : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: _typeColor(r.type).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(_typeIcon(r.type),
                  color: _typeColor(r.type), size: 15),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.title, style: GoogleFonts.spaceGrotesk(
                color: const Color(0xFFE6EDF3), fontSize: 13,
                fontWeight: FontWeight.w500)),
              if (r.subtitle != null)
                Text(r.subtitle!, style: GoogleFonts.spaceGrotesk(
                  color: const Color(0xFF8B949E), fontSize: 11)),
            ])),
            const Icon(Icons.arrow_forward_ios,
                size: 10, color: Color(0xFF484F58)),
          ]),
        ),
      ),
    );
  }

  Color _typeColor(String type) => switch (type) {
    'Product' => const Color(0xFF4285F4),
    'Order' => const Color(0xFFF59E0B),
    'Shipment' => const Color(0xFF3FB950),
    _ => const Color(0xFF8B949E),
  };

  IconData _typeIcon(String type) => switch (type) {
    'Product' => Icons.inventory_2_outlined,
    'Order' => Icons.receipt_long_outlined,
    'Shipment' => Icons.local_shipping_outlined,
    _ => Icons.search,
  };
}
