import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/admin_service.dart';

class ReservationsContent extends StatefulWidget {
  const ReservationsContent({Key? key}) : super(key: key);

  @override
  State<ReservationsContent> createState() => _ReservationsContentState();
}

class _ReservationsContentState extends State<ReservationsContent> {
  List<Reservation> _reservations = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    setState(() { _isLoading = true; _error = null; });
    final result = await AdminService.fetchReservations();
    if (!mounted) return;
    if (result.success) {
      setState(() { _reservations = result.data!; _isLoading = false; });
    } else {
      setState(() { _error = result.errorMessage; _isLoading = false; });
    }
  }

  Color _statusBg(String status) {
    switch (status) {
      case 'Confirmed':
      case 'Confirmée':
        return const Color(0xFFE8F5E9);
      case 'Pending':
      case 'En attente':
        return const Color(0xFFFFF3E0);
      default:
        return const Color(0xFFFFEBEE);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Confirmed':
      case 'Confirmée':
        return const Color(0xFF2E7D32);
      case 'Pending':
      case 'En attente':
        return const Color(0xFFE65100);
      default:
        return const Color(0xFFC62828);
    }
  }

  Future<void> _confirmDelete(Reservation r) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete reservation',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete ${r.name}\'s reservation?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final result = await AdminService.deleteReservation(r.id);
      if (!mounted) return;
      if (result.success) {
        setState(() => _reservations.removeWhere((res) => res.id == r.id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reservation deleted.'),
            backgroundColor: Color(0xFF43A047),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.errorMessage ?? 'Error during deletion.'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Reservations List',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 24),
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF43A047)));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: const TextStyle(color: Colors.redAccent)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadReservations,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF43A047)),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (_reservations.isEmpty) {
      return const Center(
        child: Text('No reservations.',
            style: TextStyle(color: Color(0xFF555555))),
      );
    }
    return RefreshIndicator(
      color: const Color(0xFF43A047),
      onRefresh: _loadReservations,
      child: ListView.builder(
        itemCount: _reservations.length,
        itemBuilder: (context, index) => _buildReservationItem(_reservations[index]),
      ),
    );
  }

  Widget _buildReservationItem(Reservation r) {
    final bg = _statusBg(r.status);
    final color = _statusColor(r.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.calendar_today, color: Color(0xFF43A047)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF1A1A2E)),
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(r.space,
                    style: const TextStyle(color: Color(0xFF555555), fontSize: 13),
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${r.date}  •  ${r.time}',
                    style: const TextStyle(color: Color(0xFF777777), fontSize: 12),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(r.status,
                    style: TextStyle(
                        color: color, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => _confirmDelete(r),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
