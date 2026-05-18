import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_application_1/core/constants/app_color.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'package:flutter_application_1/view/widgets/common_widgets.dart';
import 'privacy_policy_screen.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final result = await AuthService.register(
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                'Compte créé ! Connectez-vous.',
                style: GoogleFonts.inter(color: Colors.white),
              ),
            ],
          ),
          backgroundColor: AppColor.accentEmerald,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.errorMessage ?? 'Inscription échouée. Réessayez.',
            style: GoogleFonts.inter(color: Colors.white),
          ),
          backgroundColor: AppColor.errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayoutWrapper(
      formKey: _formKey,
      children: [
        SizedBox(height: MediaQuery.of(context).padding.top + 20),

        // ── Back button ───────────────────────────────────────────
        Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColor.surfaceColor2,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColor.whiteBorder),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        )
            .animate()
            .fadeIn(duration: 400.ms)
            .slideX(begin: -0.3, end: 0),

        const SizedBox(height: 24),

        // ── Header ────────────────────────────────────────────────
        Text(
          'Créer un compte',
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
        )
            .animate()
            .fadeIn(delay: 100.ms, duration: 500.ms)
            .slideY(begin: 0.2, end: 0),

        const SizedBox(height: 6),

        Text(
          'Rejoignez la communauté SpotFinder ✨',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColor.textSecondaryColor,
          ),
        )
            .animate()
            .fadeIn(delay: 200.ms, duration: 500.ms),

        const SizedBox(height: 32),

        // ── Username ──────────────────────────────────────────────
        SpotFinderTextField(
          label: 'Nom d\'utilisateur',
          hintText: 'johnDoe',
          controller: _usernameController,
          prefixIcon: Icons.person_outline_rounded,
          validator: (value) {
            if (value == null || value.trim().isEmpty) return 'Nom d\'utilisateur requis';
            if (value.trim().length < 3) return 'Minimum 3 caractères';
            return null;
          },
        )
            .animate()
            .fadeIn(delay: 250.ms, duration: 500.ms)
            .slideY(begin: 0.3, end: 0),

        const SizedBox(height: 16),

        // ── Email ─────────────────────────────────────────────────
        SpotFinderTextField(
          label: 'Email',
          hintText: 'votre@email.com',
          controller: _emailController,
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.trim().isEmpty) return 'Email requis';
            final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
            if (!emailRegex.hasMatch(value.trim())) return 'Adresse email invalide';
            return null;
          },
        )
            .animate()
            .fadeIn(delay: 350.ms, duration: 500.ms)
            .slideY(begin: 0.3, end: 0),

        const SizedBox(height: 16),

        // ── Password ──────────────────────────────────────────────
        SpotFinderTextField(
          label: 'Mot de passe',
          hintText: '••••••••',
          controller: _passwordController,
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              color: AppColor.iconColor,
              size: 20,
            ),
            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) return 'Mot de passe requis';
            if (value.length < 6) return 'Minimum 6 caractères';
            return null;
          },
        )
            .animate()
            .fadeIn(delay: 450.ms, duration: 500.ms)
            .slideY(begin: 0.3, end: 0),

        const SizedBox(height: 16),

        // ── Confirm Password ──────────────────────────────────────
        SpotFinderTextField(
          label: 'Confirmer le mot de passe',
          hintText: '••••••••',
          controller: _confirmPasswordController,
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: _obscureConfirmPassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscureConfirmPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              color: AppColor.iconColor,
              size: 20,
            ),
            onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) return 'Confirmez votre mot de passe';
            if (value != _passwordController.text) return 'Les mots de passe ne correspondent pas';
            return null;
          },
        )
            .animate()
            .fadeIn(delay: 550.ms, duration: 500.ms)
            .slideY(begin: 0.3, end: 0),

        const SizedBox(height: 28),

        // ── Register button ───────────────────────────────────────
        SpotFinderButton(
          text: _isLoading ? '' : 'Créer mon compte',
          onPressed: _isLoading ? () {} : _handleRegister,
          child: _isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : null,
        )
            .animate()
            .fadeIn(delay: 600.ms, duration: 500.ms)
            .slideY(begin: 0.3, end: 0),

        const SizedBox(height: 20),

        // ── T&C ──────────────────────────────────────────────────
        Column(
          children: [
            Text(
              'En créant un compte, vous acceptez nos',
              style: GoogleFonts.inter(
                color: AppColor.textSecondaryColor,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {},
                  child: Text(
                    'Conditions d\'utilisation',
                    style: GoogleFonts.inter(
                      color: AppColor.buttonPrimaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColor.buttonPrimaryColor,
                    ),
                  ),
                ),
                Text(
                  '  &  ',
                  style: GoogleFonts.inter(
                    color: AppColor.textSecondaryColor,
                    fontSize: 12,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
                  ),
                  child: Text(
                    'Politique de confidentialité',
                    style: GoogleFonts.inter(
                      color: AppColor.buttonPrimaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColor.buttonPrimaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        )
            .animate()
            .fadeIn(delay: 650.ms, duration: 400.ms),

        const SizedBox(height: 20),

        // ── Already have an account ────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Déjà un compte ? ',
              style: GoogleFonts.inter(
                color: AppColor.textSecondaryColor,
                fontSize: 13,
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Text(
                'Se connecter',
                style: GoogleFonts.poppins(
                  color: AppColor.buttonPrimaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        )
            .animate()
            .fadeIn(delay: 700.ms, duration: 400.ms),

        SizedBox(height: MediaQuery.of(context).padding.bottom + 24),
      ],
    );
  }
}
