import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/constants/app_color.dart';
import '../utils/favourites_service.dart';
export 'buttons.dart';

// ─────────────── FormStyles (Text Styles) ───────────────

class FormStyles {
  static TextStyle get errorTextStyle =>
      GoogleFonts.inter(color: AppColor.errorColor, fontSize: 12);

  static TextStyle sectionTitle() => GoogleFonts.poppins(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      );

  static TextStyle seeAllStyle() => GoogleFonts.inter(
        color: AppColor.buttonPrimaryColor,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      );

  static TextStyle bodySmall({Color color = const Color(0xFF9CA3AF)}) =>
      GoogleFonts.inter(color: color, fontSize: 12);

  static TextStyle labelStyle({double size = 14}) =>
      GoogleFonts.poppins(
        color: Colors.white,
        fontSize: size,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      );
}

// ─────────────── Section Header ───────────────

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  const SectionHeader({Key? key, required this.title, this.onSeeAll}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: FormStyles.sectionTitle()),
        GestureDetector(
          onTap: onSeeAll,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColor.buttonPrimaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColor.glassBorder),
            ),
            child: Text('Voir tout', style: FormStyles.seeAllStyle()),
          ),
        ),
      ],
    );
  }
}

// ─────────────── Glass Card ───────────────

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final Color? glowColor;

  const GlassCard({
    Key? key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.glowColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: AppColor.inputFillColor,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: AppColor.whiteBorder),
            boxShadow: glowColor != null
                ? [BoxShadow(color: glowColor!, blurRadius: 20, spreadRadius: 1)]
                : [],
          ),
          child: child,
        ),
      ),
    );
  }
}

// ─────────────── Spot Badge ───────────────

class SpotBadge extends StatelessWidget {
  final String label;
  final LinearGradient gradient;
  final Color? glowColor;

  const SpotBadge({Key? key, required this.label, required this.gradient, this.glowColor})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(10),
        boxShadow: glowColor != null
            ? [BoxShadow(color: glowColor!.withOpacity(0.5), blurRadius: 8)]
            : [],
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─────────────── Status Pill ───────────────

class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  const StatusPill({Key? key, required this.label, required this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.35)),
        boxShadow: [BoxShadow(color: color.withOpacity(0.2), blurRadius: 6)],
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─────────────── Favorite Button ───────────────

class FavoriteButton extends StatelessWidget {
  final Map<String, dynamic> data;
  const FavoriteButton({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FavouritesService.instance,
      builder: (_, __) {
        final isFav = FavouritesService.instance.isFavourite(data['name'] as String);
        return GestureDetector(
          onTap: () => FavouritesService.instance.toggle(data),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isFav
                  ? AppColor.accentFuchsia.withOpacity(0.2)
                  : Colors.black.withOpacity(0.35),
              border: Border.all(
                color: isFav
                    ? AppColor.accentFuchsia.withOpacity(0.4)
                    : Colors.white.withOpacity(0.15),
              ),
              boxShadow: isFav
                  ? [
                      BoxShadow(
                        color: AppColor.accentFuchsia.withOpacity(0.4),
                        blurRadius: 10,
                      )
                    ]
                  : [],
            ),
            child: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? AppColor.accentFuchsia : Colors.white54,
              size: 17,
            ),
          ),
        )
            .animate(target: isFav ? 1 : 0)
            .scale(begin: const Offset(1, 1), end: const Offset(1.15, 1.15), duration: 150.ms)
            .then()
            .scale(begin: const Offset(1.15, 1.15), end: const Offset(1, 1), duration: 100.ms);
      },
    );
  }
}

// ─────────────── Space Card ───────────────

class SpaceCard extends StatefulWidget {
  final Map<String, dynamic> data;
  const SpaceCard({Key? key, required this.data}) : super(key: key);

  @override
  State<SpaceCard> createState() => _SpaceCardState();
}

