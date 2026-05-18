import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/services/auth_service.dart';

// ─────────────────────────────────────────────────────────────────
//  Result wrapper
// ─────────────────────────────────────────────────────────────────

class BookingResult {
  final bool success;
  final String? errorMessage;
  final int? reservationId;

  const BookingResult._({
    required this.success,
    this.errorMessage,
    this.reservationId,
  });

  factory BookingResult.success({int? reservationId}) =>
      BookingResult._(success: true, reservationId: reservationId);
  factory BookingResult.failure(String message) =>
      BookingResult._(success: false, errorMessage: message);
}

class ReservationModel {
  final int id;
  final String status;
  final String spaceName;
  final String date;
  final String time;

  ReservationModel({
    required this.id,
    required this.status,
    required this.spaceName,
    required this.date,
    required this.time,
  });

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    final salle = json['salle_etude'] as Map<String, dynamic>?;
    final creneau = json['creneau'] as Map<String, dynamic>?;

    String formatTime(String? t) {
      if (t == null || t.length < 5) return '';
      return t.substring(0, 5);
    }

    return ReservationModel(
      id: json['id'] as int? ?? 0,
      status: json['statut'] as String? ?? 'en_attente',
      spaceName: salle?['name'] as String? ?? 'Espace inconnu',
      date: creneau?['date'] as String? ?? '',
      time: '${formatTime(creneau?['heureDebut'])} - ${formatTime(creneau?['heureFin'])}',
    );
  }
}

class MyReservationsResult {
  final bool success;
  final String? errorMessage;
  final List<ReservationModel>? reservations;

  const MyReservationsResult._({
    required this.success,
    this.errorMessage,
    this.reservations,
  });

  factory MyReservationsResult.success(List<ReservationModel> data) =>
      MyReservationsResult._(success: true, reservations: data);
  factory MyReservationsResult.failure(String message) =>
      MyReservationsResult._(success: false, errorMessage: message);
}

// ─────────────────────────────────────────────────────────────────
//  BookingService — calls /api/booking/create (custom endpoint)
// ─────────────────────────────────────────────────────────────────

class BookingService {
  static String get _baseUrl {
    if (kIsWeb) return 'http://localhost:1337';
    return 'http://10.0.2.2:1337';
  }

  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Books a space by calling our custom /api/booking/create endpoint.
  /// This bypasses Strapi's REST input sanitizer entirely.
  ///
  /// [salleId]   — HomeSpace.id
  /// [date]      — "YYYY-MM-DD"
  /// [startTime] — "HH:MM:SS"
  /// [endTime]   — "HH:MM:SS"
  static Future<BookingResult> book({
    required int salleId,
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    try {
      final body = jsonEncode({
        'salleId': salleId,
        'date': date,
        'heureDebut': startTime,
        'heureFin': endTime,
      });

      debugPrint('[BookingService] POST /api/booking/create → $body');

      final response = await http.post(
        Uri.parse('$_baseUrl/api/booking/create'),
        headers: await _headers(),
        body: body,
      ).timeout(const Duration(seconds: 15));

      debugPrint('[BookingService] status: ${response.statusCode}');
      debugPrint('[BookingService] response: ${response.body}');

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 || response.statusCode == 201) {
        final resId = decoded['reservationId'] as int?;
        return BookingResult.success(reservationId: resId);
      }

      // Extract error message
      final errMsg = decoded['error']?.toString() ??
          decoded['message']?.toString() ??
          'Booking failed (${response.statusCode}).';
      return BookingResult.failure(errMsg);
    } on Exception catch (e) {
      return BookingResult.failure('Network error: $e');
    }
  }

  /// Fetches the current user's reservations from the custom endpoint
  static Future<MyReservationsResult> fetchMyReservations() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/booking/my-reservations'),
        headers: await _headers(),
      ).timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final data = decoded['data'] as List<dynamic>? ?? [];
        final list = data
            .map((e) => ReservationModel.fromJson(e as Map<String, dynamic>))
            .toList();
        return MyReservationsResult.success(list);
      }

      final errMsg = decoded['error']?.toString() ??
          decoded['message']?.toString() ??
          'Failed to fetch reservations.';
      return MyReservationsResult.failure(errMsg);
    } on Exception catch (e) {
      return MyReservationsResult.failure('Network error: $e');
    }
  }
}
