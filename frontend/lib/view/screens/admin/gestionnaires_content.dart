import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/admin_service.dart';

class GestionnairesContent extends StatefulWidget {
  const GestionnairesContent({Key? key}) : super(key: key);

  @override
  State<GestionnairesContent> createState() => _GestionnairesContentState();
}

class _GestionnairesContentState extends State<GestionnairesContent> {
  List<Manager> _managers = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadManagers();
  }

  // ── Data loading ─────────────────────────────────────────────────

  Future<void> _loadManagers() async {
    setState(() { _isLoading = true; _error = null; });
    final result = await AdminService.fetchManagers();
    if (!mounted) return;
    if (result.success) {
      setState(() { _managers = result.data!; _isLoading = false; });
    } else {
      setState(() { _error = result.errorMessage; _isLoading = false; });
    }
  }

  // ── Delete ───────────────────────────────────────────────────────

  Future<void> _confirmDelete(Manager manager) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Supprimer le gestionnaire',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Voulez-vous vraiment supprimer ${manager.name} ?'),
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
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final result = await AdminService.deleteManager(manager.id);
      if (!mounted) return;
      if (result.success) {
        setState(() => _managers.removeWhere((m) => m.id == manager.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${manager.name} supprimé.'),
            backgroundColor: const Color(0xFF43A047),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.errorMessage ?? 'Erreur lors de la suppression.'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // ── Add Manager dialog ───────────────────────────────────────────

  void _showAddManagerDialog() {
    final nameCtrl    = TextEditingController();
    final emailCtrl   = TextEditingController();
    final phoneCtrl   = TextEditingController();
    final companyCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Ajouter un gestionnaire',
              style: TextStyle(fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextField('Nom complet', nameCtrl),
                const SizedBox(height: 16),
                _buildTextField('Email', emailCtrl),
                const SizedBox(height: 16),
                _buildTextField('Téléphone', phoneCtrl),
                const SizedBox(height: 16),
                _buildTextField('Société', companyCtrl),
                const SizedBox(height: 16),
                _buildTextField('Mot de passe', passwordCtrl, obscureText: true),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: const Text('Annuler', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF43A047),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                      if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Le nom et l\'email sont obligatoires.'),
                            backgroundColor: Colors.orange,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      if (passwordCtrl.text.length < 8) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Le mot de passe doit contenir au moins 8 caractères.'),
                            backgroundColor: Colors.orange,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      setDialogState(() => isSaving = true);
                      final result = await AdminService.createManager(
                        name: nameCtrl.text.trim(),
                        email: emailCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        company: companyCtrl.text.trim(),
                        password: passwordCtrl.text,
                      );
                      if (!mounted) return;
                      Navigator.pop(ctx);
                      if (result.success) {
                        setState(() => _managers.add(result.data!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Gestionnaire ajouté avec succès.'),
                            backgroundColor: Color(0xFF43A047),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(result.errorMessage ?? 'Erreur.'),
                            backgroundColor: Colors.redAccent,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Liste des gestionnaires',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E),
              ),
            ),
            ElevatedButton(
              onPressed: _showAddManagerDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF43A047),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Ajouter'),
            ),
          ],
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
              onPressed: _loadManagers,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF43A047)),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }
    if (_managers.isEmpty) {
      return const Center(
        child: Text('Aucun gestionnaire.', style: TextStyle(color: Color(0xFF555555))),
      );
    }
    return RefreshIndicator(
      color: const Color(0xFF43A047),
      onRefresh: _loadManagers,
      child: ListView.builder(
        itemCount: _managers.length,
        itemBuilder: (context, index) => _buildManagerItem(_managers[index]),
      ),
    );
  }

  Widget _buildManagerItem(Manager m) {
    return InkWell(
      onTap: () => _showManagerSpaces(m),
      borderRadius: BorderRadius.circular(16),
      child: Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.person, color: Color(0xFF43A047)),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF1A1A2E))),
                const SizedBox(height: 4),
                Text(m.email,
                    style: const TextStyle(color: Color(0xFF555555), fontSize: 13)),
                const SizedBox(height: 4),
                if (m.phone.isNotEmpty)
                  Text(m.phone,
                      style: const TextStyle(color: Color(0xFF555555), fontSize: 13)),
                if (m.company.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(m.company,
                      style: const TextStyle(color: Color(0xFF777777), fontSize: 13)),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _confirmDelete(m),
          ),
        ],
      ),
    ));
  }

  void _showManagerSpaces(Manager m) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (ctx, scrollController) {
          return Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 16),
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    const Icon(Icons.meeting_room, color: Color(0xFF43A047)),
                    const SizedBox(width: 12),
                    Text(
                      'Espaces de ${m.name}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 32),
              Expanded(
                child: FutureBuilder<AdminResult<List<Space>>>(
                  future: AdminService.fetchSpacesByManager(m.id),
                  builder: (ctx, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                          child: CircularProgressIndicator(color: Color(0xFF43A047)));
                    }
                    if (snapshot.hasError || !snapshot.data!.success) {
                      return const Center(
                          child: Text('Erreur lors du chargement des espaces.',
                              style: TextStyle(color: Colors.red)));
                    }
                    final spaces = snapshot.data!.data!;
                    if (spaces.isEmpty) {
                      return const Center(
                          child: Text('Aucun espace assigné.',
                              style: TextStyle(color: Colors.grey)));
                    }
                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: spaces.length,
                      itemBuilder: (ctx, i) {
                        final s = spaces[i];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.meeting_room_outlined,
                                color: Color(0xFF43A047)),
                          ),
                          title: Text(s.name,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${s.type} • ${s.capacity} places'),
                          trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTextField(String hint, TextEditingController controller, {bool obscureText = false}) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
