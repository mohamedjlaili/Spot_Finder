import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/manager_service.dart';

class ManagerReservationsContent extends StatefulWidget {
  const ManagerReservationsContent({Key? key}) : super(key: key);

  @override
  State<ManagerReservationsContent> createState() =>
      _ManagerReservationsContentState();
}

class _ManagerReservationsContentState
    extends State<ManagerReservationsContent> {
  List<ManagerReservation> _allReservations = [];
  bool _isLoading = true;
  String? _error;

  // Filter: null = all
  String? _activeFilter;

  static const Color _accent   = Color(0xFF43A047);
  static const Color _textDark = Color(0xFF1A1A2E);
  static const Color _textGray = Color(0xFF555555);

  final List<_FilterChipDef> _filters = const [
    _FilterChipDef(label: 'Toutes',    rawStatus: null,         color: Color(0xFF607D8B)),
    _FilterChipDef(label: 'Confirmée', rawStatus: 'valide',     color: Color(0xFF4CAF50)),
    _FilterChipDef(label: 'En attente',rawStatus: 'en_attente', color: Color(0xFFFF9800)),
    _FilterChipDef(label: 'Annulée',   rawStatus: 'refuse',     color: Color(0xFFF44336)),
  ];

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final result = await ManagerService.fetchReservations();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result.success) {
        _allReservations = result.data!;
      } else {
        _error = result.errorMessage;
      }
    });
  }

  List<ManagerReservation> get _filtered {
    if (_activeFilter == null) return _allReservations;
    return _allReservations
        .where((r) => r.rawStatus == _activeFilter)
        .toList();
  }

  Color _statusColor(String rawStatus) {
    switch (rawStatus) {
      case 'valide':
        return const Color(0xFF4CAF50);
      case 'en_attente':
        return const Color(0xFFFF9800);
      case 'refuse':
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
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
            const Icon(Icons.wifi_off_outlined,
                size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(_error!,
                style: const TextStyle(color: _textGray),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadReservations,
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

    final filtered = _filtered;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header row ────────────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_allReservations.length} réservation${_allReservations.length != 1 ? "s" : ""}',
                  style: const TextStyle(
                      fontSize: 13, color: _textGray),
                ),
              ],
            ),
            IconButton(
              onPressed: _loadReservations,
              icon: const Icon(Icons.refresh, color: _accent),
              tooltip: 'Actualiser',
            ),
          ],
        ),

        const SizedBox(height: 12),

        // ── Filter chips ──────────────────────────────────────────
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: _filters.map((f) {
              final isSelected = _activeFilter == f.rawStatus;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(
                    f.label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : f.color,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (_) => setState(
                      () => _activeFilter = f.rawStatus),
                  backgroundColor: Colors.white,
                  selectedColor: f.color,
                  checkmarkColor: Colors.white,
                  side: BorderSide(color: f.color.withValues(alpha: 0.5)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 16),

        // ── Reservation list ──────────────────────────────────────
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.event_busy_outlined,
                          size: 56,
                          color: Colors.grey.shade300),
                      const SizedBox(height: 12),
                      Text(
                        _activeFilter == null
                            ? 'Aucune réservation pour vos espaces.'
                            : 'Aucune réservation avec ce statut.',
                        style: const TextStyle(
                            color: _textGray, fontSize: 15),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: _accent,
                  onRefresh: _loadReservations,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) =>
                        _reservationCard(filtered[i]),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _reservationCard(ManagerReservation r) {
    final color = _statusColor(r.rawStatus);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          hoverColor: color.withValues(alpha: 0.04),
          onTap: () => _showReservationDetail(r),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top row: user + status chip ─────────────────
                Row(children: [
                  // Avatar circle
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: color.withValues(alpha: 0.12),
                    child: Text(
                      r.userName.isNotEmpty
                          ? r.userName[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.userName,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _textDark,
                              fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (r.userEmail.isNotEmpty)
                          Text(
                            r.userEmail,
                            style: const TextStyle(
                                color: _textGray, fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  // Status chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      r.status,
                      style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ]),

                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 14),

                // ── Details grid ────────────────────────────────
                Wrap(
                  spacing: 24,
                  runSpacing: 10,
                  children: [
                    _detailItem(
                        Icons.meeting_room_outlined, 'Salle', r.space),
                    if (r.batiment.isNotEmpty)
                      _detailItem(Icons.apartment_outlined, 'Bâtiment',
                          r.batiment),
                    _detailItem(
                        Icons.calendar_today_outlined, 'Date', r.date),
                    if (r.time.isNotEmpty && r.time != ' – ')
                      _detailItem(
                          Icons.access_time_outlined, 'Horaire', r.time),
                  ],
                ),

                if (r.commentaire.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.comment_outlined,
                            size: 14, color: _textGray),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            r.commentaire,
                            style: const TextStyle(
                                color: _textGray, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailItem(IconData icon, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey.shade500),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    color: _textGray, fontSize: 10)),
            Text(value,
                style: const TextStyle(
                    color: _textDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
          ],
        ),
      ],
    );
  }

  void _showReservationDetail(ManagerReservation r) {
    final color = _statusColor(r.rawStatus);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Text(
                  r.userName.isNotEmpty
                      ? r.userName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 18),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.userName,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: _textDark)),
                    if (r.userEmail.isNotEmpty)
                      Text(r.userEmail,
                          style: const TextStyle(
                              color: _textGray, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(r.status,
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold)),
              ),
            ]),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 16),
            _modalRow(Icons.meeting_room_outlined, 'Salle', r.space),
            if (r.batiment.isNotEmpty)
              _modalRow(Icons.apartment_outlined, 'Bâtiment', r.batiment),
            _modalRow(Icons.calendar_today_outlined, 'Date', r.date),
            if (r.time.isNotEmpty && r.time != ' – ')
              _modalRow(Icons.access_time_outlined, 'Horaire', r.time),
            if (r.commentaire.isNotEmpty)
              _modalRow(Icons.comment_outlined, 'Commentaire', r.commentaire),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _modalRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Icon(icon, size: 18, color: _accent),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: _textGray, fontSize: 11)),
              Text(value,
                  style: const TextStyle(
                      color: _textDark,
                      fontWeight: FontWeight.w600,
                      fontSize: 14)),
            ],
          ),
        ),
      ]),
    );
  }
}

// ── Filter chip definition ───────────────────────────────────────────

class _FilterChipDef {
  final String label;
  final String? rawStatus;
  final Color color;
  const _FilterChipDef(
      {required this.label,
      required this.rawStatus,
      required this.color});
}
