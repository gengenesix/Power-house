import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/app_user.dart';

class AccountPickerDialog extends StatefulWidget {
  const AccountPickerDialog({super.key});

  @override
  State<AccountPickerDialog> createState() => _AccountPickerDialogState();
}

class _AccountPickerDialogState extends State<AccountPickerDialog>
    with SingleTickerProviderStateMixin {
  bool _loading = false;
  AppUser? _selected;
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _scaleAnim = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _pick(AppUser user) async {
    setState(() {
      _selected = user;
      _loading = true;
    });
    await Future.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    Navigator.of(context).pop();
    Navigator.of(context).pushReplacementNamed('/dashboard', arguments: user);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: ScaleTransition(
          scale: _scaleAnim,
          child: _card(),
        ),
      ),
    );
  }

  Widget _card() {
    return Container(
      width: 400,
      constraints: const BoxConstraints(maxWidth: 400),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 32,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: _loading ? _loadingBody() : _pickerBody(),
    );
  }

  Widget _pickerBody() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
          child: Column(
            children: [
              _googleWordmark(),
              const SizedBox(height: 20),
              Text(
                'Choose an account',
                style: GoogleFonts.roboto(
                  color: const Color(0xFF202124),
                  fontSize: 22,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                'to continue to abels-powerhouse.app',
                style: GoogleFonts.roboto(
                  color: const Color(0xFF5F6368),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFE8EAED)),
        // Account tiles
        ...fakeAccounts.map(_accountTile),
        const Divider(height: 1, color: Color(0xFFE8EAED)),
        _useAnotherTile(),
        const Divider(height: 1, color: Color(0xFFE8EAED)),
        // Footer
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              _footerLink('English (UK)'),
              const Spacer(),
              _footerLink('Help'),
              _footerLink('Privacy'),
              _footerLink('Terms'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _loadingBody() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 44),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _googleWordmark(),
          const SizedBox(height: 28),
          if (_selected != null) ...[
            CircleAvatar(
              radius: 30,
              backgroundColor: _selected!.color,
              child: Text(
                _selected!.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _selected!.name,
              style: GoogleFonts.roboto(
                color: const Color(0xFF202124),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              _selected!.email,
              style: GoogleFonts.roboto(
                color: const Color(0xFF5F6368),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 28),
          ],
          const SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              color: Color(0xFF4285F4),
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Signing you in...',
            style: GoogleFonts.roboto(
              color: const Color(0xFF5F6368),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _accountTile(AppUser user) {
    return InkWell(
      onTap: () => _pick(user),
      hoverColor: const Color(0xFFF8F9FA),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: user.color,
              child: Text(
                user.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: GoogleFonts.roboto(
                      color: const Color(0xFF202124),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    user.email,
                    style: GoogleFonts.roboto(
                      color: const Color(0xFF5F6368),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Color(0xFF9AA0A6),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _useAnotherTile() {
    return InkWell(
      onTap: () {},
      hoverColor: const Color(0xFFF8F9FA),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F3F4),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add,
                color: Color(0xFF202124),
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Text(
              'Use another account',
              style: GoogleFonts.roboto(
                color: const Color(0xFF202124),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _footerLink(String label) {
    return TextButton(
      onPressed: () {},
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: GoogleFonts.roboto(
          color: const Color(0xFF5F6368),
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _googleWordmark() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text('G', style: GoogleFonts.roboto(color: const Color(0xFF4285F4), fontSize: 22, fontWeight: FontWeight.w700)),
        Text('o', style: GoogleFonts.roboto(color: const Color(0xFFEA4335), fontSize: 22, fontWeight: FontWeight.w400)),
        Text('o', style: GoogleFonts.roboto(color: const Color(0xFFFBBC04), fontSize: 22, fontWeight: FontWeight.w400)),
        Text('g', style: GoogleFonts.roboto(color: const Color(0xFF4285F4), fontSize: 22, fontWeight: FontWeight.w400)),
        Text('l', style: GoogleFonts.roboto(color: const Color(0xFF34A853), fontSize: 22, fontWeight: FontWeight.w400)),
        Text('e', style: GoogleFonts.roboto(color: const Color(0xFFEA4335), fontSize: 22, fontWeight: FontWeight.w400)),
      ],
    );
  }
}
