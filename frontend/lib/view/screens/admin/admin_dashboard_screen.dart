import 'package:flutter/material.dart';
import 'package:flutter_application_1/view/screens/admin/dashboard_content.dart';
import 'package:flutter_application_1/view/screens/admin/gestionnaires_content.dart';
import 'package:flutter_application_1/view/screens/admin/spaces_content.dart';
import 'package:flutter_application_1/view/screens/admin/reservations_content.dart';
import 'package:flutter_application_1/view/screens/admin/statistics_content.dart';
import 'package:flutter_application_1/view/screens/authentification/login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  List<Widget> get _contentViews => [
    DashboardContent(onNavigate: (index) {
      setState(() {
        _selectedIndex = index;
      });
    }),
    const GestionnairesContent(),
    const SpacesContent(),
    const ReservationsContent(),
    const StatisticsContent(),
  ];

  final List<String> _menuTitles = [
    'Tableau de bord',
    'Gestionnaires',
    'Espaces',
    'Réservations',
    'Statistiques',
  ];

  final List<IconData> _menuIcons = [
    Icons.dashboard_outlined,
    Icons.people_outline,
    Icons.door_front_door_outlined,
    Icons.calendar_today_outlined,
    Icons.bar_chart_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    bool isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: Row(
        children: [
          // Side Navigation
          if (isDesktop)
            _buildSideMenu(),
          
          // Main Content Area
          Expanded(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: _contentViews[_selectedIndex],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      drawer: !isDesktop ? Drawer(child: _buildSideMenu()) : null,
    );
  }

  Widget _buildTopBar() {
    bool isMobile = MediaQuery.of(context).size.width <= 800;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: 16),
      color: Colors.white,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () {
              if (_selectedIndex != 0) {
                // Go back to the main dashboard tab
                setState(() {
                  _selectedIndex = 0;
                });
              } else if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
          SizedBox(width: isMobile ? 12 : 24),
          if (isMobile) const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _menuIcons[_selectedIndex],
              color: const Color(0xFF43A047),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _menuTitles[_selectedIndex],
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (!isMobile)
                  const Text(
                    'Gestion de la plateforme coworking',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 8, 8, 8),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.person, color: Color(0xFF43A047), size: 16),
                if (!isMobile) ...[
                  const SizedBox(width: 8),
                  const Text(
                    'Admin',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSideMenu() {
    return Container(
      width: 250,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Image.asset(
              'assets/images/logo.png',
              height: 48,
              alignment: Alignment.centerLeft,
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 24.0, top: 16, bottom: 32),
            child: Text(
              'Admin Dashboard',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _menuTitles.length,
              itemBuilder: (context, index) {
                return _buildMenuItem(
                  index: index,
                  title: _menuTitles[index],
                  icon: _menuIcons[index],
                );
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text(
                'Déconnexion',
                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600),
              ),
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    title: const Text('Déconnexion', style: TextStyle(fontWeight: FontWeight.bold)),
                    content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Annuler', style: TextStyle(color: Colors.grey)),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Déconnecter'),
                      ),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required int index,
    required String title,
    required IconData icon,
  }) {
    bool isSelected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        tileColor: isSelected ? const Color(0xFFE8F5E9) : Colors.transparent,
        hoverColor: const Color(0xFFE8F5E9).withValues(alpha: 0.5),
        leading: Icon(
          icon,
          color: isSelected ? const Color(0xFF43A047) : Colors.grey.shade600,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? const Color(0xFF43A047) : Colors.grey.shade700,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
          if (MediaQuery.of(context).size.width <= 800) {
            Navigator.pop(context); // Close drawer on mobile
          }
        },
      ),
    );
  }
}
