import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import '../../../utils/navigation.dart';
import 'package:flutter_application_1/core/constants/app_color.dart';
import 'package:flutter_application_1/view/widgets/common_widgets.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'package:flutter_application_1/view/screens/admin/admin_dashboard_screen.dart';
import 'package:flutter_application_1/view/screens/manager/manager_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final result = await AuthService.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.success) {
      final String role = result.userRole ?? '';
      if (role == 'admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
        );
      } else if (role == 'manager') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ManagerDashboardScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Navigation()),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.errorMessage ?? 'Connexion échouée. Réessayez.',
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

  Future<void> _executeGoogleSignIn() async {
    setState(() => _isGoogleLoading = true);
    final result = await AuthService.signInWithGoogle();
    if (!mounted) return;
    setState(() => _isGoogleLoading = false);

    if (result.success) {
      final String role = result.userRole ?? '';
      if (role == 'admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
        );
      } else if (role == 'manager') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ManagerDashboardScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Navigation()),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.errorMessage ?? 'Connexion Google échouée.',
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

  void _handleGoogleSignIn() {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return Dialog(
          backgroundColor: AppColor.surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColor.glassBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Google G logo
                Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: Center(
                    child: Text(
                      'G',
                      style: GoogleFonts.inter(
                        color: const Color(0xFF4285F4),
                        fontWeight: FontWeight.w700,
                        fontSize: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Connexion avec Google',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Entrez votre adresse email pour continuer',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColor.textSecondaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                TextField(
                  style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'votre@email.com',
                    hintStyle: GoogleFonts.inter(color: AppColor.iconColor),
                    filled: true,
                    fillColor: AppColor.inputFillColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColor.glassBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColor.whiteBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColor.buttonPrimaryColor,
                        width: 1.5,
                      ),
                    ),
                    prefixIcon: const Icon(Icons.email_outlined, color: AppColor.iconColor, size: 18),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: SpotFinderButton(
                    text: 'Continuer avec Google',
                    onPressed: () {
                      Navigator.pop(ctx);
                      _executeGoogleSignIn();
                    },
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4285F4), Color(0xFF1A73E8)],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().scale(
              begin: const Offset(0.85, 0.85),
              duration: 300.ms,
              curve: Curves.easeOutBack,
            );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayoutWrapper(
      formKey: _formKey,
      children: [
        SizedBox(height: MediaQuery.of(context).padding.top + 20),

        // ── Logo ──────────────────────────────────────────────────
        const SpotFinderLogo()
            .animate()
            .fadeIn(duration: 600.ms)
            .slideY(begin: -0.2, end: 0),

        const SizedBox(height: 32),

        // ── Welcome text ─────────────────────────────────────────
        Text(
          'Bon retour ! 👋',
          style: GoogleFonts.poppins(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
        )
            .animate()
            .fadeIn(delay: 200.ms, duration: 500.ms)
            .slideX(begin: -0.2, end: 0),

        const SizedBox(height: 6),
        Text(
          'Connectez-vous à votre compte',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColor.textSecondaryColor,
          ),
        )
            .animate()
            .fadeIn(delay: 300.ms, duration: 500.ms),

        const SizedBox(height: 32),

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
            if (!emailRegex.hasMatch(value)) return 'Adresse email invalide';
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
              _obscurePassword
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
              color: AppColor.iconColor,
              size: 20,
            ),
            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) return 'Mot de passe requis';
            return null;
          },
        )
            .animate()
            .fadeIn(delay: 450.ms, duration: 500.ms)
            .slideY(begin: 0.3, end: 0),

        // ── Forgot password ───────────────────────────────────────
        Align(
          alignment: Alignment.centerRight,
          child: CustomTextButton(
            text: 'Mot de passe oublié ?',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
            ),
            fontSize: 12,
          ),
        )
            .animate()
            .fadeIn(delay: 500.ms, duration: 400.ms),

        const SizedBox(height: 24),

        // ── Login button ──────────────────────────────────────────
        SpotFinderButton(
          text: _isLoading ? '' : 'Se connecter',
          onPressed: _isLoading ? () {} : _handleLogin,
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
            .fadeIn(delay: 550.ms, duration: 500.ms)
            .slideY(begin: 0.3, end: 0),

        const SizedBox(height: 16),

        // ── Divider ───────────────────────────────────────────────
        Row(
          children: [
            const Expanded(child: Divider(color: AppColor.whiteBorder)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'ou',
                style: GoogleFonts.inter(
                  color: AppColor.textSecondaryColor,
                  fontSize: 13,
                ),
              ),
            ),
            const Expanded(child: Divider(color: AppColor.whiteBorder)),
          ],
        )
            .animate()
            .fadeIn(delay: 600.ms, duration: 400.ms),

        const SizedBox(height: 16),

        // ── Google Sign In ────────────────────────────────────────
        GoogleSignInButton(
          onPressed: _isGoogleLoading ? () {} : _handleGoogleSignIn,
        )
            .animate()
            .fadeIn(delay: 650.ms, duration: 500.ms)
            .slideY(begin: 0.3, end: 0),

        const SizedBox(height: 32),

        // ── Sign Up link ──────────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Pas encore sur SpotFinder ? ',
              style: GoogleFonts.inter(
                color: AppColor.textSecondaryColor,
                fontSize: 13,
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterScreen()),
              ),
              child: Text(
                'S\'inscrire',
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
