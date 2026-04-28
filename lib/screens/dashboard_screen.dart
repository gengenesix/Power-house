import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/warehouse_data.dart';
import '../models/app_user.dart';
import '../widgets/search_overlay.dart';
import 'inventory_screen.dart';
import 'orders_screen.dart';
import 'shipments_screen.dart';
import 'suppliers_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  int _navIndex = 0;
  bool _sidebarExpanded = true;
  late AppUser _user;
  bool _userLoaded = false;
  late AnimationController _ctrl;
  late Animation<double> _fadeAnim;

  static const _navItems = [
    (icon: Icons.dashboard_outlined, label: 'Dashboard'),
    (icon: Icons.inventory_2_outlined, label: 'Inventory'),
    (icon: Icons.receipt_long_outlined, label: 'Orders'),
    (icon: Icons.local_shipping_outlined, label: 'Shipments'),
    (icon: Icons.groups_outlined, label: 'Suppliers'),
    (icon: Icons.bar_chart_outlined, label: 'Reports'),
  ];


  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_userLoaded) {
      final args = ModalRoute.of(context)?.settings.arguments;
      _user = args is AppUser
          ? args
          : const AppUser(
              name: 'Admin Manager',
              email: 'admin@powerhouse.app',
              initials: 'AM',
              color: Color(0xFFF59E0B),
            );
      _userLoaded = true;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_userLoaded) return const SizedBox();
    final narrow = MediaQuery.of(context).size.width < 768;
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      drawer: narrow ? _drawer() : null,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Row(children: [
          if (!narrow) _sidebar(),
          Expanded(child: _mainContent(narrow)),
        ]),
      ),
    );
  }

  // ── Sidebar ────────────────────────────────────────────────────────────────

  Widget _sidebar() {
    final w = _sidebarExpanded ? 240.0 : 72.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      width: w,
      decoration: const BoxDecoration(
        color: Color(0xFF0D1117),
        border: Border(right: BorderSide(color: Color(0xFF21262D), width: 1)),
      ),
      child: Column(
        children: [
          _sidebarHeader(),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              children: List.generate(
                _navItems.length,
                (i) => _navTile(i),
              ),
            ),
          ),
          const Divider(color: Color(0xFF21262D), height: 1),
          _settingsTile(),
          _userTile(),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _sidebarHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                'PH',
                style: GoogleFonts.barlowCondensed(
                  color: const Color(0xFF0D1117),
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          if (_sidebarExpanded) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'ABELS POWER-HOUSE',
                style: GoogleFonts.barlowCondensed(
                  color: const Color(0xFFE6EDF3),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.menu_open,
                  color: Color(0xFF8B949E), size: 18),
              onPressed: () =>
                  setState(() => _sidebarExpanded = !_sidebarExpanded),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ] else ...[
            const Spacer(),
            IconButton(
              icon:
                  const Icon(Icons.menu, color: Color(0xFF8B949E), size: 18),
              onPressed: () =>
                  setState(() => _sidebarExpanded = !_sidebarExpanded),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _navTile(int index) {
    final item = _navItems[index];
    final active = _navIndex == index;
    return _NavTile(
      icon: item.icon,
      label: item.label,
      active: active,
      expanded: _sidebarExpanded,
      onTap: () => setState(() => _navIndex = index),
    );
  }

  Widget _settingsTile() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: _NavTile(
        icon: Icons.settings_outlined,
        label: 'Settings',
        active: _navIndex == 6,
        expanded: _sidebarExpanded,
        onTap: () => setState(() => _navIndex = 6),
      ),
    );
  }

  Widget _userTile() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: _user.color,
              child: Text(
                _user.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (_sidebarExpanded) ...[
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _user.name,
                      style: GoogleFonts.spaceGrotesk(
                        color: const Color(0xFFE6EDF3),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _user.email,
                      style: GoogleFonts.spaceGrotesk(
                        color: const Color(0xFF8B949E),
                        fontSize: 10,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout_outlined,
                    color: Color(0xFF8B949E), size: 16),
                onPressed: () => Navigator.pushReplacementNamed(context, '/'),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'Sign out',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _drawer() {
    return Drawer(
      backgroundColor: const Color(0xFF0D1117),
      child: _sidebar(),
    );
  }

  // ── Main content ───────────────────────────────────────────────────────────

  Widget _mainContent(bool narrow) {
    return Column(children: [
      _topBar(narrow),
      Expanded(child: _screenForIndex(_navIndex)),
    ]);
  }

  Widget _screenForIndex(int idx) => switch (idx) {
    0 => _dashboardBody(),
    1 => const InventoryScreen(),
    2 => const OrdersScreen(),
    3 => const ShipmentsScreen(),
    4 => const SuppliersScreen(),
    5 => const ReportsScreen(),
    6 => const SettingsScreen(),
    _ => _dashboardBody(),
  };

  Widget _topBar(bool narrow) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Color(0xFF0D1117),
        border: Border(bottom: BorderSide(color: Color(0xFF21262D), width: 1)),
      ),
      child: Row(children: [
        if (narrow)
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu, color: Color(0xFF8B949E)),
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
        Text(
          '$greeting, ${_user.name.split(' ').first}',
          style: GoogleFonts.barlowCondensed(
            color: const Color(0xFFE6EDF3),
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const Spacer(),
        // Search bar
        GestureDetector(
          onTap: _showSearch,
          child: Container(
            width: 220,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFF161B22),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFF30363D)),
            ),
            child: Row(children: [
              const SizedBox(width: 10),
              const Icon(Icons.search, color: Color(0xFF8B949E), size: 16),
              const SizedBox(width: 8),
              Text(
                'Search...',
                style: GoogleFonts.spaceGrotesk(
                  color: const Color(0xFF484F58),
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D1117),
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: const Color(0xFF30363D)),
                ),
                child: Text('⌘K', style: GoogleFonts.spaceGrotesk(
                  color: const Color(0xFF484F58), fontSize: 9)),
              ),
            ]),
          ),
        ),
        const SizedBox(width: 12),
        // Notification bell
        Stack(children: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined,
                color: Color(0xFF8B949E)),
            onPressed: () {},
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFFF59E0B),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ]),
        // User avatar
        CircleAvatar(
          radius: 16,
          backgroundColor: _user.color,
          child: Text(
            _user.initials,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ]),
    );
  }

  Widget _dashboardBody() {
    return ListenableBuilder(
      listenable: WarehouseData.instance,
      builder: (context, _) => _dashboardContent(),
    );
  }

  Widget _dashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Row(children: [
            Text(
              'OVERVIEW',
              style: GoogleFonts.barlowCondensed(
                color: const Color(0xFF8B949E),
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Container(height: 1, color: const Color(0xFF21262D))),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF161B22),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFF30363D)),
              ),
              child: Text(
                'Apr 28, 2026',
                style: GoogleFonts.spaceGrotesk(
                  color: const Color(0xFF8B949E),
                  fontSize: 11,
                ),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          // Stats row
          LayoutBuilder(
            builder: (_, constraints) {
              final cols = constraints.maxWidth > 700 ? 4 : 2;
              return _statsGrid(cols);
            },
          ),
          const SizedBox(height: 28),
          // Bottom section
          LayoutBuilder(
            builder: (_, constraints) {
              if (constraints.maxWidth > 800) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 60, child: _ordersTable()),
                    const SizedBox(width: 20),
                    Expanded(flex: 40, child: _categoryPanel()),
                  ],
                );
              }
              return Column(children: [
                _ordersTable(),
                const SizedBox(height: 20),
                _categoryPanel(),
              ]);
            },
          ),
        ],
      ),
    );
  }

  Widget _statsGrid(int cols) {
    final data = WarehouseData.instance;
    final stats = [
      (
        label: 'TOTAL SKUs',
        value: '${data.totalSkus}',
        trend: '${data.products.length} products tracked',
        up: true,
        accent: const Color(0xFFE6EDF3),
        icon: Icons.inventory_2_outlined,
      ),
      (
        label: 'PENDING ORDERS',
        value: '${data.pendingOrders}',
        trend: '${data.processingOrders} processing',
        up: data.pendingOrders < 5,
        accent: const Color(0xFFF59E0B),
        icon: Icons.receipt_long_outlined,
      ),
      (
        label: 'IN TRANSIT',
        value: '${data.shippedToday}',
        trend: '${data.shipments.length} total shipments',
        up: true,
        accent: const Color(0xFF3FB950),
        icon: Icons.local_shipping_outlined,
      ),
      (
        label: 'LOW STOCK ALERTS',
        value: '${data.lowStockCount}',
        trend: data.lowStockCount > 0 ? 'Needs attention' : 'All stocked',
        up: data.lowStockCount == 0,
        accent: const Color(0xFFF85149),
        icon: Icons.warning_amber_outlined,
      ),
    ];

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: stats.map((s) {
        return SizedBox(
          width: cols == 4
              ? (MediaQuery.of(context).size.width -
                      (_sidebarExpanded ? 240 : 72) -
                      48 -
                      48) /
                  4
              : (MediaQuery.of(context).size.width - 48 - 16) / 2,
          child: _StatCard(
            label: s.label,
            value: s.value,
            trend: s.trend,
            trendUp: s.up,
            accent: s.accent,
            icon: s.icon,
          ),
        );
      }).toList(),
    );
  }

  Widget _ordersTable() {
    final recentOrders = WarehouseData.instance.orders.take(6).toList();
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Row(children: [
              Text(
                'RECENT ORDERS',
                style: GoogleFonts.barlowCondensed(
                  color: const Color(0xFFE6EDF3),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() => _navIndex = 2),
                child: Text(
                  'View all',
                  style: GoogleFonts.spaceGrotesk(
                    color: const Color(0xFFF59E0B),
                    fontSize: 12,
                  ),
                ),
              ),
            ]),
          ),
          // Table header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            color: const Color(0xFF0D1117),
            child: Row(children: [
              _th('ORDER', flex: 2),
              _th('CUSTOMER', flex: 3),
              _th('ITEMS', flex: 2),
              _th('STATUS', flex: 2),
              _th('DATE', flex: 3),
            ]),
          ),
          // Rows from real data
          ...recentOrders.map((o) {
            final statusColors = <String, Color>{
              'Shipped': const Color(0xFF4285F4),
              'Processing': const Color(0xFFF59E0B),
              'Pending': const Color(0xFF8B949E),
              'Delivered': const Color(0xFF3FB950),
              'Cancelled': const Color(0xFFF85149),
            };
            final color = statusColors[o.status] ?? const Color(0xFF8B949E);
            final d = o.createdAt;
            final now = DateTime.now();
            final diff = now.difference(d);
            String dateStr;
            if (diff.inHours < 24) {
              dateStr = 'Today, ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';
            } else if (diff.inDays == 1) {
              dateStr = 'Yesterday';
            } else {
              const months = ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
              dateStr = '${months[d.month]} ${d.day}';
            }
            return _OrderRow(
              order: {
                'id': o.id,
                'customer': o.customer,
                'items': '${o.totalItems} items',
                'status': o.status,
                'date': dateStr,
              },
              statusColor: color,
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _th(String label, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        style: GoogleFonts.spaceGrotesk(
          color: const Color(0xFF484F58),
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _categoryPanel() {
    final valByCategory = WarehouseData.instance.valueByCategory;
    final total = valByCategory.values.fold(0.0, (a, b) => a + b);
    final catColors = <String, Color>{
      'Food & Beverages': const Color(0xFF3FB950),
      'Beverages': const Color(0xFF4285F4),
      'Household Products': const Color(0xFFF59E0B),
      'Personal Care': const Color(0xFFEA4335),
      'Electronics': const Color(0xFF9E7BFF),
      'Textiles': const Color(0xFFE36209),
    };
    final entries = valByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Text(
              'INVENTORY BY CATEGORY',
              style: GoogleFonts.barlowCondensed(
                color: const Color(0xFFE6EDF3),
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFF30363D)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              children: entries.map((e) {
                final pct = total > 0 ? (e.value / total * 100).round() : 0;
                final color = catColors[e.key] ?? const Color(0xFF8B949E);
                final qty = WarehouseData.instance.products
                    .where((p) => p.category == e.key)
                    .fold(0, (s, p) => s + p.quantity);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: _CategoryBar(
                    name: e.key,
                    count: qty,
                    pct: pct,
                    color: color,
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _quickAction(Icons.add_circle_outline, 'Add SKU',
                    onTap: () => setState(() => _navIndex = 1)),
                _quickAction(Icons.qr_code_scanner_outlined, 'Scan',
                    onTap: () => setState(() => _navIndex = 1)),
                _quickAction(Icons.bar_chart_outlined, 'Reports',
                    onTap: () => setState(() => _navIndex = 5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickAction(IconData icon, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF0D1117),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF30363D)),
          ),
          child: Icon(icon, color: const Color(0xFF8B949E), size: 20),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.spaceGrotesk(
            color: const Color(0xFF8B949E),
            fontSize: 11,
          ),
        ),
      ],
    ));
  }

  void _showSearch() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Search',
      barrierColor: Colors.transparent,
      transitionDuration: Duration.zero,
      pageBuilder: (_, __, ___) => SearchOverlay(
        onNavigate: (idx) => setState(() => _navIndex = idx),
      ),
    );
  }

}

// ── Nav tile ──────────────────────────────────────────────────────────────────

class _NavTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool active;
  final bool expanded;
  final VoidCallback onTap;

  const _NavTile({
    required this.icon,
    required this.label,
    required this.active,
    required this.expanded,
    required this.onTap,
  });

  @override
  State<_NavTile> createState() => _NavTileState();
}

