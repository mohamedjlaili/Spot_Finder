import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:flutter_application_1/services/manager_service.dart';

class ManagerBatimentContent extends StatefulWidget {
  const ManagerBatimentContent({Key? key}) : super(key: key);

  @override
  State<ManagerBatimentContent> createState() => _ManagerBatimentContentState();
}

class _ManagerBatimentContentState extends State<ManagerBatimentContent> {
  Batiment? _batiment;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isUploading = false;
  String? _error;

  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomCtrl;
  late TextEditingController _adresseCtrl;
  late TextEditingController _descCtrl;

  static const Color _accent   = Color(0xFF43A047);
  static const Color _accentBg = Color(0xFFE8F5E9);
  static const Color _textDark = Color(0xFF1A1A2E);
  static const Color _textGray = Color(0xFF555555);

  String get _baseUrl => kIsWeb ? 'http://localhost:1337' : 'http://10.0.2.2:1337';

  @override
  void initState() {
    super.initState();
    _nomCtrl     = TextEditingController();
    _adresseCtrl = TextEditingController();
    _descCtrl    = TextEditingController();
    _loadBatiment();
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _adresseCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadBatiment() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final result = await ManagerService.fetchBatiment();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result.success && result.data!.isNotEmpty) {
        _batiment = result.data!.first;
        _nomCtrl.text     = _batiment!.nom;
        _adresseCtrl.text = _batiment!.adresse;
        _descCtrl.text    = _batiment!.description;
      } else if (!result.success) {
        _error = result.errorMessage;
      }
    });
  }

  Future<void> _saveBatiment() async {
    if (_batiment == null) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final result = await ManagerService.updateBatiment(
      id:          _batiment!.id,
      nom:         _nomCtrl.text.trim(),
      adresse:     _adresseCtrl.text.trim(),
      description: _descCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.success
            ? 'Building updated successfully ✓'
            : result.errorMessage ?? 'An error occurred.'),
        backgroundColor: result.success ? _accent : Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
      ),
    );

    if (result.success) {
      setState(() => _batiment = result.data!);
    }
  }

  Future<void> _pickAndUploadImage() async {
    if (_batiment == null) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() => _isUploading = true);

    ManagerResult<BatimentImage> result;

    if (kIsWeb) {
      final bytes = await picked.readAsBytes();
      result = await ManagerService.uploadBatimentImageBytes(
        batimentId: _batiment!.id,
        bytes: bytes,
        fileName: picked.name,
      );
    } else {
      result = await ManagerService.uploadBatimentImage(
        batimentId: _batiment!.id,
        filePath:   picked.path,
        fileName:   picked.name,
      );
    }

    if (!mounted) return;
    setState(() => _isUploading = false);

    if (result.success) {
      setState(() {
        _batiment = Batiment(
          id:          _batiment!.id,
          nom:         _batiment!.nom,
          adresse:     _batiment!.adresse,
          description: _batiment!.description,
          images: [..._batiment!.images, result.data!],
          salles:      _batiment!.salles,
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Image uploaded successfully ✓'),
          backgroundColor: _accent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.errorMessage ?? 'Upload failed.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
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
            const Icon(Icons.error_outline, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(_error!,
                style: const TextStyle(color: _textGray),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadBatiment,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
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

    if (_batiment == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.apartment_outlined,
                size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No building assigned to your account.',
              style: TextStyle(color: _textGray, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'You don\'t have a building yet.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showCreateBatimentDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add a building'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      );
    }

    final isDesktop = MediaQuery.of(context).size.width > 800;

    return RefreshIndicator(
      color: _accent,
      onRefresh: _loadBatiment,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: _editFormCard()),
                  const SizedBox(width: 24),
                  Expanded(flex: 1, child: Column(children: [
                    _imagesCard(),
                    const SizedBox(height: 20),
                    _sallesCard(),
                  ])),
                ],
              )
            : Column(children: [
                _editFormCard(),
                const SizedBox(height: 20),
                _imagesCard(),
                const SizedBox(height: 20),
                _sallesCard(),
              ]),
      ),
    );
  }


  void _showCreateBatimentDialog() {
    final nomCtrl     = TextEditingController();
    final adresseCtrl = TextEditingController();
    final descCtrl    = TextEditingController();
    final latCtrl     = TextEditingController();
    final lngCtrl     = TextEditingController();
    bool isSaving = false;
    String? selectedLabel;
    const labelOptions = ['Quiet Study', 'Meeting Room', 'Coworking'];
    List<({String name, List<int> bytes, String previewUrl})> photos = [];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: _accentBg, borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.apartment_outlined, color: _accent, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('Add a building',
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16, color: _textDark)),
          ]),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Basic info ────────────────────────────────────
                  TextField(
                    controller: nomCtrl,
                    style: const TextStyle(color: Colors.black),
                    decoration: _inputDeco(
                        hint: 'Name (e.g. Building Alpha)',
                        icon: Icons.business_outlined),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: adresseCtrl,
                    style: const TextStyle(color: Colors.black),
                    decoration: _inputDeco(
                        hint: 'Address', icon: Icons.location_on_outlined),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    style: const TextStyle(color: Colors.black),
                    decoration: _inputDeco(
                        hint: 'Description', icon: Icons.description_outlined),
                  ),
                  const SizedBox(height: 16),

                  // ── Map coordinates ───────────────────────────────
                  const Text('Map coordinates',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _textGray)),
                  const SizedBox(height: 4),
                  const Text(
                    'Enter the exact GPS coordinates so the building appears on the map.',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(
                      child: TextField(
                        controller: latCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true, signed: true),
                        style: const TextStyle(color: Colors.black),
                        decoration: _inputDeco(
                            hint: 'Latitude (e.g. 36.8189)',
                            icon: Icons.my_location_outlined),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: lngCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true, signed: true),
                        style: const TextStyle(color: Colors.black),
                        decoration: _inputDeco(
                            hint: 'Longitude (e.g. 10.1658)',
                            icon: Icons.explore_outlined),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),

                  // ── Space type ────────────────────────────────────
                  const Text('Space type',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _textGray)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: labelOptions.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final opt = labelOptions[i];
                        final isSelected = selectedLabel == opt;
                        return GestureDetector(
                          onTap: () => setDialogState(() => selectedLabel = opt),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? _accent
                                  : const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: isSelected
                                    ? _accent
                                    : Colors.grey.shade300,
                                width: isSelected ? 1.5 : 1,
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
                                  size: 15,
                                  color:
                                      isSelected ? Colors.white : _textGray,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  opt,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.white
                                        : _textGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Building photos ───────────────────────────────
                  const Text('Building photos',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _textGray)),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () async {
                      final picker = ImagePicker();
                      final picked = await picker.pickMultiImage(
                        imageQuality: 85,
                        maxWidth: 1920,
                        maxHeight: 1080,
                      );
                      if (picked.isEmpty) return;
                      final newPhotos = await Future.wait(
                        picked.map((xf) async {
                          final bytes = await xf.readAsBytes();
                          return (
                            name: xf.name,
                            bytes: bytes.toList(),
                            previewUrl: Uri.dataFromBytes(
                              bytes,
                              mimeType: 'image/jpeg',
                            ).toString(),
                          );
                        }),
                      );
                      setDialogState(
                          () => photos = [...photos, ...newPhotos]);
                    },
                    child: Container(
                      height: 80,
                      decoration: BoxDecoration(
                        color: _accentBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: _accent.withValues(alpha: 0.4), width: 1.5),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined,
                                color: _accent, size: 28),
                            SizedBox(height: 4),
                            Text('Click to add photos',
                                style: TextStyle(
                                    color: _accent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (photos.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 72,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: photos.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 8),
                        itemBuilder: (_, i) => Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                photos[i].previewUrl,
                                width: 72,
                                height: 72,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 2,
                              right: 2,
                              child: GestureDetector(
                                onTap: () => setDialogState(() {
                                  final list = [...photos];
                                  list.removeAt(i);
                                  photos = list;
                                }),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close,
                                      color: Colors.white, size: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Text('${photos.length} photo(s) selected',
                        style: const TextStyle(
                            color: _textGray, fontSize: 11)),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child:
                  const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                      if (nomCtrl.text.trim().isEmpty ||
                          adresseCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Name and address are required.'),
                            backgroundColor: Colors.orange,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      if (selectedLabel == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text('Please select a label for the space.'),
                            backgroundColor: Colors.orange,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }

                      // Parse coordinates
                      final lat = double.tryParse(latCtrl.text.trim());
                      final lng = double.tryParse(lngCtrl.text.trim());
                      if (latCtrl.text.trim().isNotEmpty && lat == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Invalid latitude. Use decimal format (e.g. 36.8189).'),
                            backgroundColor: Colors.orange,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      if (lngCtrl.text.trim().isNotEmpty && lng == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Invalid longitude. Use decimal format (e.g. 10.1658).'),
                            backgroundColor: Colors.orange,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }

                      setDialogState(() => isSaving = true);
                      final result = await ManagerService.createBatiment(
                        nom: nomCtrl.text.trim(),
                        adresse: adresseCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        label: selectedLabel!,
                        latitude: lat,
                        longitude: lng,
                        photos: photos
                            .map((p) => (name: p.name, bytes: p.bytes))
                            .toList(),
                      );
                      if (!mounted) return;
                      Navigator.pop(ctx);

                      if (result.success) {
                        setState(() {
                          _batiment = result.data!;
                          _nomCtrl.text     = _batiment!.nom;
                          _adresseCtrl.text = _batiment!.adresse;
                          _descCtrl.text    = _batiment!.description;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Building added successfully ✓'),
                            backgroundColor: _accent,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                result.errorMessage ?? 'Error during addition.'),
                            backgroundColor: Colors.redAccent,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  // ── Edit form card ───────────────────────────────────────────────
  Widget _editFormCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _accentBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.apartment_outlined,
                    color: _accent, size: 22),
              ),
              const SizedBox(width: 12),
              const Text(
                'Building information',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: _textDark),
              ),
            ]),
            const SizedBox(height: 28),

            // Nom
            _label('Building name'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nomCtrl,
              style: const TextStyle(color: Colors.black),
              decoration: _inputDeco(
                  hint: 'E.g.: Building Alpha',
                  icon: Icons.business_outlined),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required.' : null,
            ),
            const SizedBox(height: 20),

            // Adresse
            _label('Address'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _adresseCtrl,
              style: const TextStyle(color: Colors.black),
              decoration: _inputDeco(
                  hint: 'E.g.: 12 Peace Street, Paris',
                  icon: Icons.location_on_outlined),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Address is required.'
                  : null,
            ),
            const SizedBox(height: 20),

            // Description
            _label('Description'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              style: const TextStyle(color: Colors.black),
              decoration: _inputDeco(
                hint: 'Describe your building (amenities, access, etc.)',
                icon: Icons.description_outlined,
              ).copyWith(alignLabelWithHint: true),
            ),
            const SizedBox(height: 28),

            // Save button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveBatiment,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isSaving ? 'Saving...' : 'Save'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  textStyle: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Images card ──────────────────────────────────────────────────
  Widget _imagesCard() {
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
                'Building photos',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _textDark),
              ),
              TextButton.icon(
                onPressed: _isUploading ? null : _pickAndUploadImage,
                icon: _isUploading
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: _accent),
                      )
                    : const Icon(Icons.add_photo_alternate_outlined,
                        color: _accent, size: 18),
                label: Text(
                  _isUploading ? 'Upload...' : 'Add',
                  style: const TextStyle(color: _accent, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_batiment!.images.isEmpty)
            GestureDetector(
              onTap: _isUploading ? null : _pickAndUploadImage,
              child: Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: Colors.grey.shade200, style: BorderStyle.solid),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate_outlined,
                        size: 36, color: Colors.grey.shade400),
                    const SizedBox(height: 8),
                    Text('Tap to add a photo',
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 13)),
                  ],
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 16 / 9,
              ),
              itemCount: _batiment!.images.length,
              itemBuilder: (_, i) {
                final img = _batiment!.images[i];
                final url = img.fullUrl(_baseUrl);
                return ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade100,
                      child: const Icon(Icons.broken_image_outlined,
                          color: Colors.grey),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // ── Salles card ──────────────────────────────────────────────────
  Widget _sallesCard() {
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
          // ── Header with Ajouter button ──────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Rooms in this building',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _textDark),
              ),
              TextButton.icon(
                onPressed: _batiment == null
                    ? null
                    : () => _showAddSalleDialog(_batiment!.id),
                icon: const Icon(Icons.add, color: _accent, size: 18),
                label: const Text(
                  'Add',
                  style: TextStyle(color: _accent, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_batiment!.salles.isEmpty)
            const Text('No room assigned.',
                style: TextStyle(color: _textGray))
          else
            ..._batiment!.salles.map((s) {
              final isAvail = s.etat == 'disponible';
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: _accentBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.meeting_room_outlined,
                        color: _accent, size: 16),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.nom,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: _textDark,
                                fontSize: 13),
                            overflow: TextOverflow.ellipsis),
                        Text('Capacity: ${s.capacite} seats',
                            style: const TextStyle(
                                color: _textGray, fontSize: 11)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isAvail
                          ? _accentBg
                          : const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isAvail ? 'Available' : 'Occupied',
                      style: TextStyle(
                        color: isAvail
                            ? _accent
                            : const Color(0xFFFF9800),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Delete icon
                  GestureDetector(
                    onTap: () => _confirmDeleteSalle(s),
                    child: const Icon(Icons.delete_outline,
                        color: Colors.redAccent, size: 18),
                  ),
                ]),
              );
            }).toList(),
        ],
      ),
    );
  }

  // ── Add Salle dialog ─────────────────────────────────────────────
  void _showAddSalleDialog(int batimentId) {
    final nomCtrl      = TextEditingController();
    final capaciteCtrl = TextEditingController();
    final equipeCtrl   = TextEditingController(text: 'WiFi');
    final prixCtrl     = TextEditingController(text: '0');
    bool isSaving      = false;
    String? selectedLabel;
    const labelOptions = ['Quiet Study', 'Meeting Room', 'Coworking'];
    List<({String name, List<int> bytes, String previewUrl})> photos = [];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: _accentBg,
                  borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.meeting_room_outlined,
                  color: _accent, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('Add a room',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: _textDark)),
          ]),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nomCtrl,
                    style: const TextStyle(color: Colors.black),
                    decoration: _inputDeco(
                        hint: 'Name (e.g. Room A)', icon: Icons.title),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: capaciteCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.black),
                    decoration: _inputDeco(
                        hint: 'Capacity (seats)',
                        icon: Icons.event_seat_outlined),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: equipeCtrl,
                    style: const TextStyle(color: Colors.black),
                    decoration: _inputDeco(
                        hint: 'Amenities (e.g. WiFi, AC)',
                        icon: Icons.devices_outlined),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: prixCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    style: const TextStyle(color: Colors.black),
                    decoration: _inputDeco(
                        hint: 'Price / hour (DT)',
                        icon: Icons.attach_money),
                  ),
                  const SizedBox(height: 16),

                  // ── Label picker ─────────────────────────────────
                  const Text('Space type',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _textGray)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: labelOptions.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final opt = labelOptions[i];
                        final isSelected = selectedLabel == opt;
                        return GestureDetector(
                          onTap: () => setDlg(() => selectedLabel = opt),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? _accent : const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: isSelected ? _accent : Colors.grey.shade300,
                                width: isSelected ? 1.5 : 1,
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
                                  size: 15,
                                  color: isSelected ? Colors.white : _textGray,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  opt,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? Colors.white : _textGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Photo picker ────────────────────────────────
                  const Text('Room photos',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _textGray)),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () async {
                      final picker = ImagePicker();
                      final picked = await picker.pickMultiImage(
                        imageQuality: 85,
                        maxWidth: 1920,
                        maxHeight: 1080,
                      );
                      if (picked.isEmpty) return;
                      final newPhotos = await Future.wait(
                        picked.map((xf) async {
                          final bytes = await xf.readAsBytes();
                          return (
                            name: xf.name,
                            bytes: bytes.toList(),
                            previewUrl: Uri.dataFromBytes(
                              bytes,
                              mimeType: 'image/jpeg',
                            ).toString(),
                          );
                        }),
                      );
                      setDlg(() => photos = [...photos, ...newPhotos]);
                    },
                    child: Container(
                      height: 80,
                      decoration: BoxDecoration(
                        color: _accentBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: _accent.withValues(alpha: 0.4), width: 1.5),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined,
                                color: _accent, size: 28),
                            SizedBox(height: 4),
                            Text('Click to add photos',
                                style: TextStyle(
                                    color: _accent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (photos.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 72,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: photos.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 8),
                        itemBuilder: (_, i) => Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                photos[i].previewUrl,
                                width: 72,
                                height: 72,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 2,
                              right: 2,
                              child: GestureDetector(
                                onTap: () => setDlg(() {
                                  final list = [...photos];
                                  list.removeAt(i);
                                  photos = list;
                                }),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close,
                                      color: Colors.white, size: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Text('${photos.length} photo(s) selected',
                        style: const TextStyle(
                            color: _textGray, fontSize: 11)),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                      if (nomCtrl.text.trim().isEmpty ||
                          capaciteCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Name and capacity are required.'),
                            backgroundColor: Colors.orange,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      setDlg(() => isSaving = true);

                      final result = await ManagerService.createSalle(
                        batimentId: batimentId,
                        nom: nomCtrl.text.trim(),
                        capacite:
                            int.tryParse(capaciteCtrl.text.trim()) ?? 0,
                        equipements: equipeCtrl.text.trim().isEmpty
                            ? 'WiFi'
                            : equipeCtrl.text.trim(),
                        prix:
                            double.tryParse(prixCtrl.text.trim()) ?? 0,
                        label: selectedLabel ?? '',
                        photos: photos
                            .map((p) => (name: p.name, bytes: p.bytes))
                            .toList(),
                      );

                      if (!mounted) return;
                      Navigator.pop(ctx);

                      if (result.success) {
                        setState(() {
                          _batiment = Batiment(
                            id:          _batiment!.id,
                            nom:         _batiment!.nom,
                            adresse:     _batiment!.adresse,
                            description: _batiment!.description,
                            images:      _batiment!.images,
                            salles: [
                              ..._batiment!.salles,
                              result.data!,
                            ],
                          );
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Room "${result.data!.nom}" added ✓'),
                            backgroundColor: _accent,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(result.errorMessage ??
                                'Error during addition.'),
                            backgroundColor: Colors.redAccent,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  // ── Confirm-delete salle ─────────────────────────────────────────
  Future<void> _confirmDeleteSalle(BatimentSalle salle) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Delete room',
            style:
                TextStyle(fontWeight: FontWeight.bold, color: _textDark)),
        content:
            Text('Are you sure you want to delete "${salle.nom}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final result = await ManagerService.deleteSalle(salle.id);
    if (!mounted) return;

    if (result.success) {
      setState(() {
        _batiment = Batiment(
          id:          _batiment!.id,
          nom:         _batiment!.nom,
          adresse:     _batiment!.adresse,
          description: _batiment!.description,
          images:      _batiment!.images,
          salles: _batiment!.salles.where((s) => s.id != salle.id).toList(),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${salle.nom}" deleted.'),
          backgroundColor: _accent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              result.errorMessage ?? 'Error during deletion.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ── Helpers ──────────────────────────────────────────────────────
  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: _textGray),
      );

  InputDecoration _inputDeco(
      {required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.grey.shade500, size: 20),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }
}
