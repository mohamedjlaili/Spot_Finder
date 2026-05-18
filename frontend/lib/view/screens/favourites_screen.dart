import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_application_1/core/constants/app_color.dart';
import 'package:flutter_application_1/core/theme/app_theme.dart';
import 'package:flutter_application_1/utils/form_styles.dart';
import 'package:flutter_application_1/utils/favourites_service.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.gradientTop,
      body: Container(
        decoration: AppTheme.getBackgroundDecoration(),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColor.inputFillColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('My Favourites', style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                        ListenableBuilder(
                          listenable: FavouritesService.instance,
                          builder: (_, __) {
                            final count = FavouritesService.instance.favourites.length;
                            return Text('$count saved space${count == 1 ? '' : 's'}', style: GoogleFonts.poppins(color: AppColor.iconColor, fontSize: 12));
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Content
              Expanded(
                child: ListenableBuilder(
                  listenable: FavouritesService.instance,
                  builder: (context, _) {
                    final favs = FavouritesService.instance.favourites;
                    if (favs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.favorite_border, color: AppColor.iconColor.withOpacity(0.3), size: 72),
                            const SizedBox(height: 16),
                            Text('No favourites yet', style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 6),
                            Text('Tap ♥ on any space to save it here', style: GoogleFonts.poppins(color: AppColor.iconColor, fontSize: 13)),
                          ],
                        ),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: favs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _FavCard(data: favs[i]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FavCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _FavCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final s = data;
    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColor.buttonPrimaryColor.withOpacity(0.35), AppColor.buttonSecondaryColor.withOpacity(0.45)],
                ),
              ),
              child: Center(child: Icon(Icons.location_city_rounded, color: Colors.white.withOpacity(0.3), size: 34)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s['name'], style: FormStyles.labelStyle(size: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, color: AppColor.iconColor, size: 12),
                    const SizedBox(width: 3),
                    Expanded(child: Text(s['location'], style: FormStyles.bodySmall(color: AppColor.iconColor), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: AppColor.warningColor, size: 14),
                    const SizedBox(width: 3),
                    Text('${s['rating']}', style: FormStyles.bodySmall(color: Colors.white)),
                    const SizedBox(width: 10),
                    Text(s['price'], style: GoogleFonts.poppins(color: AppColor.buttonPrimaryColor, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
          // Remove from favourites
          GestureDetector(
            onTap: () => FavouritesService.instance.toggle(s),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFEC4899).withOpacity(0.15),
                boxShadow: [BoxShadow(color: const Color(0xFFEC4899).withOpacity(0.4), blurRadius: 10)],
              ),
              child: const Icon(Icons.favorite, color: Color(0xFFEC4899), size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
