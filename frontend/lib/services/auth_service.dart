import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';

// ─────────────────────────────────────────────────────────────────
//  Storage keys
// ─────────────────────────────────────────────────────────────────

/// JWT is sensitive → encrypted via FlutterSecureStorage.
const String _kJwtKey = 'jwt_token';

const String _kUserRoleKey = 'user_role';

/// Username is non-sensitive → plain SharedPreferences.
const String _kUsernameKey = 'username';

/// Email is non-sensitive → plain SharedPreferences.
const String _kUserEmailKey = 'user_email';

/// Profile photo (base64) → plain SharedPreferences.
const String _kUserPhotoKey = 'user_photo';

// ─────────────────────────────────────────────────────────────────
//  LoginResult — unified return type for all auth flows
// ─────────────────────────────────────────────────────────────────

class LoginResult {
  final bool success;
  final String? userRole;
  final String? errorMessage;

  const LoginResult._({
    required this.success,
    this.userRole,
    this.errorMessage,
  });

  factory LoginResult.success(String userRole) =>
      LoginResult._(success: true, userRole: userRole);

  factory LoginResult.failure(String message) =>
      LoginResult._(success: false, errorMessage: message);
}

// ─────────────────────────────────────────────────────────────────
//  RegisterResult — return type for registration flow
// ─────────────────────────────────────────────────────────────────

class RegisterResult {
  final bool success;
  final String? jwt;
  final String? errorMessage;

  const RegisterResult._({
    required this.success,
    this.jwt,
    this.errorMessage,
  });

  factory RegisterResult.success({String? jwt}) =>
      RegisterResult._(success: true, jwt: jwt);

  factory RegisterResult.failure(String message) =>
      RegisterResult._(success: false, errorMessage: message);
}

// ─────────────────────────────────────────────────────────────────
//  AuthService
// ─────────────────────────────────────────────────────────────────

class AuthService {
  // ── Secure storage instance (singleton) ─────────────────────────
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // ── Google Sign-In instance ──────────────────────────────────────
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  // ── Platform-aware base URL ──────────────────────────────────────
  /// - Chrome / Web    → http://localhost:1337
  /// - Android emulator → http://10.0.2.2:1337
  /// - Physical device  → replace with your PC's local IP
  static String get _baseUrl {
    if (kIsWeb) return 'http://localhost:1337';
    return 'http://10.0.2.2:1337';
  }

  // ─────────────────────────────────────────────────────────────────
  //  Private helper – persist JWT (secure) + role (prefs)
  // ─────────────────────────────────────────────────────────────────

