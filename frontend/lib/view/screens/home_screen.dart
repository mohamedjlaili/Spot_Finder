import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_application_1/core/constants/app_color.dart';
import 'package:flutter_application_1/utils/form_styles.dart';
import 'package:flutter_application_1/services/home_service.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_application_1/view/screens/details.dart';
import 'package:flutter_application_1/services/booking_service.dart';
import 'package:flutter_application_1/view/screens/search.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _selectedCategory = 0;
  final List<String> _categories = ['Tous', 'Étude calme', 'Coworking', 'Salles de réunion'];

  List<HomeSpace> _spaces = [];
  bool _isLoading = true;
  String? _error;
  String _userName = 'User';
  Uint8List? _profileBytes;

  late AnimationController _headerController;

  List<ReservationModel> _myReservations = [];
  bool _isLoadingReservations = true;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bonjour';
    if (hour < 18) return 'Bon après-midi';
    return 'Bonsoir';
  }

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _loadSpaces();
    _loadUserName();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    setState(() {
      _isLoadingReservations = true;
    });
    final result = await BookingService.fetchMyReservations();
    if (mounted) {
      setState(() {
        if (result.success) {
          _myReservations = result.reservations ?? [];
        }
        _isLoadingReservations = false;
      });
    }
  }

  @override
  void dispose() {
    _headerController.dispose();
    super.dispose();
  }

  Future<void> _loadUserName() async {
    final name = await AuthService.getUsername();
    final photoBase64 = await AuthService.getPhoto();
    if (mounted) {
      setState(() {
        if (name != null && name.isNotEmpty) _userName = name;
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

  Future<void> _loadSpaces() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final result = await HomeService.fetchSpaces();
    if (!mounted) return;
    if (result.success) {
      setState(() {
        _spaces = result.data!;
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = result.errorMessage;
        _isLoading = false;
      });
    }
  }

  Map<String, dynamic> _toCardData(HomeSpace s) => {
        'name': s.name,
        'location': s.location.isNotEmpty ? s.location : s.batimentName,
        'rating': 4.5,
        'price': s.priceLabel,
        'distance': '—',
        'seats': s.seatsLabel,
        'occupancy': s.isAvailable ? 'Disponible' : 'Occupé',
        'tags': s.tags.isEmpty ? <String>['WiFi'] : s.tags,
        'topRated': false,
        'aiRecommended': false,
        'quietZone': s.type.toLowerCase().contains('quiet') ||
            s.type.toLowerCase().contains('bibliothèque') ||
            s.type.toLowerCase().contains('etude'),
        'favorite': false,
        'imageUrl': s.images.isNotEmpty ? s.images.first : null,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.primaryColor,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColor.bgGradient),
        child: SafeArea(
          child: RefreshIndicator(
            color: AppColor.buttonPrimaryColor,
            backgroundColor: AppColor.surfaceColor,
            onRefresh: _loadSpaces,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                const SizedBox(height: 16),
                _buildHeader()
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .slideY(begin: -0.3, end: 0),
                const SizedBox(height: 24),
                _buildSearchBar()
                    .animate()
                    .fadeIn(delay: 150.ms, duration: 500.ms)
                    .slideY(begin: 0.2, end: 0),
                const SizedBox(height: 28),
                _buildQuickActions()
                    .animate()
                    .fadeIn(delay: 250.ms, duration: 500.ms),
                const SizedBox(height: 28),
                _buildNearbySpaces()
                    .animate()
                    .fadeIn(delay: 350.ms, duration: 500.ms),
                const SizedBox(height: 28),
                SectionHeader(title: 'Vos Réservations')
                    .animate()
                    .fadeIn(delay: 450.ms, duration: 500.ms),
                const SizedBox(height: 14),
                if (_isLoadingReservations)
                  const Center(child: CircularProgressIndicator(color: AppColor.buttonPrimaryColor))
                else if (_myReservations.isEmpty)
                  Text('Aucune réservation.', style: GoogleFonts.inter(color: Colors.white70))
                else
                  ..._myReservations.asMap().entries.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ReservationCard(data: {
                            'name': entry.value.spaceName,
                            'date': entry.value.date,
                            'time': entry.value.time,
                            'status': entry.value.status,
                            'countdown': null,
                          }),
                        )
                            .animate()
                            .fadeIn(
                              delay: Duration(milliseconds: 500 + entry.key * 100),
                              duration: 400.ms,
                            )
                            .slideX(begin: 0.2, end: 0),
                      ),
                const SizedBox(height: 100), // Bottom nav padding
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Row(
      children: [
        // Avatar with glow
        GestureDetector(
          onTap: () {},
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColor.buttonPrimaryColor, AppColor.buttonSecondaryColor],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColor.buttonPrimaryColor.withOpacity(0.4),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: ClipOval(
              child: _profileBytes != null
                  ? Image.memory(_profileBytes!, fit: BoxFit.cover)
                  : Image.asset('assets/images/logo.png', fit: BoxFit.cover),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_greeting 👋',
                style: GoogleFonts.inter(
                  color: AppColor.textSecondaryColor,
                  fontSize: 12,
                ),
              ),
              Text(
                _userName,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
        // Notification bell
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppColor.surfaceColor2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColor.whiteBorder),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.notifications_outlined,
                color: Colors.white,
                size: 22,
              ),
              Positioned(
                top: 9,
                right: 9,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppColor.accentFuchsia, AppColor.buttonSecondaryColor],
                    ),
                    border: Border.all(color: AppColor.primaryColor, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.accentFuchsia.withOpacity(0.6),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Search Bar ────────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColor.surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColor.whiteBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.search_rounded, color: AppColor.iconColor, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Rechercher un espace…',
                      hintStyle: GoogleFonts.inter(
                        color: AppColor.iconColor,
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            gradient: AppColor.primaryGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColor.buttonPrimaryColor.withOpacity(0.4),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {},
            child: const Icon(Icons.tune_rounded, color: Colors.white, size: 22),
          ),
        ),
      ],
    );
  }

  // ── Quick Actions ─────────────────────────────────────────────────
  Widget _buildQuickActions() {
    final actions = [
      {
        'icon': Icons.psychology_rounded,
        'label': 'AI\nAssistant',
        'gradient': const LinearGradient(
          colors: [AppColor.buttonPrimaryColor, AppColor.buttonSecondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      },
      {
        'icon': Icons.location_on_rounded,
        'label': 'Espaces\nProches',
        'gradient': const LinearGradient(
          colors: [AppColor.accentTeal, AppColor.buttonPrimaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        'onTap': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
      },
      {
        'icon': Icons.auto_awesome_rounded,
        'label': 'Sélection\nSmart',
        'gradient': const LinearGradient(
          colors: [AppColor.accentFuchsia, AppColor.buttonSecondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        'onTap': () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('La Sélection Smart arrive bientôt!', style: GoogleFonts.poppins()),
              backgroundColor: AppColor.buttonPrimaryColor,
            ),
          );
        },
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'Actions rapides'),
        const SizedBox(height: 14),
        Row(
          children: actions.asMap().entries.map((entry) {
            final i = entry.key;
            final a = entry.value;
            final gradient = a['gradient'] as LinearGradient;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: i == 0 ? 0 : 6,
                  right: i == actions.length - 1 ? 0 : 6,
                ),
                child: _QuickActionCard(
                  icon: a['icon'] as IconData,
                  label: a['label'] as String,
                  gradient: gradient,
                  onTap: a['onTap'] as VoidCallback?,
                )
                    .animate()
                    .fadeIn(delay: Duration(milliseconds: 100 * i), duration: 400.ms)
                    .slideY(begin: 0.3, end: 0),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── Nearby Spaces ─────────────────────────────────────────────────
  Widget _buildNearbySpaces() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'Espaces Proches'),
        const SizedBox(height: 14),

        // Category chips
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final active = _selectedCategory == i;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: active ? AppColor.primaryGradient : null,
                    color: active ? null : AppColor.surfaceColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: active
                          ? Colors.transparent
                          : AppColor.whiteBorder,
                    ),
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: AppColor.buttonPrimaryColor.withOpacity(0.4),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: Text(
                    _categories[i],
                    style: GoogleFonts.poppins(
                      color: active ? Colors.white : AppColor.iconColor,
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 16),

        // Space list
        if (_isLoading)
          _buildShimmerLoading()
        else if (_error != null)
          _buildErrorState()
        else if (_spaces.isEmpty)
          _buildEmptyState()
        else
          Builder(
            builder: (context) {
              final filtered = _selectedCategory == 0 
                  ? _spaces 
                  : _spaces.where((s) => 
                      s.type.toLowerCase().contains(_categories[_selectedCategory].toLowerCase()) || 
                      s.tags.any((t) => t.toLowerCase().contains(_categories[_selectedCategory].toLowerCase()))
                    ).toList();
              
              if (filtered.isEmpty) return _buildEmptyState();

              return SizedBox(
                height: 310,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SpaceDetailsScreen(space: filtered[i]),
                      ),
                    ),
                    child: SpaceCard(data: _toCardData(filtered[i]))
                        .animate()
                        .fadeIn(
                          delay: Duration(milliseconds: 100 * i),
                          duration: 500.ms,
                        )
                        .slideX(begin: 0.3, end: 0),
                  ),
                ),
              );
            }
          ),
      ],
    );
  }

  // ── Shimmer loading ───────────────────────────────────────────────
  Widget _buildShimmerLoading() {
    return SizedBox(
      height: 310,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) => _ShimmerCard()
            .animate(onPlay: (c) => c.repeat())
            .shimmer(
              duration: 1500.ms,
              color: AppColor.buttonPrimaryColor.withOpacity(0.1),
            ),
      ),
    );
  }

  // ── Error state ───────────────────────────────────────────────────
  Widget _buildErrorState() {
    return Container(
      height: 180,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColor.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColor.errorColor.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColor.errorColor.withOpacity(0.1),
              border: Border.all(color: AppColor.errorColor.withOpacity(0.3)),
            ),
            child: const Icon(Icons.wifi_off_rounded, color: AppColor.errorColor, size: 26),
          ),
          const SizedBox(height: 12),
          Text(
            _error ?? 'Connexion impossible',
            style: GoogleFonts.inter(color: AppColor.textSecondaryColor, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _loadSpaces,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                gradient: AppColor.primaryGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColor.buttonPrimaryColor.withOpacity(0.3),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Text(
                'Réessayer',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColor.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColor.whiteBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [
                  AppColor.buttonPrimaryColor,
                  AppColor.buttonSecondaryColor,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColor.buttonPrimaryColor.withOpacity(0.3),
                  blurRadius: 16,
                ),
              ],
            ),
            child: const Icon(Icons.business_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 14),
          Text(
            'Aucun espace disponible',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Les espaces ajoutés apparaîtront ici',
            style: GoogleFonts.inter(color: AppColor.textSecondaryColor, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final LinearGradient gradient;
  final VoidCallback? onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.gradient,
    this.onTap,
  });

  @override
  _QuickActionCardState createState() => _QuickActionCardState();
}

class _QuickActionCardState extends State<_QuickActionCard> {
  bool _isPressed = false;

  void _handleTapDown(_) => setState(() => _isPressed = true);
  void _handleTapUp(_) {
    setState(() => _isPressed = false);
    if (widget.onTap != null) widget.onTap!();
  }
  void _handleTapCancel() => setState(() => _isPressed = false);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedScale(
        scale: _isPressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
          decoration: BoxDecoration(
            color: AppColor.surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColor.whiteBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: widget.gradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: (widget.gradient.colors.first).withOpacity(0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(widget.icon, color: Colors.white, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                widget.label,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Shimmer Placeholder Card ──────────────────────────────────────────────────
class _ShimmerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: AppColor.surfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColor.whiteBorder),
      ),
    );
  }
}