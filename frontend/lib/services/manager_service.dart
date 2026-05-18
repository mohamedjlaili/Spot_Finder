import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// ─────────────────────────────────────────────────────────────────
//  Data Models
// ─────────────────────────────────────────────────────────────────

class BatimentImage {
  final int id;
  final String url;
  final String name;

  const BatimentImage({required this.id, required this.url, required this.name});

  factory BatimentImage.fromJson(Map<String, dynamic> j) => BatimentImage(
        id: j['id'] as int,
        url: j['url'] as String? ?? '',
        name: j['name'] as String? ?? '',
      );

  /// Full URL — Strapi returns relative paths like /uploads/foo.jpg
  String fullUrl(String baseUrl) {
    final u = url;
    if (u.startsWith('http')) return u;
    return '$baseUrl$u';
  }
}

class BatimentSalle {
  final int id;
  final String nom;
  final int capacite;
  final String etat;

  const BatimentSalle({
    required this.id,
    required this.nom,
    required this.capacite,
    required this.etat,
  });

  factory BatimentSalle.fromJson(Map<String, dynamic> j) => BatimentSalle(
        id: j['id'] as int,
        nom: j['nom'] as String? ?? '',
        capacite: j['capacite'] as int? ?? 0,
        etat: j['etat'] as String? ?? 'disponible',
      );
}

class Batiment {
  final int id;
  final String nom;
  final String adresse;
  final String description;
  final double? latitude;
  final double? longitude;
  final List<BatimentImage> images;
  final List<BatimentSalle> salles;

  const Batiment({
    required this.id,
    required this.nom,
    required this.adresse,
    required this.description,
    this.latitude,
    this.longitude,
    required this.images,
    required this.salles,
  });

  factory Batiment.fromJson(Map<String, dynamic> j) => Batiment(
        id: j['id'] as int,
        nom: j['nom'] as String? ?? '',
        adresse: j['adresse'] as String? ?? '',
        description: j['description'] as String? ?? '',
        latitude: (j['latitude'] as num?)?.toDouble(),
        longitude: (j['longitude'] as num?)?.toDouble(),
        images: (j['images'] as List<dynamic>? ?? [])
            .map((e) => BatimentImage.fromJson(e as Map<String, dynamic>))
            .toList(),
        salles: (j['salles'] as List<dynamic>? ?? [])
            .map((e) => BatimentSalle.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ManagerStats {
  final int batimentCount;
  final int totalRooms;
  final int maxCapacity;
  final int todayReservations;
  final int currentOccupancy;
  final int totalReservations;
  final int confirmed;
  final int pending;
  final int cancelled;
  final int confirmedRate;
  final int pendingRate;
  final int cancelledRate;

  const ManagerStats({
    required this.batimentCount,
    required this.totalRooms,
    required this.maxCapacity,
    required this.todayReservations,
    required this.currentOccupancy,
    required this.totalReservations,
    required this.confirmed,
    required this.pending,
    required this.cancelled,
    required this.confirmedRate,
    required this.pendingRate,
    required this.cancelledRate,
  });

  factory ManagerStats.fromJson(Map<String, dynamic> j) => ManagerStats(
        batimentCount: j['batimentCount'] as int? ?? 0,
        totalRooms: j['totalRooms'] as int? ?? 0,
        maxCapacity: j['maxCapacity'] as int? ?? 0,
        todayReservations: j['todayReservations'] as int? ?? 0,
        currentOccupancy: j['currentOccupancy'] as int? ?? 0,
        totalReservations: j['totalReservations'] as int? ?? 0,
        confirmed: j['confirmed'] as int? ?? 0,
        pending: j['pending'] as int? ?? 0,
        cancelled: j['cancelled'] as int? ?? 0,
        confirmedRate: j['confirmedRate'] as int? ?? 0,
        pendingRate: j['pendingRate'] as int? ?? 0,
        cancelledRate: j['cancelledRate'] as int? ?? 0,
      );

  static const ManagerStats empty = ManagerStats(
    batimentCount: 0,
    totalRooms: 0,
    maxCapacity: 0,
    todayReservations: 0,
    currentOccupancy: 0,
    totalReservations: 0,
    confirmed: 0,
    pending: 0,
    cancelled: 0,
    confirmedRate: 0,
    pendingRate: 0,
    cancelledRate: 0,
  );

  /// Occupancy ratio clamped to [0, 1]
  double get occupancyRatio {
    if (maxCapacity == 0) return 0;
    return (currentOccupancy / maxCapacity).clamp(0.0, 1.0);
  }
}

class ManagerReservation {
  final int id;
  final String userName;
  final String userEmail;
  final String space;
  final String batiment;
  final String date;
  final String time;
  final String status;
  final String rawStatus;
  final String commentaire;

  const ManagerReservation({
    required this.id,
    required this.userName,
    required this.userEmail,
    required this.space,
    required this.batiment,
    required this.date,
    required this.time,
    required this.status,
    required this.rawStatus,
    required this.commentaire,
  });

  factory ManagerReservation.fromJson(Map<String, dynamic> j) =>
      ManagerReservation(
        id: j['id'] as int,
        userName: j['userName'] as String? ?? '',
        userEmail: j['userEmail'] as String? ?? '',
        space: j['space'] as String? ?? '',
        batiment: j['batiment'] as String? ?? '',
        date: j['date'] as String? ?? '',
        time: j['time'] as String? ?? '',
        status: j['status'] as String? ?? '',
        rawStatus: j['rawStatus'] as String? ?? '',
        commentaire: j['commentaire'] as String? ?? '',
      );
}

// ─────────────────────────────────────────────────────────────────
//  Result Wrapper — mirrors AdminResult<T>
// ─────────────────────────────────────────────────────────────────

class ManagerResult<T> {
  final bool success;
  final T? data;
  final String? errorMessage;

  const ManagerResult._({required this.success, this.data, this.errorMessage});

  factory ManagerResult.success(T data) =>
      ManagerResult._(success: true, data: data);

  factory ManagerResult.failure(String message) =>
      ManagerResult._(success: false, errorMessage: message);
}

// ─────────────────────────────────────────────────────────────────
//  ManagerService
// ─────────────────────────────────────────────────────────────────

class ManagerService {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const String _jwtKey = 'jwt_token';

  static String get _baseUrl {
    if (kIsWeb) return 'http://localhost:1337';
    return 'http://10.0.2.2:1337';
  }

  // ── Authenticated headers ────────────────────────────────────────
  static Future<Map<String, String>> _headers() async {
    final jwt = await _secureStorage.read(key: _jwtKey);
    return {
      'Content-Type': 'application/json',
      if (jwt != null) 'Authorization': 'Bearer $jwt',
    };
  }

  static Future<String?> _jwt() => _secureStorage.read(key: _jwtKey);

  // ── Parse Strapi error ───────────────────────────────────────────
  static String _parseError(http.Response response) {
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final error = body['error'];
      if (error is Map) {
        return error['message'] as String? ??
            'Erreur serveur (${response.statusCode})';
      }
    } catch (_) {}
    return 'Erreur serveur (${response.statusCode})';
  }

  // ─────────────────────────────────────────────────────────────────
  //  Stats
  // ─────────────────────────────────────────────────────────────────

  static Future<ManagerResult<ManagerStats>> fetchStats() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/api/manager-dashboard/stats'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return ManagerResult.success(ManagerStats.fromJson(data));
      }
      return ManagerResult.failure(_parseError(response));
    } on Exception catch (e) {
      return ManagerResult.failure('Erreur réseau: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────
  //  Batiment
  // ─────────────────────────────────────────────────────────────────

  static Future<ManagerResult<List<Batiment>>> fetchBatiment() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/api/manager-dashboard/batiment'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        return ManagerResult.success(
          list
              .map((e) => Batiment.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      }
      return ManagerResult.failure(_parseError(response));
    } on Exception catch (e) {
      return ManagerResult.failure('Erreur réseau: $e');
    }
  }

