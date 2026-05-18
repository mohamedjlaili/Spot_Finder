import 'dart:math' as math;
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
  // Map state
  final MapController _mapController = MapController();
  LatLng? _currentLocation;
  bool _isLoadingLocation = true;

  // Search parameters
  double _radiusKm = 3.0;
  
  // All generated spaces
  List<Map<String, dynamic>> _allMapSpaces = [];

  // Used to track which space card is currently focused
  int _selectedSpaceIndex = 0;
  final PageController _pageController = PageController(viewportFraction: 0.85);

  @override
  void initState() {
    super.initState();
    _initLocationAndSpaces();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _initLocationAndSpaces() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _fallbackToTunis();
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _fallbackToTunis();
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _fallbackToTunis();
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5),
      );
      _setLocation(LatLng(position.latitude, position.longitude));
    } catch (e) {
      _fallbackToTunis();
    }
  }

  void _fallbackToTunis() {
    _setLocation(const LatLng(36.8065, 10.1815));
  }

  void _setLocation(LatLng location) {
    if (!mounted) return;
    setState(() {
      _currentLocation = location;
      _isLoadingLocation = false;
      _allMapSpaces = _generateNearbyRealSpaces(location);
    });
    
    // Move map to new location
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted && _currentLocation != null) {
        _recenterMap();
      }
    });
  }

  // Generate real spaces with exact distances distributed around the user
  List<Map<String, dynamic>> _generateNearbyRealSpaces(LatLng center) {
    final random = math.Random(42); // fixed seed so spaces don't jump around on rebuild
    
    final realNames = [
      {'name': 'Level 1', 'rating': 4.8, 'price': '6 DT/hr', 'tags': ['Startups', 'Vibrant'], 'distKm': 0.8},
      {'name': 'Cogite Coworking', 'rating': 4.9, 'price': '6 DT/hr', 'tags': ['WiFi', 'Community'], 'distKm': 1.2},
      {'name': '111-CoThink', 'rating': 4.7, 'price': '5 DT/hr', 'tags': ['Meeting Rooms'], 'distKm': 2.5},
      {'name': 'The Green Box', 'rating': 4.8, 'price': '4 DT/hr', 'tags': ['Eco-friendly', 'AC'], 'distKm': 4.1},
      {'name': 'Ideal Coworking', 'rating': 4.6, 'price': '8 DT/hr', 'tags': ['Corporate', 'High Speed'], 'distKm': 6.3},
      {'name': 'COSER Space', 'rating': 4.5, 'price': '5 DT/hr', 'tags': ['WiFi', 'Coffee'], 'distKm': 8.5},
      {'name': 'Regus Workspace', 'rating': 4.3, 'price': '10 DT/hr', 'tags': ['Premium', 'Private'], 'distKm': 12.0},
      {'name': 'Jasmine Hall', 'rating': 4.4, 'price': '7 DT/hr', 'tags': ['Quiet', 'AC'], 'distKm': 14.5},
      {'name': 'Westeria Hub', 'rating': 4.7, 'price': '5 DT/hr', 'tags': ['24/7', 'Student'], 'distKm': 3.5},
      {'name': 'Tech Station', 'rating': 4.6, 'price': '6 DT/hr', 'tags': ['Developers', 'Dual Monitors'], 'distKm': 18.0},
    ];

    List<Map<String, dynamic>> generated = [];
    
    for (var space in realNames) {
      final double targetDistKm = space['distKm'] as double;
      // 1 degree is roughly 111.32 km
      final double offsetDegrees = targetDistKm / 111.32;
      
      // Random angle
      final double angle = random.nextDouble() * 2 * math.pi;
      
      final lat = center.latitude + (offsetDegrees * math.cos(angle));
      final lng = center.longitude + (offsetDegrees * math.sin(angle) / math.cos(center.latitude * math.pi / 180));
      
      // Recalculate exact distance to be safe
      final distance = const Distance().as(LengthUnit.Meter, center, LatLng(lat, lng)) / 1000.0;
      
      generated.add({
        'name': space['name'],
        'rating': space['rating'],
        'price': space['price'],
        'distanceKm': distance,
        'distanceStr': '${distance.toStringAsFixed(1)} km',
        'seats': '${random.nextInt(10) + 1} seats left',
        'tags': space['tags'],
        'coordinates': LatLng(lat, lng),
        // Mock HomeSpace data for details screen compatibility
        'model': HomeSpace(
          id: random.nextInt(1000),
          name: space['name'] as String,
          type: 'Coworking',
          location: '${distance.toStringAsFixed(1)} km away',
          batimentName: 'Business Center',
          capacity: 50,
          seatsLeft: random.nextInt(10) + 1,
          status: 'disponible',
          prix: double.parse((space['price'] as String).split(' ')[0]),
          images: [],
          managerName: 'Admin',
          managerPhone: '22334455',
          tags: space['tags'] as List<String>,
        )
      });
    }
    
    // Sort by distance
    generated.sort((a, b) => (a['distanceKm'] as double).compareTo(b['distanceKm'] as double));
    return generated;
  }

  // Filter spaces based on current slider radius
  List<Map<String, dynamic>> get _visibleSpaces {
    return _allMapSpaces.where((s) => (s['distanceKm'] as double) <= _radiusKm).toList();
  }

  void _onMarkerTapped(int index) {
    setState(() {
      _selectedSpaceIndex = index;
    });
    
    final spaces = _visibleSpaces;
    if (index >= 0 && index < spaces.length) {
      _mapController.move(spaces[index]['coordinates'], 15.0);
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _recenterMap() {
    if (_currentLocation != null) {
      // Zoom out slightly more as the radius increases
      double zoom = 14.0;
      if (_radiusKm > 5) zoom = 12.5;
      if (_radiusKm > 10) zoom = 11.5;
      if (_radiusKm > 15) zoom = 10.5;
      
      _mapController.move(_currentLocation!, zoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleSpaces = _visibleSpaces;
    
    // Reset selection if it goes out of bounds when radius changes
    if (_selectedSpaceIndex >= visibleSpaces.length) {
      _selectedSpaceIndex = math.max(0, visibleSpaces.length - 1);
    }

    return Scaffold(
      backgroundColor: AppColor.primaryColor,
      body: Stack(
        children: [
          // ── 1. Map Background ──
          _buildMap(visibleSpaces),

          // ── 2. Top Bar (Radius Slider & Stats) ──
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopPanel(visibleSpaces.length),
          ),

          // ── 3. Floating Action Buttons (Recenter) ──
          if (!_isLoadingLocation)
            Positioned(
              right: 20,
              bottom: visibleSpaces.isNotEmpty ? 220 : 40,
              child: FloatingActionButton(
                heroTag: 'recenter_btn',
                backgroundColor: AppColor.buttonPrimaryColor,
                onPressed: _recenterMap,
                child: const Icon(Icons.my_location, color: Colors.white),
              ),
            ),

          // ── 4. Bottom Horizontal Cards ──
          if (!_isLoadingLocation && visibleSpaces.isNotEmpty)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              height: 180,
              child: _buildBottomCards(visibleSpaces),
            ),
            
          // ── Loading overlay ──
          if (_isLoadingLocation)
            Container(
              color: AppColor.primaryColor.withOpacity(0.7),
              child: const Center(
                child: CircularProgressIndicator(color: AppColor.buttonPrimaryColor),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMap(List<Map<String, dynamic>> visibleSpaces) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _currentLocation ?? const LatLng(36.8065, 10.1815),
        initialZoom: 14.0,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        // Dark mode OSM tiles
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.spotfinder.app',
        ),
        
        // Dynamic Radius Circle
        if (_currentLocation != null)
          CircleLayer(
            circles: [
              CircleMarker(
                point: _currentLocation!,
                color: AppColor.buttonPrimaryColor.withOpacity(0.10),
                borderColor: AppColor.buttonPrimaryColor.withOpacity(0.4),
                borderStrokeWidth: 2,
                useRadiusInMeter: true,
                radius: _radiusKm * 1000, // km to meters
              ),
            ],
          ),
          
        // Markers
        if (_currentLocation != null)
          MarkerLayer(
            markers: [
              // User Location Marker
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
                        color: AppColor.buttonPrimaryColor.withOpacity(0.2),
                      ),
                    ),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: AppColor.buttonPrimaryColor, width: 6),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Coworking Spaces Markers
              ...visibleSpaces.asMap().entries.map((entry) {
                final index = entry.key;
                final space = entry.value;
                final isSelected = _selectedSpaceIndex == index && visibleSpaces.length > 1;
                
                return Marker(
                  point: space['coordinates'],
                  width: 50,
                  height: 50,
                  child: GestureDetector(
                    onTap: () => _onMarkerTapped(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                      transform: Matrix4.identity()..scale(isSelected ? 1.2 : 1.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColor.buttonPrimaryColor : AppColor.inputFillColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? Colors.white : Colors.white38,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isSelected ? AppColor.buttonPrimaryColor.withOpacity(0.5) : Colors.black45,
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                )
                              ],
                            ),
                            child: Icon(
                              Icons.business_center,
                              color: isSelected ? Colors.white : AppColor.iconColor,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
      ],
    );
  }

  Widget _buildTopPanel(int count) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 16, 20, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColor.primaryColor.withOpacity(0.95),
            AppColor.primaryColor.withOpacity(0.8),
            AppColor.primaryColor.withOpacity(0.0),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Explore Spaces',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  shadows: [const Shadow(color: Colors.black45, blurRadius: 4)],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColor.buttonPrimaryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColor.buttonPrimaryColor.withOpacity(0.5)),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.map, color: AppColor.buttonPrimaryColor, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      '$count espaces',
                      style: GoogleFonts.poppins(color: AppColor.buttonPrimaryColor, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Radius Control Panel
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColor.inputFillColor.withOpacity(0.85),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.radar, color: Colors.white70, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'Rayon de recherche',
                          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                    Text(
                      '${_radiusKm.toInt()} km',
                      style: GoogleFonts.poppins(
                        color: AppColor.buttonPrimaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: AppColor.buttonPrimaryColor,
                    inactiveTrackColor: Colors.white12,
                    thumbColor: Colors.white,
                    overlayColor: AppColor.buttonPrimaryColor.withOpacity(0.2),
                    trackHeight: 6,
                  ),
                  child: Slider(
                    value: _radiusKm,
                    min: 1.0,
                    max: 20.0,
                    divisions: 19,
                    onChanged: (val) {
                      setState(() {
                        _radiusKm = val;
                      });
                      _recenterMap();
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('1 km', style: GoogleFonts.poppins(color: Colors.white38, fontSize: 10)),
                    Text('20 km', style: GoogleFonts.poppins(color: Colors.white38, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCards(List<Map<String, dynamic>> visibleSpaces) {
    return PageView.builder(
      controller: _pageController,
      itemCount: visibleSpaces.length,
      onPageChanged: (index) {
        setState(() {
          _selectedSpaceIndex = index;
        });
        _mapController.move(visibleSpaces[index]['coordinates'], 15.0);
      },
      itemBuilder: (context, index) {
        final space = visibleSpaces[index];
        final isSelected = _selectedSpaceIndex == index;
        
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          margin: EdgeInsets.only(
            right: 12,
            bottom: isSelected ? 10 : 0,
            top: isSelected ? 0 : 10,
          ),
          decoration: BoxDecoration(
            color: AppColor.inputFillColor.withOpacity(0.95),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected ? AppColor.buttonPrimaryColor : Colors.white10,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected ? AppColor.buttonPrimaryColor.withOpacity(0.2) : Colors.black45,
                blurRadius: 15,
                offset: const Offset(0, 8),
              )
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SpaceDetailsScreen(space: space['model']),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Thumbnail
                    Container(
                      width: 80,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColor.buttonPrimaryColor.withOpacity(0.35),
                            AppColor.buttonSecondaryColor.withOpacity(0.45),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.business_center,
                          color: Colors.white.withOpacity(0.5),
                          size: 32,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            space['name'],
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.near_me, color: AppColor.buttonPrimaryColor, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                space['distanceStr'],
                                style: GoogleFonts.poppins(color: AppColor.iconColor, fontSize: 12),
                              ),
                              const SizedBox(width: 12),
                              const Icon(Icons.star_rounded, color: AppColor.warningColor, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                '${space['rating']}',
                                style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF22C55E).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  space['seats'],
                                  style: GoogleFonts.poppins(color: const Color(0xFF22C55E), fontSize: 10, fontWeight: FontWeight.w600),
                                ),
                              ),
                              Text(
                                space['price'],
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
}
