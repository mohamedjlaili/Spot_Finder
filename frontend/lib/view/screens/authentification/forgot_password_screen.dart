import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_application_1/core/constants/app_color.dart';
import 'package:flutter_application_1/view/widgets/common_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayoutWrapper(
      formKey: _formKey,
      children: [
        SizedBox(height: MediaQuery.of(context).padding.top + 16),

        // Back button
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
        ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.3, end: 0),

        const SizedBox(height: 40),

        // Icon
        Center(
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColor.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColor.buttonPrimaryColor.withOpacity(0.4),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.lock_reset_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
        )
            .animate()
            .scale(
              begin: const Offset(0.5, 0.5),
              duration: 600.ms,
              curve: Curves.elasticOut,
            )
            .fadeIn(duration: 400.ms),

        const SizedBox(height: 28),

        Text(
          'Mot de passe oublié ?',
          style: GoogleFonts.poppins(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
          textAlign: TextAlign.center,
        )
            .animate()
            .fadeIn(delay: 200.ms, duration: 500.ms)
            .slideY(begin: 0.2, end: 0),

        const SizedBox(height: 10),

        Text(
          'Entrez votre email pour recevoir\nun lien de réinitialisation',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColor.textSecondaryColor,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        )
            .animate()
            .fadeIn(delay: 300.ms, duration: 500.ms),

        const SizedBox(height: 40),

        SpotFinderTextField(
          label: 'Email de récupération',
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
            .fadeIn(delay: 400.ms, duration: 500.ms)
            .slideY(begin: 0.3, end: 0),

        const SizedBox(height: 28),

        SpotFinderButton(
          text: 'Envoyer le lien',
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              // TODO: Implement password reset logic
            }
          },
        )
            .animate()
            .fadeIn(delay: 500.ms, duration: 500.ms)
            .slideY(begin: 0.3, end: 0),

        const SizedBox(height: 20),

        Center(
          child: GestureDetector(
            onTap: () {
              // TODO: Implement resend functionality
            },
            child: Text(
              'Renvoyer un lien ?',
              style: GoogleFonts.inter(
                color: AppColor.buttonPrimaryColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.underline,
                decorationColor: AppColor.buttonPrimaryColor,
              ),
            ),
          ),
        )
            .animate()
            .fadeIn(delay: 600.ms, duration: 400.ms),

        const Spacer(),
      ],
    );
  }
}
