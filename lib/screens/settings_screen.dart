import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/warehouse_data.dart';
import '../widgets/ph_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  int _tabIndex = 0;

  // Company settings
  final _companyCtrl = TextEditingController(text: 'Abels Power-House Ltd');
  final _emailCtrl = TextEditingController(text: 'ops@abels-powerhouse.com');
  final _phoneCtrl = TextEditingController(text: '+233 30 291 4455');
  final _addressCtrl = TextEditingController(
      text: 'No. 14, Industrial Area, Accra, Ghana');
  final _vatCtrl = TextEditingController(text: 'GH-VAT-0041928');
  String _currency = 'GHS (₵)';
  String _timezone = 'Africa/Accra (GMT+0)';

  // Warehouse settings
  final _warehouseNameCtrl = TextEditingController(text: 'Main Warehouse — Accra');
  final _capacityCtrl = TextEditingController(text: '50000');
  bool _lowStockAlerts = true;
  bool _autoReorder = false;
  int _defaultLowStockThreshold = 20;

  // Notification settings
  bool _emailNotifications = true;
  bool _orderUpdates = true;
  bool _shipmentUpdates = true;
  bool _lowStockNotif = true;
  bool _dailyReport = false;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
    _tab.addListener(() => setState(() => _tabIndex = _tab.index));
  }

  @override
  void dispose() {
    _tab.dispose();
    _companyCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _vatCtrl.dispose();
    _warehouseNameCtrl.dispose();
    _capacityCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _header(),
      _tabBar(),
      Expanded(child: _tabBody()),
    ]);
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('SETTINGS', style: GoogleFonts.barlowCondensed(
            color: const Color(0xFFE6EDF3), fontSize: 26,
            fontWeight: FontWeight.w700, letterSpacing: 2)),
          Text('Manage warehouse configuration', style: GoogleFonts.spaceGrotesk(
            color: const Color(0xFF8B949E), fontSize: 12)),
        ]),
      ]),
    );
  }

  Widget _tabBar() {
    const tabs = ['Company', 'Warehouse', 'Notifications', 'System'];
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF30363D))),
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final active = _tabIndex == i;
          return GestureDetector(
            onTap: () => _tab.animateTo(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(
                  color: active ? const Color(0xFFF59E0B) : Colors.transparent,
                  width: 2,
                )),
              ),
              child: Text(tabs[i], style: GoogleFonts.spaceGrotesk(
                color: active ? const Color(0xFFE6EDF3) : const Color(0xFF8B949E),
                fontSize: 13,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              )),
            ),
          );
        }),
      ),
    );
  }

  Widget _tabBody() {
    return TabBarView(
      controller: _tab,
      children: [
        _companyTab(),
        _warehouseTab(),
        _notificationsTab(),
        _systemTab(),
      ],
    );
  }

  Widget _companyTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _section('Company Information'),
        const SizedBox(height: 16),
        _card(Column(children: [
          Row(children: [
            Expanded(child: PHField('Company Name', _companyCtrl)),
            const SizedBox(width: 16),
            Expanded(child: PHField('VAT Number', _vatCtrl)),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: PHField('Email Address', _emailCtrl,
                keyboardType: TextInputType.emailAddress)),
            const SizedBox(width: 16),
            Expanded(child: PHField('Phone Number', _phoneCtrl,
                keyboardType: TextInputType.phone)),
          ]),
          const SizedBox(height: 14),
          PHField('Business Address', _addressCtrl, maxLines: 2),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: PHDropdown('Currency', _currency,
              ['GHS (₵)', 'USD (\$)', 'EUR (€)', 'GBP (£)'],
              (v) => setState(() => _currency = v!))),
            const SizedBox(width: 16),
            Expanded(child: PHDropdown('Timezone', _timezone,
              ['Africa/Accra (GMT+0)', 'Europe/London (GMT+1)', 'America/New_York (GMT-4)'],
              (v) => setState(() => _timezone = v!))),
          ]),
        ])),
        const SizedBox(height: 24),
        _section('Branding'),
        const SizedBox(height: 16),
        _card(Row(children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(child: Text('PH', style: GoogleFonts.barlowCondensed(
              color: const Color(0xFF0D1117), fontSize: 28,
              fontWeight: FontWeight.w900))),
          ),
          const SizedBox(width: 20),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PHButton('Upload Logo', onTap: () {}, icon: Icons.upload_outlined,
                outlined: true),
            const SizedBox(height: 8),
            Text('PNG or SVG, max 2MB',
              style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 11)),
          ]),
        ])),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          PHButton('Save Changes', onTap: _saveCompany, icon: Icons.save_outlined),
        ]),
      ]),
    );
  }

  Widget _warehouseTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _section('Warehouse Details'),
        const SizedBox(height: 16),
        _card(Column(children: [
          Row(children: [
            Expanded(child: PHField('Warehouse Name', _warehouseNameCtrl)),
            const SizedBox(width: 16),
            Expanded(child: PHField('Total Capacity (units)', _capacityCtrl,
                keyboardType: TextInputType.number)),
          ]),
          const SizedBox(height: 14),
          _infoRow('Registered Suppliers',
            '${WarehouseData.instance.suppliers.length} suppliers'),
          const SizedBox(height: 8),
          _infoRow('Total Products',
            '${WarehouseData.instance.products.length} SKUs'),
          const SizedBox(height: 8),
          _infoRow('Total Inventory Value',
            '₵${WarehouseData.instance.totalInventoryValue.toStringAsFixed(2)}'),
        ])),
        const SizedBox(height: 24),
        _section('Stock Management'),
        const SizedBox(height: 16),
        _card(Column(children: [
          _toggleRow('Low Stock Alerts', 'Get notified when items hit reorder level',
              _lowStockAlerts, (v) => setState(() => _lowStockAlerts = v)),
          const Divider(color: Color(0xFF30363D), height: 24),
          _toggleRow('Auto Reorder Suggestions', 'System suggests reorders when stock is low',
              _autoReorder, (v) => setState(() => _autoReorder = v)),
          const Divider(color: Color(0xFF30363D), height: 24),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Default Low Stock Threshold',
                style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13)),
              Text('Units before low stock alert triggers',
                style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 11)),
            ])),
            const SizedBox(width: 16),
            SizedBox(
              width: 80,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D1117),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF30363D)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _defaultLowStockThreshold,
                    dropdownColor: const Color(0xFF161B22),
                    style: GoogleFonts.spaceGrotesk(
                      color: const Color(0xFFE6EDF3), fontSize: 13),
                    items: [5, 10, 20, 50, 100].map((v) =>
                      DropdownMenuItem(value: v, child: Text('$v'))).toList(),
                    onChanged: (v) => setState(() => _defaultLowStockThreshold = v!),
                  ),
                ),
              ),
            ),
          ]),
        ])),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          PHButton('Save Changes', onTap: _saveWarehouse, icon: Icons.save_outlined),
        ]),
      ]),
    );
  }

  Widget _notificationsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _section('Notification Channels'),
        const SizedBox(height: 16),
        _card(_toggleRow('Email Notifications', 'Receive alerts via email',
            _emailNotifications, (v) => setState(() => _emailNotifications = v))),
        const SizedBox(height: 24),
        _section('Alert Types'),
        const SizedBox(height: 16),
        _card(Column(children: [
          _toggleRow('Order Updates', 'New orders and status changes',
              _orderUpdates, (v) => setState(() => _orderUpdates = v)),
          const Divider(color: Color(0xFF30363D), height: 24),
          _toggleRow('Shipment Updates', 'Shipment status and delivery notifications',
              _shipmentUpdates, (v) => setState(() => _shipmentUpdates = v)),
          const Divider(color: Color(0xFF30363D), height: 24),
          _toggleRow('Low Stock Alerts', 'Products approaching reorder level',
              _lowStockNotif, (v) => setState(() => _lowStockNotif = v)),
          const Divider(color: Color(0xFF30363D), height: 24),
          _toggleRow('Daily Summary Report', 'Receive daily operations digest at 8 AM',
              _dailyReport, (v) => setState(() => _dailyReport = v)),
        ])),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          PHButton('Save Preferences', onTap: _saveNotifications, icon: Icons.save_outlined),
        ]),
      ]),
    );
  }

  Widget _systemTab() {
    final data = WarehouseData.instance;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _section('System Information'),
        const SizedBox(height: 16),
        _card(Column(children: [
          _infoRow('Application', 'Abels Power-House WMS'),
          const SizedBox(height: 8),
          _infoRow('Version', '1.0.0'),
          const SizedBox(height: 8),
          _infoRow('Flutter Version', '3.38.1'),
          const SizedBox(height: 8),
          _infoRow('Platform', 'Web'),
          const SizedBox(height: 8),
          _infoRow('Last Updated', 'April 28, 2026'),
        ])),
        const SizedBox(height: 24),
        _section('Data Management'),
        const SizedBox(height: 16),
        _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Current Dataset', style: GoogleFonts.spaceGrotesk(
            color: const Color(0xFF8B949E), fontSize: 11,
            fontWeight: FontWeight.w600, letterSpacing: 0.5)),
          const SizedBox(height: 12),
          Row(children: [
            _statPill('${data.products.length}', 'Products', const Color(0xFF4285F4)),
            const SizedBox(width: 10),
            _statPill('${data.orders.length}', 'Orders', const Color(0xFF3FB950)),
            const SizedBox(width: 10),
            _statPill('${data.shipments.length}', 'Shipments', const Color(0xFFF59E0B)),
            const SizedBox(width: 10),
            _statPill('${data.suppliers.length}', 'Suppliers', const Color(0xFF8B949E)),
          ]),
          const SizedBox(height: 20),
          const Divider(color: Color(0xFF30363D)),
          const SizedBox(height: 16),
          Row(children: [
            PHButton('Export All Data', onTap: () {}, icon: Icons.download_outlined,
                outlined: true),
            const SizedBox(width: 12),
            PHButton('Clear Session Data', onTap: _confirmClear,
                icon: Icons.delete_sweep_outlined, outlined: true),
          ]),
        ])),
        const SizedBox(height: 24),
        _section('About'),
        const SizedBox(height: 16),
        _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Abels Power-House WMS is a warehouse management solution tailored '
              'for Ghanaian businesses. Manage inventory, orders, shipments and '
              'suppliers from a single command center.',
            style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E),
              fontSize: 13, height: 1.6)),
          const SizedBox(height: 16),
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
              ),
              child: Text('v1.0.0', style: GoogleFonts.spaceGrotesk(
                color: const Color(0xFFF59E0B), fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ]),
        ])),
      ]),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _section(String title) {
    return PHSectionHeader(title);
  }

  Widget _card(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      child: child,
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(children: [
      SizedBox(width: 200, child: Text(label, style: GoogleFonts.spaceGrotesk(
        color: const Color(0xFF8B949E), fontSize: 13))),
      Text(value, style: GoogleFonts.spaceGrotesk(
        color: const Color(0xFFE6EDF3), fontSize: 13, fontWeight: FontWeight.w600)),
    ]);
  }

  Widget _toggleRow(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: GoogleFonts.spaceGrotesk(
          color: const Color(0xFFE6EDF3), fontSize: 13)),
        Text(subtitle, style: GoogleFonts.spaceGrotesk(
          color: const Color(0xFF8B949E), fontSize: 11)),
      ])),
      Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFFF59E0B),
        inactiveTrackColor: const Color(0xFF30363D),
      ),
    ]);
  }

  Widget _statPill(String count, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(children: [
        Text(count, style: GoogleFonts.barlowCondensed(
          color: color, fontSize: 22, fontWeight: FontWeight.w700)),
        Text(label, style: GoogleFonts.spaceGrotesk(
          color: const Color(0xFF8B949E), fontSize: 11)),
      ]),
    );
  }

  void _saveCompany() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Company settings saved', style: GoogleFonts.spaceGrotesk(
        color: const Color(0xFF0D1117))),
      backgroundColor: const Color(0xFF3FB950),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
  }

  void _saveWarehouse() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Warehouse settings saved', style: GoogleFonts.spaceGrotesk(
        color: const Color(0xFF0D1117))),
      backgroundColor: const Color(0xFF3FB950),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
  }

  void _saveNotifications() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Notification preferences saved', style: GoogleFonts.spaceGrotesk(
        color: const Color(0xFF0D1117))),
      backgroundColor: const Color(0xFF3FB950),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
  }

  void _confirmClear() {
    showDialog(context: context, builder: (_) => Dialog(
      backgroundColor: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Color(0xFF30363D)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Clear Session Data', style: GoogleFonts.barlowCondensed(
            color: const Color(0xFFF85149), fontSize: 20,
            fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Text('This will reset all in-memory data back to the default demo dataset. '
            'This action cannot be undone.',
            style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 13)),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            PHButton('Cancel', onTap: () => Navigator.pop(context), outlined: true),
            const SizedBox(width: 10),
            _DangerButton('Clear Data', onTap: () {
              WarehouseData.instance.resetToDefaults();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Data reset to defaults', style: GoogleFonts.spaceGrotesk(
                  color: const Color(0xFF0D1117))),
                backgroundColor: const Color(0xFFF59E0B),
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 2),
              ));
            }),
          ]),
        ]),
      ),
    ));
  }
}

class _DangerButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _DangerButton(this.label, {required this.onTap});
  @override
  State<_DangerButton> createState() => _DangerButtonState();
}

class _DangerButtonState extends State<_DangerButton> {
  bool _hov = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: _hov ? const Color(0xFFDA3633) : const Color(0xFFF85149),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(widget.label, style: GoogleFonts.spaceGrotesk(
            color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }
}