  static Future<ManagerResult<Batiment>> createBatiment({
    required String nom,
    required String adresse,
    required String description,
    String label = '',
    double? latitude,
    double? longitude,
    List<({String name, List<int> bytes})> photos = const [],
  }) async {
    try {
      // Step 1: Create the building record via JSON POST.
      final response = await http
          .post(
            Uri.parse('$_baseUrl/api/manager-dashboard/batiment'),
            headers: await _headers(),
            body: jsonEncode({
              'nom': nom,
              'adresse': adresse,
              'description': description,
              if (label.isNotEmpty) 'label': label,
              if (latitude  != null) 'latitude':  latitude,
              if (longitude != null) 'longitude': longitude,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        return ManagerResult.failure(_parseError(response));
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      Batiment batiment = Batiment.fromJson(data);

      // Step 2: Upload each photo using the proven /api/upload endpoint.
      if (photos.isNotEmpty) {
        final uploadedImages = <BatimentImage>[];
        for (final photo in photos) {
          final imgResult = await uploadBatimentImageBytes(
            batimentId: batiment.id,
            bytes: photo.bytes,
            fileName: photo.name,
          );
          if (imgResult.success) {
            uploadedImages.add(imgResult.data!);
          }
        }
        // Rebuild the model with uploaded images attached.
        batiment = Batiment(
          id:          batiment.id,
          nom:         batiment.nom,
          adresse:     batiment.adresse,
          description: batiment.description,
          latitude:    batiment.latitude,
          longitude:   batiment.longitude,
          images:      uploadedImages,
          salles:      batiment.salles,
        );
      }

      return ManagerResult.success(batiment);
    } on Exception catch (e) {
      return ManagerResult.failure('Erreur réseau: $e');
    }
  }


  static Future<ManagerResult<Batiment>> updateBatiment({
    required int id,
    required String nom,
    required String adresse,
    required String description,
  }) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_baseUrl/api/manager-dashboard/batiment/$id'),
            headers: await _headers(),
            body: jsonEncode({
              'nom': nom,
              'adresse': adresse,
              'description': description,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return ManagerResult.success(Batiment.fromJson(data));
      }
      return ManagerResult.failure(_parseError(response));
    } on Exception catch (e) {
      return ManagerResult.failure('Erreur réseau: $e');
    }
  }

  /// Upload an image file to Strapi's media library and link it to a batiment.
  /// Uses multipart/form-data — works on mobile (File) and web (bytes).
  static Future<ManagerResult<BatimentImage>> uploadBatimentImage({
    required int batimentId,
    required String filePath,
    required String fileName,
  }) async {
    try {
      final jwt = await _jwt();
      final uri = Uri.parse('$_baseUrl/api/upload');
      final request = http.MultipartRequest('POST', uri);
      if (jwt != null) request.headers['Authorization'] = 'Bearer $jwt';

      request.files.add(await http.MultipartFile.fromPath(
        'files',
        filePath,
        filename: fileName,
        contentType: MediaType('image', fileName.split('.').last),
      ));
      // Link to batiment
      request.fields['refId'] = batimentId.toString();
      request.fields['ref'] = 'api::batiment.batiment';
      request.fields['field'] = 'images';

      final streamed = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        if (list.isEmpty) {
          return ManagerResult.failure('Upload réussi mais aucun fichier retourné.');
        }
        final img = list.first as Map<String, dynamic>;
        return ManagerResult.success(BatimentImage(
          id: img['id'] as int,
          url: img['url'] as String? ?? '',
          name: img['name'] as String? ?? fileName,
        ));
      }
      return ManagerResult.failure(_parseError(response));
    } on Exception catch (e) {
      return ManagerResult.failure('Erreur upload: $e');
    }
  }

  /// Upload image from bytes (for web / image_picker web)
  static Future<ManagerResult<BatimentImage>> uploadBatimentImageBytes({
    required int batimentId,
    required List<int> bytes,
    required String fileName,
  }) async {
    try {
      final jwt = await _jwt();
      final uri = Uri.parse('$_baseUrl/api/upload');
      final request = http.MultipartRequest('POST', uri);
      if (jwt != null) request.headers['Authorization'] = 'Bearer $jwt';

      request.files.add(http.MultipartFile.fromBytes(
        'files',
        bytes,
        filename: fileName,
        contentType: MediaType('image', fileName.split('.').last),
      ));
      request.fields['refId'] = batimentId.toString();
      request.fields['ref'] = 'api::batiment.batiment';
      request.fields['field'] = 'images';

      final streamed = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        if (list.isEmpty) {
          return ManagerResult.failure('Upload réussi mais aucun fichier retourné.');
        }
        final img = list.first as Map<String, dynamic>;
        return ManagerResult.success(BatimentImage(
          id: img['id'] as int,
          url: img['url'] as String? ?? '',
          name: img['name'] as String? ?? fileName,
        ));
      }
      return ManagerResult.failure(_parseError(response));
    } on Exception catch (e) {
      return ManagerResult.failure('Erreur upload: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────
  //  Salles (rooms inside a batiment)
  // ─────────────────────────────────────────────────────────────────

  /// Create a new salle inside [batimentId] with optional photos.
  static Future<ManagerResult<BatimentSalle>> createSalle({
    required int batimentId,
    required String nom,
    required int capacite,
    String equipements = 'WiFi',
    double prix = 0,
    String label = '',
    List<({String name, List<int> bytes})> photos = const [],
  }) async {
    try {
      final jwt = await _jwt();
      final uri = Uri.parse(
          '$_baseUrl/api/manager-dashboard/batiment/$batimentId/salles');

      final request = http.MultipartRequest('POST', uri);
      if (jwt != null) request.headers['Authorization'] = 'Bearer $jwt';

      request.fields['nom']         = nom;
      request.fields['capacite']    = capacite.toString();
      request.fields['equipements'] = equipements;
      request.fields['prix']        = prix.toString();
      if (label.isNotEmpty) request.fields['label'] = label;

      for (final photo in photos) {
        request.files.add(http.MultipartFile.fromBytes(
          'files',
          photo.bytes,
          filename: photo.name,
        ));
      }

      final streamed =
          await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return ManagerResult.success(BatimentSalle.fromJson(data));
      }
      return ManagerResult.failure(_parseError(response));
    } on Exception catch (e) {
      return ManagerResult.failure('Erreur réseau: $e');
    }
  }

  /// Delete a salle by id (ownership is verified server-side).
  static Future<ManagerResult<bool>> deleteSalle(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$_baseUrl/api/manager-dashboard/salles/$id'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) return ManagerResult.success(true);
      return ManagerResult.failure(_parseError(response));
    } on Exception catch (e) {
      return ManagerResult.failure('Erreur réseau: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────
  //  Reservations
  // ─────────────────────────────────────────────────────────────────

  static Future<ManagerResult<List<ManagerReservation>>>
      fetchReservations() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/api/manager-dashboard/reservations'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        return ManagerResult.success(
          list
              .map((e) =>
                  ManagerReservation.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      }
      return ManagerResult.failure(_parseError(response));
    } on Exception catch (e) {
      return ManagerResult.failure('Erreur réseau: $e');
    }
  }
}
