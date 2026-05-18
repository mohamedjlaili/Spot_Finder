import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/admin_service.dart';

class DashboardContent extends StatefulWidget {
  final Function(int)? onNavigate;

  const DashboardContent({Key? key, this.onNavigate}) : super(key: key);

  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent> {
  AdminStats _stats = AdminStats.empty;
  List<Reservation> _recentReservations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final statsResult = await AdminService.fetchStats();
    final reservResult = await AdminService.fetchReservations();

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (statsResult.success) _stats = statsResult.data!;
      if (reservResult.success) {
        // Show only the 3 most recent
        _recentReservations = reservResult.data!.take(3).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isDesktop = MediaQuery.of(context).size.width > 800;

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF43A047)),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF43A047),
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Summary cards ───────────────────────────────────────
            if (isDesktop)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: _buildSummaryCard('Spaces', '${_stats.spaces}', Icons.door_front_door_outlined, const Color(0xFF4CAF50), onTap: () => widget.onNavigate?.call(2))),
                  const SizedBox(width: 16),
                  Expanded(child: _buildSummaryCard('Managers', '${_stats.managers}', Icons.people_outline, const Color(0xFFFF9800), onTap: () => widget.onNavigate?.call(1))),
                  const SizedBox(width: 16),
                  Expanded(child: _buildSummaryCard('Reservations', '${_stats.totalReservations}', Icons.calendar_today_outlined, const Color(0xFF2196F3), onTap: () => widget.onNavigate?.call(3))),
                  const SizedBox(width: 16),
                  Expanded(child: _buildSummaryCard('Users', '${_stats.users}', Icons.person_outline, const Color(0xFF9C27B0), onTap: () => widget.onNavigate?.call(1))),
                ],
              )
            else
              Column(
                children: [
                  Row(children: [
                    Expanded(child: _buildSummaryCard('Spaces', '${_stats.spaces}', Icons.door_front_door_outlined, const Color(0xFF4CAF50), onTap: () => widget.onNavigate?.call(2))),
                    const SizedBox(width: 16),
                    Expanded(child: _buildSummaryCard('Managers', '${_stats.managers}', Icons.people_outline, const Color(0xFFFF9800), onTap: () => widget.onNavigate?.call(1))),
                  ]),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(child: _buildSummaryCard('Reservations', '${_stats.totalReservations}', Icons.calendar_today_outlined, const Color(0xFF2196F3), onTap: () => widget.onNavigate?.call(3))),
                    const SizedBox(width: 16),
                    Expanded(child: _buildSummaryCard('Users', '${_stats.users}', Icons.person_outline, const Color(0xFF9C27B0), onTap: () => widget.onNavigate?.call(1))),
                  ]),
                ],
              ),

            const SizedBox(height: 24),

            // ── Lower section ───────────────────────────────────────
            if (isDesktop)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 1, child: _buildGeneralSummary()),
                    const SizedBox(width: 24),
                    Expanded(flex: 2, child: _buildLastReservations()),
                  ],
                ),
              )
            else
              Column(
                children: [
                  _buildGeneralSummary(),
                  const SizedBox(height: 24),
                  _buildLastReservations(),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color, {VoidCallback? onTap}) {
    return Material(
      color: Colors.white,
      shadowColor: color.withValues(alpha: 0.2),
      elevation: 0,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        hoverColor: color.withValues(alpha: 0.05),
        splashColor: color.withValues(alpha: 0.1),
        highlightColor: color.withValues(alpha: 0.1),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 16),
              Text(title,
                  style: const TextStyle(color: Color(0xFF555555), fontSize: 13),
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(value,
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A2E))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralSummary() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('General Summary',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
          const SizedBox(height: 24),
          _buildSummaryRow('Most reserved space', _stats.mostReservedSpace),
          const SizedBox(height: 16),
          _buildSummaryRow('Most active manager', _stats.mostActiveManager),
          const SizedBox(height: 16),
          _buildSummaryRow('Confirmed reservations', '${_stats.confirmed}'),
          const SizedBox(height: 16),
          _buildSummaryRow('Cancelled reservations', '${_stats.cancelled}'),
          const SizedBox(height: 16),
          _buildSummaryRow('Pending reservations', '${_stats.pending}'),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: const TextStyle(color: Color(0xFF555555), fontSize: 13)),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Text(value,
              style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E)),
              textAlign: TextAlign.right),
        ),
      ],
    );
  }

  Widget _buildLastReservations() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Latest reservations',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
          const SizedBox(height: 16),
          if (_recentReservations.isEmpty)
            const Text('No recent reservations.',
                style: TextStyle(color: Color(0xFF777777)))
          else
            ..._recentReservations
                .map((r) => _buildReservationItem(r.name, r.space, r.status))
                .toList(),
        ],
      ),
    );
  }

  Widget _buildReservationItem(String user, String space, String status) {
    Color iconColor;
    switch (status) {
      case 'Confirmed':
      case 'Confirmée':
        iconColor = Colors.green;
        break;
      case 'Pending':
      case 'En attente':
        iconColor = Colors.orange;
        break;
      default:
        iconColor = Colors.red;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(12),
        hoverColor: iconColor.withValues(alpha: 0.05),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.calendar_today, color: iconColor, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E)),
                        overflow: TextOverflow.ellipsis),
                    Text(space,
                        style: const TextStyle(color: Color(0xFF555555), fontSize: 12),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
