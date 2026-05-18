import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_application_1/core/constants/app_color.dart';
import 'package:flutter_application_1/view/widgets/common_widgets.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late AnimationController _blobController;

  final List<Map<String, dynamic>> _onboardingData = [
    {
      'image': 'assets/images/onboarding_1.png',
      'title': 'Bienvenue sur\nSpotFinder',
      'description': 'Trouvez le meilleur\nespace d\'étude près de vous',
      'highlight': 'SpotFinder',
      'emoji': '🎯',
      'gradient': [AppColor.buttonPrimaryColor, AppColor.buttonSecondaryColor],
    },
    {
      'image': 'assets/images/onboarding_2.png',
      'title': 'Découvrez &\nRéservez',
      'description': 'Trouvez et réservez facilement\nun endroit calme pour travailler',
      'highlight': 'réservez',
      'emoji': '📍',
      'gradient': [AppColor.buttonSecondaryColor, AppColor.accentFuchsia],
    },
    {
      'image': 'assets/images/onboarding_3.png',
      'title': 'Connectez-vous &\nCollaborez',
      'description': 'Rejoignez une communauté\nd\'étudiants et professionnels',
      'highlight': 'communauté',
      'emoji': '🤝',
      'gradient': [AppColor.accentFuchsia, AppColor.accentTeal],
    },
  ];

  void _onSkip() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const LoginScreen(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _onNext() {
    if (_currentPage < _onboardingData.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _onSkip();
    }
  }

  @override
  void initState() {
    super.initState();
    _blobController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _blobController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentData = _onboardingData[_currentPage];
    final gradColors = currentData['gradient'] as List<Color>;

    return Scaffold(
      body: Stack(
        children: [
          // ── Background ─────────────────────────────────────────────
          Container(
            decoration: const BoxDecoration(gradient: AppColor.bgGradient),
          ),

          // ── Animated blobs ─────────────────────────────────────────
          AnimatedBuilder(
            animation: _blobController,
            builder: (_, __) {
              final t = _blobController.value;
              return Stack(
                children: [
                  Positioned(
                    top: -100 + 60 * t,
                    right: -80 + 40 * t,
                    child: _buildBlob(250, gradColors[0], 0.18),
                  ),
                  Positioned(
                    bottom: -60 + 40 * t,
                    left: -100 + 50 * t,
                    child: _buildBlob(200, gradColors[1], 0.14),
                  ),
                  Positioned(
                    top: 200 + 30 * t,
                    left: -50 - 20 * t,
                    child: _buildBlob(130, gradColors.last, 0.10),
                  ),
                ],
              );
            },
          ),

          // ── Content ────────────────────────────────────────────────
          Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemCount: _onboardingData.length,
                  itemBuilder: (context, index) => _OnboardingPage(
                    data: _onboardingData[index],
                    isActive: index == _currentPage,
                  ),
                ),
              ),

              // ── Bottom navigation ──────────────────────────────────
              Padding(
                padding: EdgeInsets.only(
                  left: 24,
                  right: 24,
                  bottom: MediaQuery.of(context).padding.bottom + 24,
                  top: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Skip button
                    if (_currentPage != _onboardingData.length - 1)
                      GestureDetector(
                        onTap: _onSkip,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.surfaceColor2,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: AppColor.whiteBorder),
                          ),
                          child: Text(
                            'Passer',
                            style: GoogleFonts.poppins(
                              color: AppColor.textSecondaryColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 90),

                    // Dots indicator
                    Row(
                      children: List.generate(
                        _onboardingData.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            gradient: _currentPage == index
                                ? AppColor.primaryGradient
                                : null,
                            color: _currentPage == index
                                ? null
                                : Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: _currentPage == index
                                ? [
                                    BoxShadow(
                                      color: AppColor.buttonPrimaryColor
                                          .withOpacity(0.5),
                                      blurRadius: 8,
                                    )
                                  ]
                                : [],
                          ),
                        ),
                      ),
                    ),

                    // Next/Done button
                    GestureDetector(
                      onTap: _onNext,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppColor.primaryGradient,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: AppColor.buttonPrimaryColor.withOpacity(0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          _currentPage == _onboardingData.length - 1
                              ? 'Commencer'
                              : 'Suivant →',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBlob(double size, Color color, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withOpacity(opacity), color.withOpacity(0)],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isActive;

  const _OnboardingPage({required this.data, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final gradColors = data['gradient'] as List<Color>;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 60),

          // Emoji badge
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  gradColors[0].withOpacity(0.2),
                  gradColors[1].withOpacity(0.2),
                ],
              ),
              border: Border.all(
                color: gradColors[0].withOpacity(0.4),
                width: 1.5,
              ),
            ),
            child: Center(
              child: Text(data['emoji'], style: const TextStyle(fontSize: 28)),
            ),
          )
              .animate()
              .scale(
                begin: const Offset(0.5, 0.5),
                duration: 600.ms,
                curve: Curves.elasticOut,
              )
              .fadeIn(duration: 400.ms),

          const SizedBox(height: 30),

          // Image
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Image.asset(
                data['image'],
                fit: BoxFit.contain,
              ),
            ),
          )
              .animate()
              .fadeIn(duration: 500.ms)
              .slideY(begin: 0.1, end: 0, duration: 500.ms),

          const SizedBox(height: 32),

          // Title
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: gradColors,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ).createShader(bounds),
            child: Text(
              data['title'],
              style: GoogleFonts.poppins(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.2,
                letterSpacing: -0.5,
              ),
              textAlign: TextAlign.center,
            ),
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 500.ms)
              .slideY(begin: 0.3, end: 0),

          const SizedBox(height: 16),

          // Description
          Text(
            data['description'],
            style: GoogleFonts.inter(
              fontSize: 16,
              color: AppColor.textSecondaryColor,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          )
              .animate()
              .fadeIn(delay: 350.ms, duration: 500.ms),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
