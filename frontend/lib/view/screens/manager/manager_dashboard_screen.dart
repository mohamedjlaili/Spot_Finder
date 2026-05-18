import 'package:flutter/material.dart';
import 'package:flutter_application_1/view/screens/manager/manager_dashboard_content.dart';
import 'package:flutter_application_1/view/screens/manager/manager_batiment_content.dart';
import 'package:flutter_application_1/view/screens/manager/manager_reservations_content.dart';
import 'package:flutter_application_1/view/screens/authentification/login_screen.dart';

class ManagerDashboardScreen extends StatefulWidget {
  const ManagerDashboardScreen({Key? key}) : super(key: key);

  @override
  State<ManagerDashboardScreen> createState() => _ManagerDashboardScreenState();
}

class _ManagerDashboardScreenState extends State<ManagerDashboardScreen> {
  int _selectedIndex = 0;

  // ── Navigation metadata ─────────────────────────────────────────
  final List<String> _menuTitles = [
    'Tableau de bord',
    'Mon Bâtiment',
    'Réservations',
  ];

  final List<IconData> _menuIcons = [
    Icons.dashboard_outlined,
    Icons.apartment_outlined,
    Icons.calendar_today_outlined,
  ];

  List<Widget> get _contentViews => [
        ManagerDashboardContent(
          onNavigate: (i) => setState(() => _selectedIndex = i),
        ),
        const ManagerBatimentContent(),
        const ManagerReservationsContent(),
      ];

  // ── Theme colours (match Admin dashboard) ───────────────────────
  static const Color _accent    = Color(0xFF43A047);
  static const Color _accentBg  = Color(0xFFE8F5E9);
  static const Color _bg        = Color(0xFFF3F4F6);

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: _bg,
      body: Row(
        children: [
          if (isDesktop) _buildSideMenu(),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: _contentViews[_selectedIndex],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      drawer: isDesktop ? null : Drawer(child: _buildSideMenu()),
      bottomNavigationBar: isDesktop ? null : _buildBottomNav(),
    );
  }

  // ── Top bar ─────────────────────────────────────────────────────
  Widget _buildTopBar() {
    final isMobile = MediaQuery.of(context).size.width <= 800;
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 16 : 24, vertical: 16),
      color: Colors.white,
      child: Row(
        children: [
          // On mobile, show menu icon; on desktop, show back arrow
          if (isMobile)
            Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.menu, color: Colors.black87),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black87),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                if (_selectedIndex != 0) {
                  setState(() => _selectedIndex = 0);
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
          // Icon badge
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _accentBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_menuIcons[_selectedIndex],
                color: _accent, size: 20),
          ),
          const SizedBox(width: 12),
          // Title column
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
                    'Gestion de votre espace coworking',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Manager badge
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 10 : 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.manage_accounts,
                    color: _accent, size: 16),
                if (!isMobile) ...[
                  const SizedBox(width: 8),
                  const Text(
                    'Manager',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Side menu (desktop + drawer) ────────────────────────────────
  Widget _buildSideMenu() {
    return Container(
      width: 230,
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
            padding: EdgeInsets.only(left: 24, top: 12, bottom: 28),
            child: Text(
              'Manager Dashboard',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: _menuTitles.length,
              itemBuilder: (_, i) => _buildMenuItem(
                index: i,
                title: _menuTitles[i],
                icon: _menuIcons[i],
              ),
            ),
          ),
          const Divider(height: 1),
          // Logout
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: ListTile(
              leading:
                  const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text(
                'Déconnexion',
                style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w600),
              ),
              onTap: _confirmLogout,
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
    final selected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: ListTile(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        tileColor: selected ? _accentBg : Colors.transparent,
        hoverColor: _accentBg.withValues(alpha: 0.5),
        leading: Icon(icon,
            color: selected ? _accent : Colors.grey.shade600),
        title: Text(
          title,
          style: TextStyle(
            color: selected ? _accent : Colors.grey.shade700,
            fontWeight:
                selected ? FontWeight.bold : FontWeight.w500,
            fontSize: 14,
          ),
        ),
        onTap: () {
          setState(() => _selectedIndex = index);
          if (MediaQuery.of(context).size.width <= 800) {
            Navigator.pop(context); // close drawer
          }
        },
      ),
    );
  }

  // ── Bottom navigation bar (mobile) ──────────────────────────────
  Widget _buildBottomNav() {
    return NavigationBar(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (i) => setState(() => _selectedIndex = i),
      backgroundColor: Colors.white,
      indicatorColor: _accentBg,
      destinations: List.generate(
        _menuTitles.length,
        (i) => NavigationDestination(
          icon: Icon(_menuIcons[i], color: Colors.grey.shade600),
          selectedIcon: Icon(_menuIcons[i], color: _accent),
          label: _menuTitles[i],
        ),
      ),
    );
  }

  // ── Logout dialog ───────────────────────────────────────────────
  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Déconnexion',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler',
                style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Déconnecter'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }
}
