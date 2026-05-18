import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/manager_service.dart';

class ManagerDashboardContent extends StatefulWidget {
  final Function(int)? onNavigate;

  const ManagerDashboardContent({Key? key, this.onNavigate}) : super(key: key);

  @override
  State<ManagerDashboardContent> createState() =>
      _ManagerDashboardContentState();
}

class _ManagerDashboardContentState extends State<ManagerDashboardContent>
    with SingleTickerProviderStateMixin {
  ManagerStats _stats = ManagerStats.empty;
  List<ManagerReservation> _recentReservations = [];
  bool _isLoading = true;
  String? _error;

  late AnimationController _occupancyController;
  late Animation<double> _occupancyAnimation;

  // ── Brand colours ────────────────────────────────────────────────
  static const Color _accent   = Color(0xFF43A047);
  static const Color _textDark = Color(0xFF1A1A2E);
  static const Color _textGray = Color(0xFF555555);

  @override
  void initState() {
    super.initState();
    _occupancyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _occupancyAnimation = CurvedAnimation(
      parent: _occupancyController,
      curve: Curves.easeOutCubic,
    );
    _loadData();
  }

  @override
  void dispose() {
    _occupancyController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final statsRes = await ManagerService.fetchStats();
    final resvRes  = await ManagerService.fetchReservations();

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (statsRes.success) {
        _stats = statsRes.data!;
        _occupancyController.forward(from: 0);
      } else {
        _error = statsRes.errorMessage;
      }
      if (resvRes.success) {
        _recentReservations = resvRes.data!.take(4).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF43A047)),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_outlined,
                size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(_error!,
                style: const TextStyle(color: Color(0xFF555555)),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      );
    }

    final isDesktop = MediaQuery.of(context).size.width > 800;

    return RefreshIndicator(
      color: _accent,
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── KPI Row ────────────────────────────────────────────
            if (isDesktop)
              Row(children: [
                Expanded(
                  child: _kpiCard(
                    'Réservations aujourd\'hui',
                    '${_stats.todayReservations}',
                    Icons.calendar_today_outlined,
                    const Color(0xFF2196F3),
                    onTap: () => widget.onNavigate?.call(2),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _kpiCard(
                    'Salles au total',
                    '${_stats.totalRooms}',
                    Icons.meeting_room_outlined,
                    const Color(0xFFFF9800),
                    onTap: () => widget.onNavigate?.call(1),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _kpiCard(
                    'Réservations confirmées',
                    '${_stats.confirmed}',
                    Icons.check_circle_outline,
                    _accent,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _kpiCard(
                    'En attente',
                    '${_stats.pending}',
                    Icons.hourglass_top_outlined,
                    const Color(0xFFFF5722),
                  ),
                ),
              ])
            else
              Column(children: [
                Row(children: [
                  Expanded(
                    child: _kpiCard(
                      'Aujourd\'hui',
                      '${_stats.todayReservations}',
                      Icons.calendar_today_outlined,
                      const Color(0xFF2196F3),
                      onTap: () => widget.onNavigate?.call(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _kpiCard(
                      'Salles',
                      '${_stats.totalRooms}',
                      Icons.meeting_room_outlined,
                      const Color(0xFFFF9800),
                      onTap: () => widget.onNavigate?.call(1),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: _kpiCard(
                      'Confirmées',
                      '${_stats.confirmed}',
                      Icons.check_circle_outline,
                      _accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _kpiCard(
                      'En attente',
                      '${_stats.pending}',
                      Icons.hourglass_top_outlined,
                      const Color(0xFFFF5722),
                    ),
                  ),
                ]),
              ]),

            const SizedBox(height: 24),

            // ── Occupancy + Recent Reservations ────────────────────
            if (isDesktop)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 1, child: _occupancyCard()),
                    const SizedBox(width: 24),
                    Expanded(flex: 2, child: _recentReservationsCard()),
                  ],
                ),
              )
            else
              Column(children: [
                _occupancyCard(),
                const SizedBox(height: 20),
                _recentReservationsCard(),
              ]),
          ],
        ),
      ),
    );
  }

  // ── KPI card ────────────────────────────────────────────────────
  Widget _kpiCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.white,
      elevation: 0,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        hoverColor: color.withValues(alpha: 0.05),
        splashColor: color.withValues(alpha: 0.1),
        child: Container(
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
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 14),
              Text(title,
                  style:
                      const TextStyle(color: _textGray, fontSize: 12),
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(value,
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: _textDark)),
            ],
          ),
        ),
      ),
    );
  }

  // ── Occupancy card with animated bar ─────────────────────────────
  Widget _occupancyCard() {
    final ratio = _stats.occupancyRatio;
    final pct   = (ratio * 100).round();

    Color barColor;
    if (pct < 50) {
      barColor = const Color(0xFF4CAF50);
    } else if (pct < 80) {
      barColor = const Color(0xFFFF9800);
    } else {
      barColor = const Color(0xFFF44336);
    }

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
          const Text(
            'Occupation actuelle',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: _textDark),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${_stats.currentOccupancy} / ${_stats.maxCapacity}',
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: _textDark)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: barColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$pct%',
                  style: TextStyle(
                      color: barColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AnimatedBuilder(
              animation: _occupancyAnimation,
              builder: (_, __) => LinearProgressIndicator(
                value: ratio * _occupancyAnimation.value,
                minHeight: 12,
                backgroundColor: Colors.grey.shade100,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _summaryRow('Capacité max', '${_stats.maxCapacity} places'),
          const SizedBox(height: 10),
          _summaryRow('Bâtiments', '${_stats.batimentCount}'),
          const SizedBox(height: 10),
          _summaryRow('Total réservations', '${_stats.totalReservations}'),
          const SizedBox(height: 10),
          _summaryRow('Annulées', '${_stats.cancelled}'),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: _textGray, fontSize: 13)),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: _textDark)),
      ],
    );
  }

  // ── Recent reservations card ─────────────────────────────────────
  Widget _recentReservationsCard() {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Dernières réservations',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: _textDark),
              ),
              TextButton(
                onPressed: () => widget.onNavigate?.call(2),
                child: const Text('Voir tout',
                    style: TextStyle(color: _accent, fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_recentReservations.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('Aucune réservation récente.',
                    style: TextStyle(color: _textGray)),
              ),
            )
          else
            ..._recentReservations.map(_recentCard).toList(),
        ],
      ),
    );
  }

  Widget _recentCard(ManagerReservation r) {
    Color statusColor;
    switch (r.rawStatus) {
      case 'valide':
        statusColor = const Color(0xFF4CAF50);
        break;
      case 'en_attente':
        statusColor = const Color(0xFFFF9800);
        break;
      default:
        statusColor = const Color(0xFFF44336);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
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
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.event_note_outlined,
                color: statusColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.userName,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: _textDark),
                    overflow: TextOverflow.ellipsis),
                Text('${r.space}  ·  ${r.date}',
                    style: const TextStyle(
                        color: _textGray, fontSize: 12),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              r.status,
              style: TextStyle(
                  color: statusColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
