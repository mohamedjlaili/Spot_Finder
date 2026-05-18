import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// ─────────────────────────────────────────────────────────────────
//  Data models
// ─────────────────────────────────────────────────────────────────

class Manager {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String company;

  const Manager({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.company,
  });

  factory Manager.fromJson(Map<String, dynamic> j) => Manager(
        id: j['id'] as int,
        name: j['name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        company: j['company'] as String? ?? '',
      );
}

class Space {
  final int id;
  final String name;
  final String type;
  final String location;
  final int capacity;
  final String status;
  final int reservationCount;
  final int? managerId;       // null = unassigned
  final String managerName;   // '' = unassigned

  const Space({
    required this.id,
    required this.name,
    required this.type,
    required this.location,
    required this.capacity,
    required this.status,
    required this.reservationCount,
    this.managerId,
    this.managerName = '',
  });

  factory Space.fromJson(Map<String, dynamic> j) => Space(
        id: j['id'] as int,
        name: j['name'] as String? ?? '',
        type: j['type'] as String? ?? '',
        location: j['location'] as String? ?? '',
        capacity: j['capacity'] as int? ?? 0,
        status: j['status'] as String? ?? '',
        reservationCount: j['reservationCount'] as int? ?? 0,
        managerId: j['managerId'] as int?,
        managerName: j['managerName'] as String? ?? '',
      );

  /// Returns a copy with the manager fields set.
  Space withManager({required int id, required String name}) => Space(
        id: this.id,
        name: this.name,
        type: type,
        location: location,
        capacity: capacity,
        status: status,
        reservationCount: reservationCount,
        managerId: id,
        managerName: name,
      );
}

class Reservation {
  final int id;
  final String name;
  final String space;
  final String date;
  final String time;
  final String status;
  final String rawStatus;

  const Reservation({
    required this.id,
    required this.name,
    required this.space,
    required this.date,
    required this.time,
    required this.status,
    required this.rawStatus,
  });

  factory Reservation.fromJson(Map<String, dynamic> j) => Reservation(
        id: j['id'] as int,
        name: j['name'] as String? ?? '',
        space: j['space'] as String? ?? '',
        date: j['date'] as String? ?? '',
        time: j['time'] as String? ?? '',
        status: j['status'] as String? ?? '',
        rawStatus: j['rawStatus'] as String? ?? '',
      );
}

class AdminStats {
  final int spaces;
  final int managers;
  final int users;
  final int totalReservations;
  final int confirmed;
  final int pending;
  final int cancelled;
  final int confirmedRate;
  final int cancelledRate;
  final int pendingRate;
  final String mostReservedSpace;
  final String mostActiveManager;
  final int todayReservations;
  final int weekReservations;

  const AdminStats({
    required this.spaces,
    required this.managers,
    required this.users,
    required this.totalReservations,
    required this.confirmed,
    required this.pending,
    required this.cancelled,
    required this.confirmedRate,
    required this.cancelledRate,
    required this.pendingRate,
    required this.mostReservedSpace,
    required this.mostActiveManager,
    required this.todayReservations,
    required this.weekReservations,
  });

  factory AdminStats.fromJson(Map<String, dynamic> j) => AdminStats(
        spaces: j['spaces'] as int? ?? 0,
        managers: j['managers'] as int? ?? 0,
        users: j['users'] as int? ?? 0,
        totalReservations: j['totalReservations'] as int? ?? 0,
        confirmed: j['confirmed'] as int? ?? 0,
        pending: j['pending'] as int? ?? 0,
        cancelled: j['cancelled'] as int? ?? 0,
        confirmedRate: j['confirmedRate'] as int? ?? 0,
        cancelledRate: j['cancelledRate'] as int? ?? 0,
        pendingRate: j['pendingRate'] as int? ?? 0,
        mostReservedSpace: j['mostReservedSpace'] as String? ?? '-',
        mostActiveManager: j['mostActiveManager'] as String? ?? '-',
        todayReservations: j['todayReservations'] as int? ?? 0,
        weekReservations: j['weekReservations'] as int? ?? 0,
      );

  /// Empty stats used while loading
  static const AdminStats empty = AdminStats(
    spaces: 0,
    managers: 0,
    users: 0,
    totalReservations: 0,
    confirmed: 0,
    pending: 0,
    cancelled: 0,
    confirmedRate: 0,
    cancelledRate: 0,
    pendingRate: 0,
    mostReservedSpace: '-',
    mostActiveManager: '-',
    todayReservations: 0,
    weekReservations: 0,
  );
}

// ─────────────────────────────────────────────────────────────────
//  Result wrapper — mirrors the pattern from AuthService
// ─────────────────────────────────────────────────────────────────

class AdminResult<T> {
  final bool success;
  final T? data;
  final String? errorMessage;

  const AdminResult._({required this.success, this.data, this.errorMessage});

  factory AdminResult.success(T data) =>
      AdminResult._(success: true, data: data);

  factory AdminResult.failure(String message) =>
      AdminResult._(success: false, errorMessage: message);
}

// ─────────────────────────────────────────────────────────────────
//  AdminService
// ─────────────────────────────────────────────────────────────────

class AdminService {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const String _jwtKey = 'jwt_token';