class _SpaceCardState extends State<SpaceCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.data;
    final isAvailable = (s['occupancy'] as String).toLowerCase().contains('disponible');

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: 220,
          decoration: BoxDecoration(
            color: AppColor.surfaceColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColor.whiteBorder),
            boxShadow: [
              BoxShadow(
                color: AppColor.buttonPrimaryColor.withOpacity(0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Image Area ──────────────────────────────────────
                Stack(
                  children: [
                    Container(
                      height: 130,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColor.buttonPrimaryColor.withOpacity(0.35),
                            AppColor.accentFuchsia.withOpacity(0.3),
                          ],
                        ),
                      ),
                      child: s['imageUrl'] != null
                          ? Image.network(
                              s['imageUrl'],
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, stack) => Center(
                                child: Icon(
                                  Icons.business_rounded,
                                  color: Colors.white.withOpacity(0.25),
                                  size: 50,
                                ),
                              ),
                            )
                          : Center(
                              child: Icon(
                                Icons.business_rounded,
                                color: Colors.white.withOpacity(0.25),
                                size: 50,
                              ),
                            ),
                    ),
                    // Overlay gradient
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.5),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Badges
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Wrap(
                        spacing: 5,
                        children: [
                          if (s['topRated'] == true)
                            SpotBadge(
                              label: '⭐ Top',
                              gradient: const LinearGradient(
                                colors: [AppColor.accentAmber, Color(0xFFF97316)],
                              ),
                            ),
                          if (s['aiRecommended'] == true)
                            SpotBadge(
                              label: '✨ AI Pick',
                              gradient: AppColor.vibrantGradient,
                              glowColor: AppColor.buttonSecondaryColor,
                            ),
                          if (s['quietZone'] == true)
                            SpotBadge(
                              label: '🔇 Quiet',
                              gradient: AppColor.tealGradient,
                            ),
                        ],
                      ),
                    ),
                    // Favorite
                    Positioned(
                      top: 8,
                      right: 8,
                      child: FavoriteButton(data: s),
                    ),
                  ],
                ),

                // ── Content ─────────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s['name'],
                          style: FormStyles.labelStyle(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              color: AppColor.iconColor,
                              size: 12,
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                s['location'],
                                style: FormStyles.bodySmall(color: AppColor.iconColor),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Tags
                        Wrap(
                          spacing: 5,
                          runSpacing: 4,
                          children: (s['tags'] as List<String>)
                              .take(3)
                              .map((t) => Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColor.buttonPrimaryColor.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppColor.glassBorder),
                                    ),
                                    child: Text(
                                      t,
                                      style: GoogleFonts.inter(
                                        color: AppColor.buttonPrimaryColor,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 10),
                        // Availability
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isAvailable
                                    ? AppColor.accentEmerald
                                    : AppColor.accentAmber,
                                boxShadow: [
                                  BoxShadow(
                                    color: (isAvailable
                                            ? AppColor.accentEmerald
                                            : AppColor.accentAmber)
                                        .withOpacity(0.6),
                                    blurRadius: 4,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              s['occupancy'],
                              style: GoogleFonts.inter(
                                color: isAvailable ? AppColor.accentEmerald : AppColor.accentAmber,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        // Footer
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(s['price'], style: FormStyles.labelStyle(size: 15)),
                            Row(
                              children: [
                                const Icon(Icons.star_rounded,
                                    color: AppColor.accentAmber, size: 14),
                                const SizedBox(width: 2),
                                Text(
                                  '${s['rating']}',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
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

// ─────────────── Reservation Card ───────────────

class ReservationCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const ReservationCard({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final r = data;
    final isConfirmed = r['status'] == 'Confirmed';
    final statusColor = isConfirmed ? AppColor.accentEmerald : AppColor.accentAmber;

    return GlassCard(
      glowColor: statusColor.withOpacity(0.08),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Icon
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                colors: [AppColor.buttonPrimaryColor, AppColor.buttonSecondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColor.buttonPrimaryColor.withOpacity(0.3),
                  blurRadius: 10,
                ),
              ],
            ),
            child: const Icon(Icons.business_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r['name'], style: FormStyles.labelStyle(size: 13)),
                const SizedBox(height: 3),
                Text(
                  '${r['date']}  •  ${r['time']}',
                  style: FormStyles.bodySmall(color: AppColor.iconColor),
                ),
                if (r['countdown'] != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColor.accentEmerald,
                          boxShadow: [
                            BoxShadow(
                              color: AppColor.accentEmerald.withOpacity(0.6),
                              blurRadius: 4,
                            )
                          ],
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        r['countdown'],
                        style: GoogleFonts.inter(
                          color: AppColor.accentEmerald,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: statusColor.withOpacity(0.35)),
              boxShadow: [
                BoxShadow(color: statusColor.withOpacity(0.2), blurRadius: 8),
              ],
            ),
            child: Text(
              r['status'],
              style: GoogleFonts.inter(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
