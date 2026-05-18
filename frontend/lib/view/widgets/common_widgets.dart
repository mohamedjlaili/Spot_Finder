import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_color.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Auth Layout Wrapper — fond avec mesh gradient animé
// ─────────────────────────────────────────────────────────────────────────────
class AuthLayoutWrapper extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final List<Widget> children;

  const AuthLayoutWrapper({
    Key? key,
    required this.formKey,
    required this.children,
  }) : super(key: key);

  @override
  State<AuthLayoutWrapper> createState() => _AuthLayoutWrapperState();
}

class _AuthLayoutWrapperState extends State<AuthLayoutWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Animated Background ──────────────────────────────────
          Container(decoration: AppTheme.getBackgroundDecoration()),

          // ── Floating orbs ────────────────────────────────────────
          AnimatedBuilder(
            animation: _bgController,
            builder: (context, _) {
              final t = _bgController.value;
              return Stack(
                children: [
                  Positioned(
                    top: -80 + 40 * t,
                    left: -60 + 30 * t,
                    child: _buildOrb(220, AppColor.buttonPrimaryColor, 0.12),
                  ),
                  Positioned(
                    bottom: 100 - 40 * t,
                    right: -80 + 30 * t,
                    child: _buildOrb(200, AppColor.accentFuchsia, 0.10),
                  ),
                  Positioned(
                    top: 300 + 20 * t,
                    right: -40 - 20 * t,
                    child: _buildOrb(160, AppColor.buttonSecondaryColor, 0.08),
                  ),
                ],
              );
            },
          ),

          // ── Form Content ─────────────────────────────────────────
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Form(
                      key: widget.formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: widget.children,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOrb(double size, Color color, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withOpacity(opacity),
            color.withOpacity(0),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SpotFinder Logo — floating animation
// ─────────────────────────────────────────────────────────────────────────────
class SpotFinderLogo extends StatelessWidget {
  final double size;
  const SpotFinderLogo({Key? key, this.size = 120}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          // Logo container with glow
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [
                  Color(0x406366F1),
                  Color(0x00000000),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColor.buttonPrimaryColor.withOpacity(0.3),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Image.asset(
                'assets/images/logo.png',
                height: size - 24,
                width: size - 24,
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(
                begin: 0,
                end: -8,
                duration: 2400.ms,
                curve: Curves.easeInOut,
              ),
          const SizedBox(height: 12),
          // App name
          Text(
            'SpotFinder',
            style: GoogleFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 600.ms)
              .slideY(begin: 0.3, end: 0),
          Text(
            'Trouvez votre espace idéal',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColor.textSecondaryColor,
            ),
          )
              .animate()
              .fadeIn(delay: 400.ms, duration: 600.ms),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.85, 0.85));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SpotFinderTextField — animated focus glow
// ─────────────────────────────────────────────────────────────────────────────
class SpotFinderTextField extends StatefulWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;

  const SpotFinderTextField({
    Key? key,
    required this.label,
    required this.hintText,
    required this.controller,
    required this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.validator,
    this.keyboardType = TextInputType.text,
  }) : super(key: key);

  @override
  State<SpotFinderTextField> createState() => _SpotFinderTextFieldState();
}

class _SpotFinderTextFieldState extends State<SpotFinderTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label.isNotEmpty) ...[
          Text(
            widget.label,
            style: GoogleFonts.poppins(
              color: _isFocused ? AppColor.buttonPrimaryColor : Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
        ],
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: _isFocused
                ? [
                    BoxShadow(
                      color: AppColor.buttonPrimaryColor.withOpacity(0.25),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ]
                : [],
          ),
          child: TextFormField(
            focusNode: _focusNode,
            controller: widget.controller,
            obscureText: widget.obscureText,
            keyboardType: widget.keyboardType,
            style: GoogleFonts.inter(color: Colors.white, fontSize: 15),
            validator: widget.validator,
            decoration: AppTheme.getInputDecoration(
              hintText: widget.hintText,
              prefixIcon: widget.prefixIcon,
              suffixIcon: widget.suffixIcon,
              errorStyle: GoogleFonts.inter(color: AppColor.errorColor, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SpotFinderButton — gradient + shimmer + press scale
// ─────────────────────────────────────────────────────────────────────────────
class SpotFinderButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Widget? child;
  final LinearGradient? gradient;

  const SpotFinderButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.child,
    this.gradient,
  }) : super(key: key);

  @override
  State<SpotFinderButton> createState() => _SpotFinderButtonState();
}

class _SpotFinderButtonState extends State<SpotFinderButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = widget.gradient ?? AppColor.primaryGradient;

    return GestureDetector(
      onTapDown: (_) => _pressController.forward(),
      onTapUp: (_) {
        _pressController.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _pressController.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        ),
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColor.buttonPrimaryColor.withOpacity(0.35),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: widget.child ??
                Text(
                  widget.text,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    letterSpacing: 0.3,
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  GoogleSignInButton — glassmorphism design
// ─────────────────────────────────────────────────────────────────────────────
class GoogleSignInButton extends StatefulWidget {
  final VoidCallback onPressed;
  const GoogleSignInButton({Key? key, required this.onPressed}) : super(key: key);

  @override
  State<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends State<GoogleSignInButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onPressed,
      onTapDown: (_) => setState(() => _isHovered = true),
      onTapUp: (_) => setState(() => _isHovered = false),
      onTapCancel: () => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 54,
        decoration: BoxDecoration(
          color: _isHovered
              ? AppColor.surfaceColor2
              : AppColor.surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _isHovered
                ? AppColor.glassBorder
                : AppColor.whiteBorder,
            width: 1.5,
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: AppColor.buttonPrimaryColor.withOpacity(0.1),
                    blurRadius: 12,
                  )
                ]
              : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Google "G" icon drawn with text
                Container(
                  width: 24,
                  height: 24,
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
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Continuer avec Google',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  CustomTextButton
// ─────────────────────────────────────────────────────────────────────────────
class CustomTextButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double fontSize;
  final Color color;

  const CustomTextButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.fontSize = 13,
    this.color = AppColor.buttonPrimaryColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Text(
        text,
        style: GoogleFonts.poppins(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  OnboardingPillButton
// ─────────────────────────────────────────────────────────────────────────────
class OnboardingPillButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final Size? fixedSize;
  final EdgeInsets? padding;

  const OnboardingPillButton({
    Key? key,
    required this.text,
    required this.onPressed,
    required this.backgroundColor,
    this.fixedSize,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: fixedSize?.width ?? 90,
        height: fixedSize?.height ?? 42,
        decoration: BoxDecoration(
          gradient: backgroundColor == AppColor.buttonPrimaryColor
              ? AppColor.primaryGradient
              : LinearGradient(
                  colors: [backgroundColor, backgroundColor],
                ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: backgroundColor.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