  static String get _baseUrl {
    if (kIsWeb) return 'http://localhost:1337';
    return 'http://10.0.2.2:1337';
  }

  // ── Build headers with Bearer token ─────────────────────────────
  static Future<Map<String, String>> _headers() async {
    final jwt = await _secureStorage.read(key: _jwtKey);
    return {
      'Content-Type': 'application/json',
      if (jwt != null) 'Authorization': 'Bearer $jwt',
    };
  }

  // ── Extract error message from Strapi response ───────────────────
  static String _parseError(http.Response response) {
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final error = body['error'];
      if (error is Map) {
        return error['message'] as String? ?? 'Server error (${response.statusCode})';
      }
    } catch (_) {}
    return 'Server error (${response.statusCode})';
  }

  // ─────────────────────────────────────────────────────────────────
  //  Stats
  // ─────────────────────────────────────────────────────────────────

  static Future<AdminResult<AdminStats>> fetchStats() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/api/admin-dashboard/stats'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return AdminResult.success(AdminStats.fromJson(data));
      }
      return AdminResult.failure(_parseError(response));
    } on Exception catch (e) {
      return AdminResult.failure('Network error: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────
  //  Managers
  // ─────────────────────────────────────────────────────────────────

  static Future<AdminResult<List<Manager>>> fetchManagers() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/api/admin-dashboard/managers'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        return AdminResult.success(
          list.map((e) => Manager.fromJson(e as Map<String, dynamic>)).toList(),
        );
      }
      return AdminResult.failure(_parseError(response));
    } on Exception catch (e) {
      return AdminResult.failure('Network error: $e');
    }
  }

  static Future<AdminResult<Manager>> createManager({
    required String name,
    required String email,
    required String phone,
    required String company,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/api/admin-dashboard/managers'),
            headers: await _headers(),
            body: jsonEncode({
              'name': name,
              'email': email,
              'phone': phone,
              'company': company,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return AdminResult.success(Manager.fromJson(data));
      }
      return AdminResult.failure(_parseError(response));
    } on Exception catch (e) {
      return AdminResult.failure('Network error: $e');
    }
  }

  static Future<AdminResult<bool>> deleteManager(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$_baseUrl/api/admin-dashboard/managers/$id'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return AdminResult.success(true);
      }
      return AdminResult.failure(_parseError(response));
    } on Exception catch (e) {
      return AdminResult.failure('Network error: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────
  //  Spaces
  // ─────────────────────────────────────────────────────────────────

  static Future<AdminResult<List<Space>>> fetchSpaces() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/api/admin-dashboard/spaces'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        return AdminResult.success(
          list.map((e) => Space.fromJson(e as Map<String, dynamic>)).toList(),
        );
      }
      return AdminResult.failure(_parseError(response));
    } on Exception catch (e) {
      return AdminResult.failure('Network error: $e');
    }
  }

  static Future<AdminResult<bool>> deleteSpace(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$_baseUrl/api/admin-dashboard/spaces/$id'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return AdminResult.success(true);
      }
      return AdminResult.failure(_parseError(response));
    } on Exception catch (e) {
      return AdminResult.failure('Network error: $e');
    }
  }

  /// Returns all spaces assigned to a specific manager (filtered client-side).
  static Future<AdminResult<List<Space>>> fetchSpacesByManager(int managerId) async {
    final result = await fetchSpaces();
    if (!result.success) return result;
    final filtered = result.data!.where((s) => s.managerId == managerId).toList();
    return AdminResult.success(filtered);
  }

  static Future<AdminResult<Space>> createSpace({
    required String name,
    required double pricing,
    required int capacity,
    required int managerId,
    String label = '',
    List<({String name, List<int> bytes})> photos = const [],
  }) async {
    try {
      final jwt = await _secureStorage.read(key: _jwtKey);
      final uri = Uri.parse('$_baseUrl/api/admin-dashboard/spaces');

      final request = http.MultipartRequest('POST', uri);
      if (jwt != null) request.headers['Authorization'] = 'Bearer $jwt';

      request.fields['name']      = name;
      request.fields['pricing']   = pricing.toString();
      request.fields['capacity']  = capacity.toString();
      request.fields['managerId'] = managerId.toString();
      if (label.isNotEmpty) request.fields['label'] = label;

      for (final photo in photos) {
        request.files.add(http.MultipartFile.fromBytes(
          'files',
          photo.bytes,
          filename: photo.name,
        ));
      }

      final streamed = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return AdminResult.success(Space.fromJson(data));
      }
      return AdminResult.failure(_parseError(response));
    } on Exception catch (e) {
      return AdminResult.failure('Network error: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────
  //  Reservations
  // ─────────────────────────────────────────────────────────────────

  static Future<AdminResult<List<Reservation>>> fetchReservations() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/api/admin-dashboard/reservations'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        return AdminResult.success(
          list
              .map((e) => Reservation.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      }
      return AdminResult.failure(_parseError(response));
    } on Exception catch (e) {
      return AdminResult.failure('Network error: $e');
    }
  }

  static Future<AdminResult<bool>> deleteReservation(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$_baseUrl/api/admin-dashboard/reservations/$id'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return AdminResult.success(true);
      }
      return AdminResult.failure(_parseError(response));
    } on Exception catch (e) {
      return AdminResult.failure('Network error: $e');
    }
  }
}
