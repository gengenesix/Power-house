import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Status color ──────────────────────────────────────────────────────────────

Color statusColor(String status) => switch (status) {
      'In Stock' || 'Delivered' || 'Active' => const Color(0xFF3FB950),
      'Low Stock' || 'Processing' || 'In Transit' || 'Out for Delivery' => const Color(0xFFF59E0B),
      'Out of Stock' || 'Cancelled' => const Color(0xFFF85149),
      'Pending' || 'Preparing' => const Color(0xFF8B949E),
      'Shipped' => const Color(0xFF4285F4),
      _ => const Color(0xFF8B949E),
    };

// ── Status badge ──────────────────────────────────────────────────────────────

class PHBadge extends StatelessWidget {
  final String label;
  const PHBadge(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = statusColor(label);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: c.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: GoogleFonts.spaceGrotesk(color: c, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ── Form field ────────────────────────────────────────────────────────────────

class PHField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool readOnly;

  const PHField(this.label, this.controller, {super.key, this.hint, this.keyboardType, this.maxLines = 1, this.readOnly = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          readOnly: readOnly,
          style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.spaceGrotesk(color: const Color(0xFF484F58), fontSize: 13),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF30363D))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFF59E0B))),
            fillColor: const Color(0xFF0D1117),
            filled: true,
          ),
        ),
      ],
    );
  }
}

// ── Dropdown ──────────────────────────────────────────────────────────────────

class PHDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const PHDropdown(this.label, this.value, this.items, this.onChanged, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF8B949E), fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF0D1117),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFF30363D)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: const Color(0xFF161B22),
              style: GoogleFonts.spaceGrotesk(color: const Color(0xFFE6EDF3), fontSize: 13),
              items: items.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Primary button ────────────────────────────────────────────────────────────

class PHButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool outlined;

  const PHButton(this.label, {super.key, required this.onTap, this.icon, this.outlined = false});

  @override
  State<PHButton> createState() => _PHButtonState();
}

class _PHButtonState extends State<PHButton> {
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
            color: widget.outlined ? Colors.transparent : (_hov ? const Color(0xFFD97706) : const Color(0xFFF59E0B)),
            borderRadius: BorderRadius.circular(6),
            border: widget.outlined ? Border.all(color: const Color(0xFF30363D)) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 15, color: widget.outlined ? const Color(0xFF8B949E) : const Color(0xFF0D1117)),
                const SizedBox(width: 6),
              ],
              Text(widget.label, style: GoogleFonts.spaceGrotesk(color: widget.outlined ? const Color(0xFF8B949E) : const Color(0xFF0D1117), fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Section header ────────────────────────────────────────────────────────────

class PHSectionHeader extends StatelessWidget {
  final String title;
  const PHSectionHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(title, style: GoogleFonts.barlowCondensed(color: const Color(0xFF8B949E), fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 3)),
      const SizedBox(width: 12),
      Expanded(child: Container(height: 1, color: const Color(0xFF21262D))),
    ]);
  }
}

// ── Table header cell ─────────────────────────────────────────────────────────

class PHTableHeader extends StatelessWidget {
  final String label;
  final int flex;
  const PHTableHeader(this.label, {super.key, this.flex = 1});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(label, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF484F58), fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class PHEmpty extends StatelessWidget {
  final String message;
  final IconData icon;
  const PHEmpty(this.message, {super.key, this.icon = Icons.inbox_outlined});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: const Color(0xFF30363D), size: 48),
        const SizedBox(height: 12),
        Text(message, style: GoogleFonts.spaceGrotesk(color: const Color(0xFF484F58), fontSize: 14)),
      ]),
    );
  }
}
