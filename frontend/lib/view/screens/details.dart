import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_application_1/core/constants/app_color.dart';
import 'package:flutter_application_1/core/theme/app_theme.dart';
import 'package:flutter_application_1/services/home_service.dart';
import 'package:flutter_application_1/services/booking_service.dart';
import 'package:flutter_application_1/utils/form_styles.dart';

class SpaceDetailsScreen extends StatefulWidget {
  final HomeSpace space;

  const SpaceDetailsScreen({Key? key, required this.space}) : super(key: key);

  @override
  State<SpaceDetailsScreen> createState() => _SpaceDetailsScreenState();
}

class _SpaceDetailsScreenState extends State<SpaceDetailsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  bool _isFavourite = false;
  bool _isBooking = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // ── Type label → icon mapping ──────────────────────────────────────
  IconData _typeIcon(String type) {
    final t = type.toLowerCase();
    if (t.contains('quiet') || t.contains('study') || t.contains('etude')) {
      return Icons.menu_book_outlined;
    } else if (t.contains('meeting')) {
      return Icons.meeting_room_outlined;
    }
    return Icons.workspaces_outline;
  }

  String _typeLabel(String type) {
    final t = type.toLowerCase();
    if (t.contains('quiet') || t.contains('study') || t.contains('etude')) {
      return 'Quiet Study';
    } else if (t.contains('meeting')) {
      return 'Meeting Room';
    }
    return 'Coworking';
  }

  Color _typeColor(String type) {
    final t = type.toLowerCase();
    if (t.contains('quiet') || t.contains('study') || t.contains('etude')) {
      return const Color(0xFF06B6D4);
    } else if (t.contains('meeting')) {
      return const Color(0xFF8B5CF6);
    }
    return AppColor.buttonPrimaryColor;
  }

  // ── Info chip row ──────────────────────────────────────────────────
  Widget _infoChip({required IconData icon, required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ── Detail row ─────────────────────────────────────────────────────
  Widget _detailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColor.buttonPrimaryColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColor.buttonPrimaryColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: AppColor.iconColor,
                    fontSize: 11,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.space;
    final typeColor = _typeColor(s.type);
    final hasImage = s.images.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColor.gradientTop,
      body: Container(
        decoration: AppTheme.getBackgroundDecoration(),
        child: Stack(
          children: [
            // ── Scrollable content ────────────────────────────────────
            CustomScrollView(
              slivers: [
                // ── Hero image app bar ──────────────────────────────
                SliverAppBar(
                  expandedHeight: 300,
                  pinned: true,
                  backgroundColor: AppColor.gradientTop,
                  leading: Padding(
                    padding: const EdgeInsets.all(8),
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black38,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.arrow_back_ios_new,
                                color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: GestureDetector(
                        onTap: () => setState(() => _isFavourite = !_isFavourite),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: _isFavourite
                                    ? const Color(0xFFEC4899).withOpacity(0.25)
                                    : Colors.black38,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                _isFavourite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: _isFavourite
                                    ? const Color(0xFFEC4899)
                                    : Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Image
                        hasImage
                            ? Image.network(
                                s.images.first,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _imageFallback(typeColor),
                              )
                            : _imageFallback(typeColor),
                        // Bottom gradient fade
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                AppColor.gradientTop.withOpacity(0.9),
                              ],
                            ),
                          ),
                        ),
                        // Availability pill (bottom left)
                        Positioned(
                          bottom: 16,
                          left: 20,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: s.isAvailable
                                  ? const Color(0xFF22C55E).withOpacity(0.2)
                                  : Colors.orange.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: s.isAvailable
                                    ? const Color(0xFF22C55E).withOpacity(0.5)
                                    : Colors.orange.withOpacity(0.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 7,
                                  color: s.isAvailable
                                      ? const Color(0xFF22C55E)
                                      : Colors.orange,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  s.isAvailable ? 'Available' : 'Occupied',
                                  style: GoogleFonts.poppins(
                                    color: s.isAvailable
                                        ? const Color(0xFF22C55E)
                                        : Colors.orange,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Main body content ───────────────────────────────
                SliverToBoxAdapter(
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── Name + type chip ──────────────────
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    s.name,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      height: 1.25,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                _infoChip(
                                  icon: _typeIcon(s.type),
                                  label: _typeLabel(s.type),
                                  color: typeColor,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // ── Location ──────────────────────────
                            Row(
                              children: [
                                const Icon(Icons.location_on_outlined,
                                    color: AppColor.iconColor, size: 15),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    s.location.isNotEmpty
                                        ? s.location
                                        : s.batimentName,
                                    style: GoogleFonts.poppins(
                                      color: AppColor.iconColor,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // ── Quick info chips ──────────────────
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _infoChip(
                                  icon: Icons.people_outline,
                                  label: '${s.capacity} seats',
                                  color: AppColor.buttonPrimaryColor,
                                ),
                                _infoChip(
                                  icon: Icons.event_seat_outlined,
                                  label: s.seatsLabel,
                                  color: s.seatsLeft > 0
                                      ? const Color(0xFF22C55E)
                                      : Colors.orange,
                                ),
                                if (s.tags.isNotEmpty)
                                  ...s.tags.map((t) => _infoChip(
                                        icon: Icons.wifi_outlined,
                                        label: t,
                                        color: AppColor.iconColor,
                                      )),
                              ],
                            ),
                            const SizedBox(height: 28),

                            // ── Pricing card ──────────────────────
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 16),
                                  decoration: BoxDecoration(
                                    color: AppColor.inputFillColor,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.white10),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              AppColor.buttonPrimaryColor,
                                              AppColor.buttonSecondaryColor,
                                            ],
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: const Icon(
                                          Icons.attach_money_rounded,
                                          color: Colors.white,
                                          size: 26,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Pricing',
                                            style: GoogleFonts.poppins(
                                              color: AppColor.iconColor,
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            s.priceLabel,
                                            style: GoogleFonts.poppins(
                                              color: Colors.white,
                                              fontSize: 22,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      if (s.prix == 0)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF22C55E)
                                                .withOpacity(0.15),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                                color: const Color(0xFF22C55E)
                                                    .withOpacity(0.4)),
                                          ),
                                          child: Text(
                                            'FREE',
                                            style: GoogleFonts.poppins(
                                              color: const Color(0xFF22C55E),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            // ── Details section ───────────────────
                            Text(
                              'Space Details',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColor.inputFillColor,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.white10),
                                  ),
                                  child: Column(
                                    children: [
                                      _detailRow(
                                        _typeIcon(s.type),
                                        'Space Type',
                                        _typeLabel(s.type),
                                      ),
                                      Divider(
                                          color: Colors.white.withOpacity(0.06),
                                          height: 1),
                                      _detailRow(
                                        Icons.business_outlined,
                                        'Building',
                                        s.batimentName.isNotEmpty
                                            ? s.batimentName
                                            : 'Not specified',
                                      ),
                                      Divider(
                                          color: Colors.white.withOpacity(0.06),
                                          height: 1),
                                      _detailRow(
                                        Icons.location_on_outlined,
                                        'Address',
                                        s.location.isNotEmpty
                                            ? s.location
                                            : 'Not specified',
                                      ),
                                      Divider(
                                          color: Colors.white.withOpacity(0.06),
                                          height: 1),
                                      _detailRow(
                                        Icons.people_outline,
                                        'Total Capacity',
                                        '${s.capacity} people',
                                      ),
                                      if (s.managerName.isNotEmpty) ...[
                                        Divider(
                                            color:
                                                Colors.white.withOpacity(0.06),
                                            height: 1),
                                        _detailRow(
                                          Icons.manage_accounts_outlined,
                                          'Managed by',
                                          s.managerName,
                                        ),
                                      ],
                                      if (s.managerPhone.isNotEmpty) ...[
                                        Divider(
                                            color:
                                                Colors.white.withOpacity(0.06),
                                            height: 1),
                                        _detailRow(
                                          Icons.phone_outlined,
                                          'Manager Contact',
                                          s.managerPhone,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            // ── Photo gallery strip (if multiple images) ──
                            if (s.images.length > 1) ...[
                              Text(
                                'Photos',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 90,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: s.images.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 10),
                                  itemBuilder: (_, i) => ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.network(
                                      s.images[i],
                                      width: 110,
                                      height: 90,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 110,
                                        decoration: BoxDecoration(
                                          color: AppColor.inputFillColor,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                          color: Colors.white24,
                                          size: 30,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // ── Sticky Book Now button ────────────────────────────────
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                    decoration: BoxDecoration(
                      color: AppColor.gradientTop.withOpacity(0.85),
                      border: Border(
                          top: BorderSide(color: Colors.white.withOpacity(0.07))),
                    ),
                    child: Row(
                      children: [
                        // Price summary
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Total',
                              style: GoogleFonts.poppins(
                                color: AppColor.iconColor,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              s.priceLabel,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
                        // Book Now button
                        Expanded(
                          child: GestureDetector(
                            onTap: (s.isAvailable && !_isBooking)
                                ? () => _showBookingSheet(context, s)
                                : null,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 54,
                              decoration: BoxDecoration(
                                gradient: s.isAvailable
                                    ? const LinearGradient(
                                        colors: [
                                          AppColor.buttonPrimaryColor,
                                          AppColor.buttonSecondaryColor,
                                        ],
                                      )
                                    : null,
                                color: s.isAvailable
                                    ? null
                                    : AppColor.inputFillColor,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: s.isAvailable
                                    ? [
                                        BoxShadow(
                                          color: AppColor.buttonPrimaryColor
                                              .withOpacity(0.45),
                                          blurRadius: 18,
                                          offset: const Offset(0, 6),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Center(
                                child: _isBooking
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white),
                                      )
                                    : Text(
                                        s.isAvailable ? 'Book Now' : 'Unavailable',
                                        style: GoogleFonts.poppins(
                                          color: s.isAvailable
                                              ? Colors.white
                                              : AppColor.iconColor,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageFallback(Color typeColor) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            typeColor.withOpacity(0.35),
            AppColor.buttonSecondaryColor.withOpacity(0.45),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          _typeIcon(widget.space.type),
          color: Colors.white.withOpacity(0.25),
          size: 80,
        ),
      ),
    );
  }
}

extension on _SpaceDetailsScreenState {
  void _showBookingSheet(BuildContext context, HomeSpace s) {
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay startTime = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 11, minute: 0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            top: 24, left: 24, right: 24,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Book a Slot',
                  style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700)),
              Text(s.name,
                  style: GoogleFonts.poppins(
                      color: AppColor.iconColor, fontSize: 13)),
              const SizedBox(height: 24),
              _sheetLabel('Date'),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 90)),
                    builder: (_, child) => Theme(
                      data: ThemeData.dark().copyWith(
                        colorScheme: const ColorScheme.dark(
                          primary: AppColor.buttonPrimaryColor,
                          surface: Color(0xFF1A1A2E),
                        ),
                      ),
                      child: child!,
                    ),
                  );
                  if (picked != null) setSheet(() => selectedDate = picked);
                },
                child: _sheetField(
                  Icons.calendar_today_outlined,
                  '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sheetLabel('Start time'),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () async {
                            final p = await showTimePicker(
                              context: ctx, initialTime: startTime,
                              builder: (_, child) => Theme(
                                data: ThemeData.dark().copyWith(
                                  colorScheme: const ColorScheme.dark(
                                    primary: AppColor.buttonPrimaryColor,
                                    surface: Color(0xFF1A1A2E),
                                  ),
                                ),
                                child: child!,
                              ),
                            );
                            if (p != null) setSheet(() => startTime = p);
                          },
                          child: _sheetField(Icons.access_time, startTime.format(ctx)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sheetLabel('End time'),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () async {
                            final p = await showTimePicker(
                              context: ctx, initialTime: endTime,
                              builder: (_, child) => Theme(
                                data: ThemeData.dark().copyWith(
                                  colorScheme: const ColorScheme.dark(
                                    primary: AppColor.buttonPrimaryColor,
                                    surface: Color(0xFF1A1A2E),
                                  ),
                                ),
                                child: child!,
                              ),
                            );
                            if (p != null) setSheet(() => endTime = p);
                          },
                          child: _sheetField(Icons.access_time_filled, endTime.format(ctx)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    setState(() => _isBooking = true);

                    String pad(int n) => n.toString().padLeft(2, '0');
                    final dateStr =
                        '${selectedDate.year}-${pad(selectedDate.month)}-${pad(selectedDate.day)}';
                    final startStr = '${pad(startTime.hour)}:${pad(startTime.minute)}:00';
                    final endStr = '${pad(endTime.hour)}:${pad(endTime.minute)}:00';

                    final result = await BookingService.book(
                      salleId: s.id,
                      date: dateStr,
                      startTime: startStr,
                      endTime: endStr,
                    );

                    setState(() => _isBooking = false);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(
                        result.success
                            ? '✅ Booking confirmed for $dateStr!'
                            : '❌ ${result.errorMessage}',
                        style: GoogleFonts.poppins(color: Colors.white),
                      ),
                      backgroundColor: result.success
                          ? const Color(0xFF22C55E)
                          : Colors.redAccent,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      margin: const EdgeInsets.all(16),
                      duration: const Duration(seconds: 4),
                    ));
                  },
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [
                        AppColor.buttonPrimaryColor,
                        AppColor.buttonSecondaryColor,
                      ]),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text('Confirm Booking',
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetLabel(String text) => Text(
        text,
        style: GoogleFonts.poppins(
            color: AppColor.iconColor,
            fontSize: 12,
            fontWeight: FontWeight.w500),
      );

  Widget _sheetField(IconData icon, String value) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColor.inputFillColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColor.buttonPrimaryColor, size: 18),
            const SizedBox(width: 10),
            Text(value,
                style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      );
}
