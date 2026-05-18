import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_application_1/core/constants/app_color.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_application_1/view/screens/details.dart';
import 'package:flutter_application_1/services/home_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // ── Map ─────────────────────────────────────────────────────────
  final MapController _mapController = MapController();
  LatLng? _currentLocation;
  bool _isLoadingLocation = true;

  // ── Data ─────────────────────────────────────────────────────────
  /// All spaces fetched from the API (only those with coordinates)
  List<_MapSpace> _allSpaces = [];
  bool _isLoadingSpaces = true;
  String? _loadError;

  // ── UI state ─────────────────────────────────────────────────────
  int _selectedIndex = 0;
  final PageController _pageController = PageController(viewportFraction: 0.85);
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _initLocation();
    _fetchSpaces();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Location ────────────────────────────────────────────────────
  Future<void> _initLocation() async {
    try {
      bool enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) { _fallbackToTunis(); return; }

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        _fallbackToTunis(); return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5),
      );
      _setLocation(LatLng(pos.latitude, pos.longitude));
    } catch (_) {
      _fallbackToTunis();
    }
  }

  void _fallbackToTunis() => _setLocation(const LatLng(36.8065, 10.1815));

  void _setLocation(LatLng loc) {
    if (!mounted) return;
    setState(() {
      _currentLocation = loc;
      _isLoadingLocation = false;
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _recenterMap();
    });
  }

  // ── Fetch spaces from API ────────────────────────────────────────
  Future<void> _fetchSpaces() async {
    setState(() { _isLoadingSpaces = true; _loadError = null; });
    final result = await HomeService.fetchSpaces();
    if (!mounted) return;

    if (result.success) {
      // Keep only spaces whose building has GPS coordinates
      final withCoords = (result.data ?? [])
          .where((s) => s.latitude != null && s.longitude != null)
          .map((s) => _MapSpace(
                space: s,
                coordinates: LatLng(s.latitude!, s.longitude!),
              ))
          .toList();
      setState(() {
        _allSpaces = withCoords;
        _isLoadingSpaces = false;
        _selectedIndex = 0;
      });
    } else {
      setState(() {
        _loadError = result.errorMessage ?? 'Failed to load spaces.';
        _isLoadingSpaces = false;
      });
    }
  }

  // ── Filtered list (search) ────────────────────────────────────────
  List<_MapSpace> get _visibleSpaces {
    if (_searchQuery.isEmpty) return _allSpaces;
    final q = _searchQuery.toLowerCase();
    return _allSpaces
        .where((s) =>
            s.space.name.toLowerCase().contains(q) ||
            s.space.batimentName.toLowerCase().contains(q) ||
            s.space.location.toLowerCase().contains(q))
        .toList();
  }

  // ── Map helpers ───────────────────────────────────────────────────
  void _onMarkerTapped(int index) {
    final spaces = _visibleSpaces;
    if (index < 0 || index >= spaces.length) return;
    setState(() => _selectedIndex = index);
    _mapController.move(spaces[index].coordinates, 15.0);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _recenterMap() {
    if (_currentLocation == null) return;
    final spaces = _visibleSpaces;
    if (spaces.length == 1) {
      _mapController.move(spaces.first.coordinates, 15.0);
    } else {
      _mapController.move(_currentLocation!, 13.0);
    }
  }

  // ── Build ─────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final visible = _visibleSpaces;
    if (_selectedIndex >= visible.length) {
      _selectedIndex = visible.isEmpty ? 0 : visible.length - 1;
    }

    return Scaffold(
      backgroundColor: AppColor.primaryColor,
      body: Stack(
        children: [
          // ── Map ──────────────────────────────────────────────────
          _buildMap(visible),

          // ── Top bar ──────────────────────────────────────────────
          Positioned(
            top: 0, left: 0, right: 0,
            child: _buildTopPanel(visible.length),
          ),

          // ── Recenter FAB ─────────────────────────────────────────
          if (!_isLoadingLocation)
            Positioned(
              right: 20,
              bottom: visible.isNotEmpty ? 220 : 40,
              child: FloatingActionButton(
                heroTag: 'recenter_btn',
                backgroundColor: AppColor.buttonPrimaryColor,
                onPressed: _recenterMap,
                child: const Icon(Icons.my_location, color: Colors.white),
              ),
            ),

          // ── Refresh FAB ──────────────────────────────────────────
          if (!_isLoadingSpaces)
            Positioned(
              right: 20,
              bottom: visible.isNotEmpty ? 290 : 110,
              child: FloatingActionButton(
                heroTag: 'refresh_btn',
                backgroundColor: AppColor.inputFillColor,
                onPressed: _fetchSpaces,
                child: const Icon(Icons.refresh, color: Colors.white70),
              ),
            ),

          // ── Bottom cards ─────────────────────────────────────────
          if (!_isLoadingSpaces && visible.isNotEmpty)
            Positioned(
              bottom: 20, left: 0, right: 0, height: 180,
              child: _buildBottomCards(visible),
            ),

          // ── Empty state ──────────────────────────────────────────
          if (!_isLoadingSpaces && _allSpaces.isEmpty && _loadError == null)
            _buildEmptyState(),

          // ── Error state ──────────────────────────────────────────
          if (_loadError != null)
            _buildErrorState(),

          // ── Loading overlay ───────────────────────────────────────
          if (_isLoadingLocation || _isLoadingSpaces)
            Container(
              color: AppColor.primaryColor.withValues(alpha: 0.7),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(
                        color: AppColor.buttonPrimaryColor),
                    const SizedBox(height: 16),
                    Text(
                      _isLoadingLocation
                          ? 'Getting your location…'
                          : 'Loading spaces…',
                      style: GoogleFonts.poppins(
                          color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Map widget ────────────────────────────────────────────────────
  Widget _buildMap(List<_MapSpace> spaces) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _currentLocation ?? const LatLng(36.8065, 10.1815),
        initialZoom: 13.0,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.spotfinder.app',
        ),

        // User location marker
        if (_currentLocation != null)
          MarkerLayer(
            markers: [
              Marker(
                point: _currentLocation!,
                width: 60,
                height: 60,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColor.buttonPrimaryColor
                            .withValues(alpha: 0.2),
                      ),
                    ),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                            color: AppColor.buttonPrimaryColor, width: 5),
                        boxShadow: const [
                          BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: Offset(0, 4))
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

        // Building markers
        if (spaces.isNotEmpty)
          MarkerLayer(
            markers: spaces.asMap().entries.map((entry) {
              final i = entry.key;
              final ms = entry.value;
              final isSelected = _selectedIndex == i;

              return Marker(
                point: ms.coordinates,
                width: 70,
                height: 70,
                child: GestureDetector(
                  onTap: () => _onMarkerTapped(i),
                  child: AnimatedScale(
                    scale: isSelected ? 1.25 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColor.buttonPrimaryColor
                                : AppColor.inputFillColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white30,
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isSelected
                                    ? AppColor.buttonPrimaryColor
                                        .withValues(alpha: 0.5)
                                    : Colors.black54,
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.apartment_rounded,
                                color: isSelected
                                    ? Colors.white
                                    : AppColor.iconColor,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                ms.space.priceLabel,
                                style: GoogleFonts.poppins(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColor.buttonPrimaryColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Triangle pointer
                        CustomPaint(
                          size: const Size(12, 6),
                          painter: _TrianglePainter(
                            color: isSelected
                                ? AppColor.buttonPrimaryColor
                                : AppColor.inputFillColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  // ── Top panel ─────────────────────────────────────────────────────
  Widget _buildTopPanel(int count) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 16, 20, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColor.primaryColor.withValues(alpha: 0.97),
            AppColor.primaryColor.withValues(alpha: 0.8),
            AppColor.primaryColor.withValues(alpha: 0.0),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Explore Spaces',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  shadows: const [
                    Shadow(color: Colors.black45, blurRadius: 4)
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColor.buttonPrimaryColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color:
                          AppColor.buttonPrimaryColor.withValues(alpha: 0.5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.apartment,
                        color: AppColor.buttonPrimaryColor, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      '$count place${count != 1 ? 's' : ''}',
                      style: GoogleFonts.poppins(
                          color: AppColor.buttonPrimaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Search bar
          Container(
            decoration: BoxDecoration(
              color: AppColor.inputFillColor.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 4))
              ],
            ),
            child: TextField(
              controller: _searchCtrl,
              style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
              onChanged: (v) => setState(() {
                _searchQuery = v;
                _selectedIndex = 0;
              }),
              decoration: InputDecoration(
                hintText: 'Search by name, building or address…',
                hintStyle:
                    GoogleFonts.inter(color: Colors.white38, fontSize: 13),
                prefixIcon:
                    const Icon(Icons.search, color: Colors.white38, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? GestureDetector(
                        onTap: () => setState(() {
                          _searchCtrl.clear();
                          _searchQuery = '';
                        }),
                        child: const Icon(Icons.close,
                            color: Colors.white38, size: 18),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Bottom swipeable cards ────────────────────────────────────────
  Widget _buildBottomCards(List<_MapSpace> spaces) {
    return PageView.builder(
      controller: _pageController,
      itemCount: spaces.length,
      onPageChanged: (i) {
        setState(() => _selectedIndex = i);
        _mapController.move(spaces[i].coordinates, 15.0);
      },
      itemBuilder: (context, i) {
        final ms = spaces[i];
        final s = ms.space;
        final isSelected = _selectedIndex == i;
        final hasImage = s.images.isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          margin: EdgeInsets.only(
            right: 12,
            bottom: isSelected ? 10 : 0,
            top: isSelected ? 0 : 10,
          ),
          decoration: BoxDecoration(
            color: AppColor.inputFillColor.withValues(alpha: 0.97),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected
                  ? AppColor.buttonPrimaryColor
                  : Colors.white10,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? AppColor.buttonPrimaryColor.withValues(alpha: 0.25)
                    : Colors.black45,
                blurRadius: 16,
                offset: const Offset(0, 8),
              )
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => SpaceDetailsScreen(space: s)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Thumbnail
                    Container(
                      width: 80,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [
                            AppColor.buttonPrimaryColor
                                .withValues(alpha: 0.35),
                            AppColor.buttonSecondaryColor
                                .withValues(alpha: 0.45),
                          ],
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: hasImage
                          ? Image.network(s.images.first,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const _BuildingIcon())
                          : const _BuildingIcon(),
                    ),
                    const SizedBox(width: 16),

                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Name
                          Text(
                            s.name,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          // Building + location
                          Row(
                            children: [
                              const Icon(Icons.apartment,
                                  color: AppColor.iconColor, size: 13),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  s.batimentName.isNotEmpty
                                      ? s.batimentName
                                      : s.location,
                                  style: GoogleFonts.poppins(
                                      color: AppColor.iconColor,
                                      fontSize: 11),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // Tags row
                          if (s.tags.isNotEmpty)
                            Wrap(
                              spacing: 4,
                              children: s.tags.take(2).map((t) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColor.buttonPrimaryColor
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  t,
                                  style: GoogleFonts.inter(
                                    color: AppColor.buttonPrimaryColor,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )).toList(),
                            ),
                          const Spacer(),
                          // Price + capacity
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF22C55E)
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${s.seatsLeft} seats',
                                  style: GoogleFonts.poppins(
                                      color: const Color(0xFF22C55E),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                              Text(
                                s.priceLabel,
                                style: GoogleFonts.poppins(
                                  color: AppColor.buttonPrimaryColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Empty state ───────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColor.inputFillColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.location_off_outlined,
                  color: Colors.white38, size: 40),
            ),
            const SizedBox(height: 20),
            Text(
              'No spaces on map yet',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ask a manager to add their building with GPS coordinates — it will appear here automatically.',
              textAlign: TextAlign.center,
              style:
                  GoogleFonts.inter(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _fetchSpaces,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.buttonPrimaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Error state ───────────────────────────────────────────────────
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded,
                color: Colors.redAccent, size: 48),
            const SizedBox(height: 16),
            Text(
              'Could not load spaces',
              style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              _loadError ?? '',
              style: GoogleFonts.inter(color: Colors.white54, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _fetchSpaces,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.buttonPrimaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Internal data model ─────────────────────────────────────────────
class _MapSpace {
  final HomeSpace space;
  final LatLng coordinates;
  const _MapSpace({required this.space, required this.coordinates});
}

// ── Building icon placeholder ───────────────────────────────────────
class _BuildingIcon extends StatelessWidget {
  const _BuildingIcon();
  @override
  Widget build(BuildContext context) => Icon(
        Icons.apartment_rounded,
        color: Colors.white.withValues(alpha: 0.4),
        size: 32,
      );
}

// ── Triangle pointer for markers ────────────────────────────────────
class _TrianglePainter extends CustomPainter {
  final Color color;
  const _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TrianglePainter old) => old.color != color;
}