  static Future<void> _persist(String jwt, String userRole, String username, String email) async {
    // JWT → encrypted keystore / keychain
    await _secureStorage.write(key: _kJwtKey, value: jwt);
    // Role → plain SharedPreferences (not sensitive)
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserRoleKey, userRole);
    await prefs.setString(_kUsernameKey, username);
    await prefs.setString(_kUserEmailKey, email);
  }

  // ─────────────────────────────────────────────────────────────────
  //  Email / Password login  →  POST /api/auth/local
  // ─────────────────────────────────────────────────────────────────

  static Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/api/auth/local'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'identifier': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 15));

      return _parseAndPersist(response);
    } on Exception catch (e) {
      return LoginResult.failure('Network error: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────
  //  Register  →  POST /api/auth/local/register
  // ─────────────────────────────────────────────────────────────────

  /// Registers a new user against Strapi.
  ///
  /// Strapi expects: { username, email, password }
  /// On success it returns { jwt, user }.
  /// The JWT is saved in FlutterSecureStorage for later use.
  static Future<RegisterResult> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/api/auth/local/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'email': email,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> body =
          jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final String? jwt = body['jwt'] as String?;
        if (jwt != null && jwt.isNotEmpty) {
          // Persist the JWT so the user is immediately authenticated.
          await _secureStorage.write(key: _kJwtKey, value: jwt);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_kUsernameKey, username);
          await prefs.setString(_kUserEmailKey, email);
        }
        return RegisterResult.success(jwt: jwt);
      } else {
        // Strapi error shape: { "error": { "message": "..." } }
        final error = body['error'];
        final String message = (error is Map)
            ? (error['message'] as String? ?? 'Registration failed.')
            : 'Registration failed (${response.statusCode}).';
        return RegisterResult.failure(message);
      }
    } on Exception catch (e) {
      return RegisterResult.failure('Network error: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────
  //  Google Sign-In  →  native picker → Strapi callback
  // ─────────────────────────────────────────────────────────────────

  /// Full flow:
  ///   1. Native Google account picker (google_sign_in).
  ///   2. Extract Google [accessToken].
  ///   3. GET /api/auth/google/callback?access_token={token}.
  ///   4. Extract Strapi [jwt] + [user_role].
  ///   5. Persist JWT in FlutterSecureStorage, role in SharedPreferences.
  ///   6. Return [LoginResult] for role-based navigation.
  static Future<LoginResult> signInWithGoogle() async {
    try {
      // ── Step 1: Trigger native Google account picker ──────────────
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // User dismissed the picker — not an error, just cancelled.
        return LoginResult.failure('Google sign-in was cancelled.');
      }

      // ── Step 2: Extract Google accessToken ───────────────────────
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final String? accessToken = googleAuth.accessToken;

      if (accessToken == null || accessToken.isEmpty) {
        return LoginResult.failure(
          'Could not retrieve Google access token. '
          'Make sure the OAuth Client ID is configured correctly.',
        );
      }

      // ── Step 3: Exchange token with Strapi ───────────────────────
      // Android emulator: 10.0.2.2 → host machine loopback (Strapi)
      final Uri callbackUrl = Uri.parse(
        '$_baseUrl/api/auth/google/callback?access_token=$accessToken',
      );

      final http.Response response = await http
          .get(callbackUrl, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 15));

      // ── Steps 4 + 5 + 6: Parse, persist, return ──────────────────
      return _parseAndPersist(response);
    } on Exception catch (e) {
      return LoginResult.failure('Google sign-in error: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────
  //  Shared JSON parser — used by both login() and signInWithGoogle()
  // ─────────────────────────────────────────────────────────────────

  static Future<LoginResult> _parseAndPersist(http.Response response) async {
    final Map<String, dynamic> body =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      // Extract JWT
      final String? jwt = body['jwt'] as String?;
      if (jwt == null || jwt.isEmpty) {
        return LoginResult.failure('Server returned no token.');
      }

      // Extract user_role (lowercase — custom Strapi field)
      final Map<String, dynamic>? user =
          body['user'] as Map<String, dynamic>?;
      final String userRole = (user?['user_role'] as String? ?? '').trim();
      final String username = (user?['username'] as String? ?? 'User').trim();
      final String email = (user?['email'] as String? ?? 'user@example.com').trim();

      // Persist securely
      await _persist(jwt, userRole, username, email);

      return LoginResult.success(userRole);
    } else {
      // Strapi error shape: { "error": { "message": "..." } }
      final error = body['error'];
      final String message = (error is Map)
          ? (error['message'] as String? ?? 'Authentication failed.')
          : 'Authentication failed (${response.statusCode}).';
      return LoginResult.failure(message);
    }
  }

  // ─────────────────────────────────────────────────────────────────
  //  Helpers — read / clear stored credentials
  // ─────────────────────────────────────────────────────────────────

  /// Returns the stored JWT (encrypted), or null if not logged in.
  static Future<String?> getToken() async {
    return _secureStorage.read(key: _kJwtKey);
  }

  /// Returns the stored user role, or null if not logged in.
  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserRoleKey);
  }

  /// Returns the stored username, or null if not logged in.
  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUsernameKey);
  }

  /// Returns the stored email, or null if not logged in.
  static Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserEmailKey);
  }

  /// Returns the stored base64 photo, or null.
  static Future<String?> getPhoto() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserPhotoKey);
  }

  /// Saves the base64 photo.
  static Future<void> savePhoto(String base64String) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserPhotoKey, base64String);
  }

  /// Signs out from both Google and clears all local credentials.
  static Future<void> logout() async {
    await _secureStorage.delete(key: _kJwtKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserRoleKey);
    await prefs.remove(_kUsernameKey);
    await prefs.remove(_kUserEmailKey);
    await prefs.remove(_kUserPhotoKey);
    await _googleSignIn.signOut();
  }
}
