import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/admin_service.dart';

class StatisticsContent extends StatefulWidget {
  const StatisticsContent({Key? key}) : super(key: key);

  @override
  State<StatisticsContent> createState() => _StatisticsContentState();
}

class _StatisticsContentState extends State<StatisticsContent> {
  AdminStats _stats = AdminStats.empty;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() { _isLoading = true; _error = null; });
    final result = await AdminService.fetchStats();
    if (!mounted) return;
    if (result.success) {
      setState(() { _stats = result.data!; _isLoading = false; });
    } else {
      setState(() { _error = result.errorMessage; _isLoading = false; });
    }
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
            Text(_error!, style: const TextStyle(color: Colors.redAccent)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadStats,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF43A047)),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF43A047),
      onRefresh: _loadStats,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Analyse des statistiques',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 16),

            // ── Top stat cards ──────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatCard('Total réservations', '${_stats.totalReservations}', const Color(0xFF2196F3)),
                _buildStatCard('Taux confirmé', '${_stats.confirmedRate}%', const Color(0xFF4CAF50)),
                _buildStatCard('Taux annulé', '${_stats.cancelledRate}%', const Color(0xFFF44336)),
                _buildStatCard('Taux attente', '${_stats.pendingRate}%', const Color(0xFFFF9800)),
              ],
            ),
            const SizedBox(height: 24),

            // ── Bottom layout ───────────────────────────────────────
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Analytical details
                  Expanded(
                    flex: 5,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Détails analytiques',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 24),
                          _buildDetailRow('Nombre total des espaces', '${_stats.spaces}'),
                          const SizedBox(height: 16),
                          _buildDetailRow('Nombre total des gestionnaires', '${_stats.managers}'),
                          const SizedBox(height: 16),
                          _buildDetailRow('Nombre total des utilisateurs', '${_stats.users}'),
                          const SizedBox(height: 16),
                          _buildDetailRow('Espace le plus réservé', _stats.mostReservedSpace),
                          const SizedBox(height: 16),
                          _buildDetailRow('Gestionnaire le plus actif', _stats.mostActiveManager),
                          const SizedBox(height: 16),
                          _buildDetailRow("Réservations aujourd'hui", '${_stats.todayReservations}'),
                          const SizedBox(height: 16),
                          _buildDetailRow('Réservations cette semaine', '${_stats.weekReservations}'),
                          const SizedBox(height: 16),
                          _buildDetailRow("Taux d'occupation global",
                              '${_stats.confirmedRate}%'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),

                  // Status breakdown
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Répartition par statut',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 24),
                              _buildStatusRow('Confirmées', '${_stats.confirmed}',
                                  const Color(0xFFE8F5E9), const Color(0xFF4CAF50)),
                              const SizedBox(height: 16),
                              _buildStatusRow('En attente', '${_stats.pending}',
                                  const Color(0xFFFFF3E0), const Color(0xFFFF9800)),
                              const SizedBox(height: 16),
                              _buildStatusRow('Annulées', '${_stats.cancelled}',
                                  const Color(0xFFFFEBEE), const Color(0xFFF44336)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Observation',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 14)),
                              SizedBox(height: 8),
                              Text(
                                'Le taux de confirmation reste élevé. Les annulations '
                                'représentent une part modérée des réservations.',
                                style: TextStyle(
                                    color: Color(0xFF333333),
                                    fontSize: 14,
                                    height: 1.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(color: Color(0xFF555555), fontSize: 13)),
            const SizedBox(height: 16),
            Text(value,
                style: TextStyle(
                    color: color, fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(label,
              style: const TextStyle(color: Color(0xFF555555), fontSize: 13)),
        ),
        const SizedBox(width: 8),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
      ],
    );
  }

  Widget _buildStatusRow(
      String label, String value, Color bgColor, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: iconColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 12),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          Text(value,
              style: TextStyle(color: iconColor, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
