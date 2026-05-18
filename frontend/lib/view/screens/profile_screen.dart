import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_application_1/core/constants/app_color.dart';
import 'edit_profile_screen.dart';
import 'favourites_screen.dart';
import 'authentification/login_screen.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'dart:convert';
import 'dart:typed_data';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _userName = 'User';
  String _userEmail = 'user@example.com';
  Uint8List? _profileBytes;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final name = await AuthService.getUsername();
    final email = await AuthService.getEmail();
    final photoBase64 = await AuthService.getPhoto();
    if (mounted) {
      setState(() {
        if (name != null && name.isNotEmpty) _userName = name;
        if (email != null && email.isNotEmpty) _userEmail = email;
        if (photoBase64 != null && photoBase64.isNotEmpty) {
          try {
            _profileBytes = base64Decode(photoBase64);
          } catch (e) {
            debugPrint('Failed to decode photo: $e');
          }
        } else {
          _profileBytes = null;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColor.bgGradient),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── Header Title ──────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Mon Profil',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColor.surfaceColor2,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColor.whiteBorder),
                    ),
                    child: const Icon(
                      Icons.settings_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: -0.2, end: 0),

              const SizedBox(height: 32),

              // ── Avatar with gradient ring ─────────────────────────
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [
                          AppColor.buttonPrimaryColor,
                          AppColor.buttonSecondaryColor,
                          AppColor.accentFuchsia,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.buttonPrimaryColor.withOpacity(0.4),
                          blurRadius: 24,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColor.primaryColor,
                      ),
                      child: ClipOval(
                        child: _profileBytes != null
                            ? Image.memory(
                                _profileBytes!,
                                fit: BoxFit.cover,
                                width: 104,
                                height: 104,
                              )
                            : Container(
                                color: AppColor.surfaceColor,
                                child: Center(
                                  child: Text(
                                    _userName.isNotEmpty
                                        ? _userName[0].toUpperCase()
                                        : 'U',
                                    style: GoogleFonts.poppins(
                                      fontSize: 40,
                                      fontWeight: FontWeight.w700,
                                      color: AppColor.buttonPrimaryColor,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                  // Edit badge
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: AppColor.primaryGradient,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColor.primaryColor, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.buttonPrimaryColor.withOpacity(0.4),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.edit_rounded, color: Colors.white, size: 15),
                  ),
                ],
              )
                  .animate()
                  .scale(
                    begin: const Offset(0.7, 0.7),
                    duration: 600.ms,
                    curve: Curves.elasticOut,
                  )
                  .fadeIn(duration: 400.ms),

              const SizedBox(height: 18),

              // ── Name & Email ──────────────────────────────────────
              Text(
                _userName,
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
              )
                  .animate()
                  .fadeIn(delay: 200.ms, duration: 500.ms)
                  .slideY(begin: 0.2, end: 0),

              const SizedBox(height: 4),

              Text(
                _userEmail,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColor.textSecondaryColor,
                ),
              )
                  .animate()
                  .fadeIn(delay: 300.ms, duration: 500.ms),

              const SizedBox(height: 8),

              // ── Role badge ────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColor.buttonPrimaryColor, AppColor.buttonSecondaryColor],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.buttonPrimaryColor.withOpacity(0.3),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Text(
                  'Étudiant ✦',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: 400.ms, duration: 400.ms),

              const SizedBox(height: 36),

              // ── Stats row ─────────────────────────────────────────
              Row(
                children: [
                  Expanded(child: _buildStat('12', 'Réservations')),
                  _buildStatDivider(),
                  Expanded(child: _buildStat('5', 'Favoris')),
                  _buildStatDivider(),
                  Expanded(child: _buildStat('4.8', 'Avis moyen')),
                ],
              )
                  .animate()
                  .fadeIn(delay: 450.ms, duration: 500.ms)
                  .slideY(begin: 0.2, end: 0),

              const SizedBox(height: 32),

              // ── Menu items ────────────────────────────────────────
              ...[
                _ProfileMenuItem(
                  icon: Icons.person_outline_rounded,
                  title: 'Modifier le profil',
                  subtitle: 'Nom, photo, informations',
                  gradient: const LinearGradient(
                    colors: [AppColor.buttonPrimaryColor, AppColor.buttonSecondaryColor],
                  ),
                  delay: 500,
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                    );
                    if (result == true) _loadUserData();
                  },
                ),
                _ProfileMenuItem(
                  icon: Icons.favorite_rounded,
                  title: 'Mes Favoris',
                  subtitle: 'Espaces sauvegardés',
                  gradient: const LinearGradient(
                    colors: [AppColor.accentFuchsia, AppColor.buttonSecondaryColor],
                  ),
                  delay: 600,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FavouritesScreen()),
                  ),
                ),
                _ProfileMenuItem(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: 'Gérer mes alertes',
                  gradient: const LinearGradient(
                    colors: [AppColor.accentTeal, AppColor.buttonPrimaryColor],
                  ),
                  delay: 700,
                  onTap: () {},
                ),
                _ProfileMenuItem(
                  icon: Icons.help_outline_rounded,
                  title: 'Aide & Support',
                  subtitle: 'FAQ, contactez-nous',
                  gradient: const LinearGradient(
                    colors: [AppColor.accentAmber, Color(0xFFF97316)],
                  ),
                  delay: 800,
                  onTap: () {},
                ),
              ],

              const SizedBox(height: 8),

              // ── Logout ────────────────────────────────────────────
              GestureDetector(
                onTap: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColor.errorColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColor.errorColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.logout_rounded,
                        color: AppColor.errorColor,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Se déconnecter',
                        style: GoogleFonts.poppins(
                          color: AppColor.errorColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: 900.ms, duration: 400.ms)
                  .slideY(begin: 0.2, end: 0),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: AppColor.textSecondaryColor,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 36,
      color: AppColor.whiteBorder,
    );
  }
}

// ── Profile Menu Item ─────────────────────────────────────────────────────────
class _ProfileMenuItem extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final LinearGradient gradient;
  final VoidCallback onTap;
  final int delay;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
    required this.delay,
  });

  @override
  _ProfileMenuItemState createState() => _ProfileMenuItemState();
}

class _ProfileMenuItemState extends State<_ProfileMenuItem> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _isPressed ? AppColor.surfaceColor2 : AppColor.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColor.whiteBorder),
          boxShadow: _isPressed
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Icon container
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: widget.gradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: widget.gradient.colors.first.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(widget.icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    widget.subtitle,
                    style: GoogleFonts.inter(
                      color: AppColor.textSecondaryColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColor.iconColor,
              size: 15,
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: widget.delay), duration: 400.ms)
        .slideX(begin: 0.2, end: 0);
  }
}
