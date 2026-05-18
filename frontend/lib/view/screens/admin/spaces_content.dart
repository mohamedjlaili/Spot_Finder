import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/admin_service.dart';

// ─────────────────────────────────────────────────────────────────
//  Lightweight model for a picked photo (works on Web + Mobile)
// ─────────────────────────────────────────────────────────────────
class _PickedPhoto {
  final String name;
  final Uint8List bytes;
  _PickedPhoto({required this.name, required this.bytes});
}

// ─────────────────────────────────────────────────────────────────
//  SpacesContent
// ─────────────────────────────────────────────────────────────────
class SpacesContent extends StatefulWidget {
  const SpacesContent({Key? key}) : super(key: key);

  @override
  State<SpacesContent> createState() => _SpacesContentState();
}

class _SpacesContentState extends State<SpacesContent> {
  List<Space> _spaces = [];
  bool _isLoading = true;
  String? _error;

  // ── Colours shared across widgets ────────────────────────────────
  static const _green = Color(0xFF43A047);
  static const _greenLight = Color(0xFFE8F5E9);

  @override
  void initState() {
    super.initState();
    _loadSpaces();
  }

  // ── Data ─────────────────────────────────────────────────────────

  Future<void> _loadSpaces() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final result = await AdminService.fetchSpaces();
    if (!mounted) return;
    if (result.success) {
      setState(() {
        _spaces = result.data!;
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = result.errorMessage;
        _isLoading = false;
      });
    }
  }

  // ── Delete ───────────────────────────────────────────────────────

  Future<void> _confirmDelete(Space space) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Supprimer l'espace",
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Voulez-vous vraiment supprimer "${space.name}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                const Text('Annuler', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final result = await AdminService.deleteSpace(space.id);
      if (!mounted) return;
      if (result.success) {
        setState(() => _spaces.removeWhere((s) => s.id == space.id));
        _snack('"${space.name}" supprimé.', isError: false);
      } else {
        _snack(result.errorMessage ?? 'Erreur lors de la suppression.',
            isError: true);
      }
    }
  }

  // ── Add Space dialog ─────────────────────────────────────────────

  void _showAddSpaceDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _AddSpaceDialog(
        onSaved: (newSpace) {
          setState(() => _spaces.add(newSpace));
          _snack('Espace "${newSpace.name}" ajouté avec succès.',
              isError: false);
        },
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────

  void _snack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.redAccent : _green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header row with title + Ajouter button ──────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Liste des espaces',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E),
              ),
            ),
            ElevatedButton(
              onPressed: _showAddSpaceDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text(
                'Ajouter',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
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
      return const Center(
          child: CircularProgressIndicator(color: _green));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: const TextStyle(color: Colors.redAccent)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadSpaces,
              style: ElevatedButton.styleFrom(backgroundColor: _green),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }
    if (_spaces.isEmpty) {
      return const Center(
        child: Text('Aucun espace.',
            style: TextStyle(color: Color(0xFF555555))),
      );
    }
    return RefreshIndicator(
      color: _green,
      onRefresh: _loadSpaces,
      child: ListView.builder(
        itemCount: _spaces.length,
        itemBuilder: (context, index) => _buildSpaceItem(_spaces[index]),
      ),
    );
  }

  Widget _buildSpaceItem(Space s) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _greenLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.meeting_room_outlined, color: _green),
              ),
              const SizedBox(width: 24),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF1A1A2E))),
                  const SizedBox(height: 4),
                  Text(s.type,
                      style: const TextStyle(
                          color: Color(0xFF555555), fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(s.location,
                      style: const TextStyle(
                          color: Color(0xFF777777), fontSize: 13)),
                  if (s.managerName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('Gestionnaire: ${s.managerName}',
                        style: const TextStyle(
                            color: Color(0xFF43A047),
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ],
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildStatusBadge(s.status),
              const SizedBox(height: 8),
              Text(
                '${s.capacity} places',
                style: const TextStyle(
                    color: _green,
                    fontWeight: FontWeight.bold,
                    fontSize: 13),
              ),
              const SizedBox(height: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => _confirmDelete(s),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final isAvailable = status.toLowerCase().contains('disponible');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isAvailable
            ? const Color(0xFFE8F5E9)
            : const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isAvailable ? 'Disponible' : 'Occupé',
        style: TextStyle(
          color: isAvailable
              ? const Color(0xFF2E7D32)
              : const Color(0xFFC62828),
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  _AddSpaceDialog — self-contained dialog with photo picking
// ─────────────────────────────────────────────────────────────────
class _AddSpaceDialog extends StatefulWidget {
  final void Function(Space newSpace) onSaved;
  const _AddSpaceDialog({required this.onSaved});

  @override
  State<_AddSpaceDialog> createState() => _AddSpaceDialogState();
}

// ── Place label options ──────────────────────────────────────────
const _labelOptions = [
  'Quiet Study',
  'Meeting Room',
  'Coworking',
];

class _AddSpaceDialogState extends State<_AddSpaceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _seatsCtrl = TextEditingController();

  String? _selectedLabel;
  final List<_PickedPhoto> _photos = [];
  bool _isSaving = false;

  static const _green = Color(0xFF43A047);
  static const _greenLight = Color(0xFFE8F5E9);

  // ── Photo picking ─────────────────────────────────────────────

  Future<void> _pickPhotos() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(
      imageQuality: 85,
    );

    if (picked.isEmpty) return;

    for (final xFile in picked) {
      Uint8List? fileBytes;
      if (kIsWeb) {
        fileBytes = await xFile.readAsBytes();
      } else {
        fileBytes = await File(xFile.path).readAsBytes();
      }

      if (mounted) {
        setState(() {
          _photos.add(_PickedPhoto(name: xFile.name, bytes: fileBytes!));
        });
      }
    }
  }

  void _removePhoto(int index) {
    setState(() => _photos.removeAt(index));
  }

  List<Manager> _managers = [];
  bool _isLoadingManagers = true;
  Manager? _selectedManager;

  @override
  void initState() {
    super.initState();
    _fetchManagers();
  }

  Future<void> _fetchManagers() async {
    final result = await AdminService.fetchManagers();
    if (!mounted) return;
    if (result.success) {
      setState(() {
        _managers = result.data!;
        _isLoadingManagers = false;
      });
    } else {
      setState(() => _isLoadingManagers = false);
    }
  }

  // ── Save ──────────────────────────────────────────────────────

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedManager == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un gestionnaire.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    if (_selectedLabel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un label pour le lieu.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final result = await AdminService.createSpace(
      name: _nameCtrl.text.trim(),
      pricing: double.tryParse(_priceCtrl.text.trim()) ?? 0,
      capacity: int.tryParse(_seatsCtrl.text.trim()) ?? 0,
      managerId: _selectedManager!.id,
      label: _selectedLabel!,
      photos: _photos
          .map((p) => (name: p.name, bytes: p.bytes.toList()))
          .toList(),
    );

    if (mounted) {
      setState(() => _isSaving = false);
      if (result.success) {
        Navigator.pop(context);
        widget.onSaved(result.data!);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.errorMessage ?? 'Erreur lors de la création.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _seatsCtrl.dispose();
    super.dispose();
  }

  // ── Build ─────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding:
          const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Dialog title ──────────────────────────────
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _greenLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child:
                            const Icon(Icons.add_business, color: _green),
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        'Nouvel espace',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close,
                            color: Colors.grey, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Name ─────────────────────────────────────
                  _label('Nom du lieu'),
                  const SizedBox(height: 8),
                  _field(
                    controller: _nameCtrl,
                    hint: 'Ex: Bibliothèque Centrale',
                    icon: Icons.title,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Le nom est obligatoire.'
                        : null,
                  ),
                  const SizedBox(height: 20),

                  // ── Manager ─────────────────────────────────────
                  _label('Gestionnaire'),
                  const SizedBox(height: 8),
                  _isLoadingManagers
                      ? const Center(child: CircularProgressIndicator(color: _green))
                      : DropdownButtonFormField<Manager>(
                          value: _selectedManager,
                          style: const TextStyle(color: Colors.black),
                          dropdownColor: Colors.white,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFF9FAFB),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                          ),
                          hint: const Text('Sélectionner un gestionnaire', style: TextStyle(color: Colors.grey)),
                          items: _managers.map((m) => DropdownMenuItem(
                            value: m,
                            child: Text(m.name),
                          )).toList(),
                          onChanged: (val) => setState(() => _selectedManager = val),
                          validator: (v) => v == null ? 'Requis' : null,
                        ),
                  const SizedBox(height: 20),

                  // ── Label (place type) ────────────────────────
                  _label('Type de lieu'),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _labelOptions.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final opt = _labelOptions[i];
                        final selected = _selectedLabel == opt;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedLabel = opt),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: selected ? _green : const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: selected ? _green : Colors.grey.shade300,
                                width: selected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  opt == 'Quiet Study'
                                      ? Icons.menu_book_outlined
                                      : opt == 'Meeting Room'
                                          ? Icons.meeting_room_outlined
                                          : Icons.workspaces_outline,
                                  size: 16,
                                  color: selected ? Colors.white : const Color(0xFF555555),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  opt,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: selected ? Colors.white : const Color(0xFF555555),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Price + Seats (side by side) ─────────────
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Prix par heure (DT)'),
                            const SizedBox(height: 8),
                            _field(
                              controller: _priceCtrl,
                              hint: 'Ex: 20',
                              icon: Icons.attach_money,
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Champ requis.';
                                }
                                if (double.tryParse(v.trim()) == null) {
                                  return 'Nombre invalide.';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Places disponibles'),
                            const SizedBox(height: 8),
                            _field(
                              controller: _seatsCtrl,
                              hint: 'Ex: 30',
                              icon: Icons.event_seat_outlined,
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Champ requis.';
                                }
                                if (int.tryParse(v.trim()) == null) {
                                  return 'Entier requis.';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Photo section ─────────────────────────────
                  _label('Galerie photos'),
                  const SizedBox(height: 10),

                  // Upload zone — uses an ElevatedButton so the browser
                  // recognises it as a trusted user-gesture for file access.
                  ElevatedButton(
                    onPressed: _pickPhotos,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _greenLight,
                      foregroundColor: _green,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                            color: _green.withValues(alpha: 0.4)),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      minimumSize: const Size(double.infinity, 0),
                    ),
                    child: Column(
                      children: const [
                        Icon(Icons.cloud_upload_outlined,
                            color: _green, size: 32),
                        SizedBox(height: 8),
                        Text(
                          'Cliquez pour ajouter des photos',
                          style: TextStyle(
                              color: _green, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'JPG, PNG, WEBP — plusieurs fichiers acceptés',
                          style: TextStyle(
                              color: Color(0xFF777777), fontSize: 12),
                        ),
                      ],
                    ),
                  ),

                  // Previews grid
                  if (_photos.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: List.generate(_photos.length, (i) {
                        return Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.memory(
                                _photos[i].bytes,
                                width: 90,
                                height: 90,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () => _removePhoto(i),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: const EdgeInsets.all(3),
                                  child: const Icon(Icons.close,
                                      color: Colors.white, size: 14),
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_photos.length} photo(s) sélectionnée(s)',
                      style: const TextStyle(
                          color: Color(0xFF777777), fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 28),

                  // ── Action buttons ────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed:
                            _isSaving ? null : () => Navigator.pop(context),
                        child: const Text('Annuler',
                            style: TextStyle(color: Colors.grey)),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _isSaving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 28, vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white),
                              )
                            : const Text(
                                'Créer l\'espace',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Small helpers ──────────────────────────────────────────────

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      );

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 14),
        prefixIcon: Icon(icon, size: 18, color: const Color(0xFF888888)),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: Color(0xFF43A047), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: Colors.redAccent, width: 1.2),
        ),
      ),
    );
  }
}