class _NavTileState extends State<_NavTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.active
        ? const Color(0xFF21262D)
        : _hovered
            ? const Color(0xFF161B22)
            : Colors.transparent;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          margin: const EdgeInsets.symmetric(vertical: 1),
          padding: EdgeInsets.symmetric(
            horizontal: widget.expanded ? 12 : 0,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(6),
            border: widget.active
                ? const Border(
                    left: BorderSide(color: Color(0xFFF59E0B), width: 3))
                : const Border(
                    left: BorderSide(color: Colors.transparent, width: 3)),
          ),
          child: Row(
            mainAxisAlignment: widget.expanded
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              if (widget.active && widget.expanded) const SizedBox(width: 1),
              Icon(
                widget.icon,
                size: 18,
                color: widget.active
                    ? const Color(0xFFF59E0B)
                    : const Color(0xFF8B949E),
              ),
              if (widget.expanded) ...[
                const SizedBox(width: 12),
                Text(
                  widget.label,
                  style: GoogleFonts.spaceGrotesk(
                    color: widget.active
                        ? const Color(0xFFE6EDF3)
                        : const Color(0xFF8B949E),
                    fontSize: 14,
                    fontWeight: widget.active
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Stat card ─────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String trend;
  final bool trendUp;
  final Color accent;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.trend,
    required this.trendUp,
    required this.accent,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(color: accent, width: 3),
          top: const BorderSide(color: Color(0xFF30363D), width: 0.5),
          right: const BorderSide(color: Color(0xFF30363D), width: 0.5),
          bottom: const BorderSide(color: Color(0xFF30363D), width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.spaceGrotesk(
                  color: const Color(0xFF8B949E),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
              Icon(icon, color: accent, size: 16),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.barlowCondensed(
              color: const Color(0xFFE6EDF3),
              fontSize: 40,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Icon(
              trendUp ? Icons.trending_up : Icons.trending_down,
              size: 13,
              color: trendUp
                  ? const Color(0xFF3FB950)
                  : const Color(0xFFF85149),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                trend,
                style: GoogleFonts.spaceGrotesk(
                  color: trendUp
                      ? const Color(0xFF3FB950)
                      : const Color(0xFFF85149),
                  fontSize: 11,
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

// ── Order row ─────────────────────────────────────────────────────────────────

class _OrderRow extends StatefulWidget {
  final Map<String, String> order;
  final Color statusColor;

  const _OrderRow({required this.order, required this.statusColor});

  @override
  State<_OrderRow> createState() => _OrderRowState();
}

class _OrderRowState extends State<_OrderRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        color: _hovered
            ? const Color(0xFF1C2128)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(children: [
          Expanded(
            flex: 2,
            child: Text(
              widget.order['id']!,
              style: GoogleFonts.spaceGrotesk(
                color: const Color(0xFFF59E0B),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              widget.order['customer']!,
              style: GoogleFonts.spaceGrotesk(
                color: const Color(0xFFE6EDF3),
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              widget.order['items']!,
              style: GoogleFonts.spaceGrotesk(
                color: const Color(0xFF8B949E),
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: widget.statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                widget.order['status']!,
                style: GoogleFonts.spaceGrotesk(
                  color: widget.statusColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              widget.order['date']!,
              style: GoogleFonts.spaceGrotesk(
                color: const Color(0xFF8B949E),
                fontSize: 12,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ── Category bar ──────────────────────────────────────────────────────────────

class _CategoryBar extends StatelessWidget {
  final String name;
  final int count;
  final int pct;
  final Color color;

  const _CategoryBar({
    required this.name,
    required this.count,
    required this.pct,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(
            child: Text(
              name,
              style: GoogleFonts.spaceGrotesk(
                color: const Color(0xFFE6EDF3),
                fontSize: 13,
              ),
            ),
          ),
          Text(
            '${count.toString()} units',
            style: GoogleFonts.spaceGrotesk(
              color: const Color(0xFF8B949E),
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 32,
            child: Text(
              '$pct%',
              style: GoogleFonts.spaceGrotesk(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: pct / 100,
            backgroundColor: const Color(0xFF30363D),
            color: color,
            minHeight: 5,
          ),
        ),
      ],
    );
  }
}
