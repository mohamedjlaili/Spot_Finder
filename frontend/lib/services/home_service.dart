import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

// ─────────────────────────────────────────────────────────────────
//  Model
// ─────────────────────────────────────────────────────────────────

class HomeSpace {
  final int id;
  final String name;
  final String type;
  final String location;
  final String batimentName;
  final double? latitude;
  final double? longitude;
  final int capacity;
  final int seatsLeft;
  final String status;
  final double prix;
  final List<String> images;
  final String managerName;
  final String managerPhone;
  final List<String> tags;

  const HomeSpace({
    required this.id,
    required this.name,
    required this.type,
    required this.location,
    required this.batimentName,
    this.latitude,
    this.longitude,
    required this.capacity,
    required this.seatsLeft,
    required this.status,
    required this.prix,
    required this.images,
    required this.managerName,
    required this.managerPhone,
    required this.tags,
  });

  bool get isAvailable => status.toLowerCase().contains('disponible');

  String get priceLabel =>
      prix > 0 ? '${prix.toStringAsFixed(0)} DT/hr' : 'Gratuit';

  String get seatsLabel =>
      seatsLeft == 1 ? '1 place restante' : '$seatsLeft places';

  factory HomeSpace.fromJson(Map<String, dynamic> j) => HomeSpace(
        id: j['id'] as int,
        name: j['name'] as String? ?? '',
        type: j['type'] as String? ?? '',
        location: j['location'] as String? ?? '',
        batimentName: j['batimentName'] as String? ?? '',
        latitude: (j['latitude'] as num?)?.toDouble(),
        longitude: (j['longitude'] as num?)?.toDouble(),
        capacity: j['capacity'] as int? ?? 0,
        seatsLeft: j['seatsLeft'] as int? ?? 0,
        status: j['status'] as String? ?? 'disponible',
        prix: (j['prix'] as num?)?.toDouble() ?? 0.0,
        images: (j['images'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
        managerName: j['managerName'] as String? ?? '',
        managerPhone: j['managerPhone'] as String? ?? '',
        tags: (j['tags'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
      );
}

// ─────────────────────────────────────────────────────────────────
//  Result wrapper
// ─────────────────────────────────────────────────────────────────

class HomeResult<T> {
  final bool success;
  final T? data;
  final String? errorMessage;

  const HomeResult._({required this.success, this.data, this.errorMessage});

  factory HomeResult.success(T data) =>
      HomeResult._(success: true, data: data);
  factory HomeResult.failure(String message) =>
      HomeResult._(success: false, errorMessage: message);
}

// ─────────────────────────────────────────────────────────────────
//  HomeService — no auth required (public endpoint)
// ─────────────────────────────────────────────────────────────────

class HomeService {
  static String get _baseUrl {
    if (kIsWeb) return 'http://localhost:1337';
    return 'http://10.0.2.2:1337';
  }

  /// Fetch all spaces from the public /api/home/spaces endpoint.
  /// No JWT is needed — this mirrors the public-facing home screen.
  static Future<HomeResult<List<HomeSpace>>> fetchSpaces() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/api/home/spaces'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        final spaces = list
            .map((e) => HomeSpace.fromJson(e as Map<String, dynamic>))
            .toList();
        return HomeResult.success(spaces);
      }

      // Parse Strapi error body
      try {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final error = body['error'];
        final msg = error is Map
            ? (error['message'] as String? ??
                'Erreur serveur (${response.statusCode})')
            : 'Erreur serveur (${response.statusCode})';
        return HomeResult.failure(msg);
      } catch (_) {
        return HomeResult.failure(
            'Erreur serveur (${response.statusCode})');
      }
    } on Exception catch (e) {
      return HomeResult.failure('Erreur reseau: $e');
    }
  }
}
