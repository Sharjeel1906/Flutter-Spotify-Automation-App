import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

class AuthenticationService {
  static const String _spotifyClientId = "4effb728b4bf4d5fbe66ab0daf539079";
  final List<String> scopes = [
    "playlist-modify-private",
    "playlist-modify-public",
  ];
  final String redirectUri = "billspot://callback";
  // ---------------- STATE ----------------
  String? spotifyAccessToken;
  String? spotifyRefreshToken;
  String? spotifyUserName;
  DateTime? spotifyTokenExpiry;
  bool _isLoggedIn = false;

  // Getter
  bool get isLoggedIn => _isLoggedIn;

  /// ---------------- FIREBASE AUTH ----------------

  Future<String> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) return "All fields are required";
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Mark logged in
      _isLoggedIn = true;
      // Save login status persistently
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool("is_logged_in", _isLoggedIn);

      return "✨ Logged in successfully";
    } on FirebaseAuthException catch (ex) {
      _isLoggedIn = false;
      return ex.message ?? "Login failed";
    } catch (e) {
      _isLoggedIn = false;
      return "Login failed: $e";
    }
  }

  Future<String> register(String email, String password,String name) async {
    if (email.isEmpty || password.isEmpty) return "All fields are required";
    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await userCredential.user!.updateDisplayName(name);
      // Mark logged in
      _isLoggedIn = true;
      // Save login status persistently
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool("is_logged_in", _isLoggedIn);

      return "✨ Registered successfully";
    } on FirebaseAuthException catch (ex) {
      _isLoggedIn = false;
      return ex.message ?? "Registration failed";
    } catch (e) {
      _isLoggedIn = false;
      return "Registration failed: $e";
    }
  }

  /// ---------------- SPOTIFY LOGIN ----------------
  Future<String> loginWithSpotify() async {
    try {
      // 1. Generate PKCE code
      final codeVerifier = _generateCodeVerifier();
      final codeChallenge = _codeChallengeS256(codeVerifier);
      final state = _randomUrlSafeString(16);

      // 2. Build auth URL
      final authUrl = Uri.https("accounts.spotify.com", "/authorize", {
        "client_id": _spotifyClientId,
        "response_type": "code",
        "redirect_uri": redirectUri,
        "scope": scopes.join(" "),
        "code_challenge_method": "S256",
        "code_challenge": codeChallenge,
        "state": state,
      });

      // 3. Open browser and get redirect
      final result = await FlutterWebAuth2.authenticate(
        url: authUrl.toString(),
        callbackUrlScheme: "billspot",
      );

      final params = Uri.parse(result).queryParameters;
      final returnedState = params["state"];
      final authCode = params["code"];
      final error = params["error"];

      if (error != null && error.isNotEmpty ||
          returnedState != state || authCode == null) {
        await _clearSpotifySession();
        return error != null && error.isNotEmpty
            ? "Spotify login failed: $error"
            : "Spotify login failed: invalid redirect";
      }

      // 4. Exchange code for tokens
      final tokenRes = await http.post(
        Uri.parse("https://accounts.spotify.com/api/token"),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "client_id": _spotifyClientId,
          "grant_type": "authorization_code",
          "code": authCode,
          "redirect_uri": redirectUri,
          "code_verifier": codeVerifier,
        },
      );

      if (tokenRes.statusCode != 200) {
        await _clearSpotifySession();
        return "Spotify login failed: token ${tokenRes.statusCode} (${tokenRes.body})";
      }

      final tokenJson = jsonDecode(tokenRes.body);
      spotifyAccessToken = tokenJson["access_token"];
      spotifyRefreshToken = tokenJson["refresh_token"];
      final expiresIn = (tokenJson["expires_in"] as num?)?.toInt();

      if (spotifyAccessToken == null || expiresIn == null) {
        await _clearSpotifySession();
        return "Spotify login failed: token missing fields";
      }

      // 5. Store tokens
      final prefs = await SharedPreferences.getInstance();
      spotifyTokenExpiry = DateTime.now().add(Duration(seconds: max(0, expiresIn - 30)));
      await prefs.setString("spotify_access_token", spotifyAccessToken!);
      await prefs.setString("spotify_token_expiry", spotifyTokenExpiry!.toIso8601String());
      if (spotifyRefreshToken?.isNotEmpty ?? false) {
        await prefs.setString("spotify_refresh_token", spotifyRefreshToken!);
      }

      // 6. Get user info
      final response = await http.get(
        Uri.parse("https://api.spotify.com/v1/me"),
        headers: {"Authorization": "Bearer $spotifyAccessToken"},
      );

      if (response.statusCode == 200) {
        spotifyUserName = jsonDecode(response.body)["display_name"];
        await prefs.setString("spotify_user_name", spotifyUserName ?? "");
        _isLoggedIn = true;
        await prefs.setBool("is_logged_in", _isLoggedIn);
        return "✨ Logged in with Spotify successfully";
      } else {
        await _clearSpotifySession();
        return "Spotify login failed: /me ${response.statusCode} (${response.body})";
      }
    } on PlatformException catch (e) {
      final msg = "${e.code} ${e.message ?? ""} ${e.details ?? ""}".trim();
      if (["CANCELED", "CANCELLED"].contains(e.code) || msg.toLowerCase().contains("user canceled login")) {
        return "Login cancelled by user";
      }
      await _clearSpotifySession();
      return "Spotify login failed: $msg";
    } catch (e) {
      await _clearSpotifySession();
      return "Spotify login failed: $e";
    }
  }

  /// Returns a valid Spotify access token if available (refreshes automatically).
  Future<String?> getSpotifyAccessToken() async {
    await loadSpotifySession();
    if (spotifyAccessToken == null || spotifyTokenExpiry == null) return null;
    if (DateTime.now().isBefore(spotifyTokenExpiry!)) return spotifyAccessToken;
    return await _refreshSpotifyToken();
  }

  Future<String?> _refreshSpotifyToken() async {
    final prefs = await SharedPreferences.getInstance();
    spotifyRefreshToken ??= prefs.getString("spotify_refresh_token");
    if (spotifyRefreshToken == null || spotifyRefreshToken!.isEmpty) {
      await _clearSpotifySession();
      return null;
    }

    final res = await http.post(
      Uri.parse("https://accounts.spotify.com/api/token"),
      headers: {"Content-Type": "application/x-www-form-urlencoded"},
      body: {
        "client_id": _spotifyClientId,
        "grant_type": "refresh_token",
        "refresh_token": spotifyRefreshToken!,
      },
    );

    if (res.statusCode != 200) {
      await _clearSpotifySession();
      return null;
    }

    final tokenJson = jsonDecode(res.body) as Map<String, dynamic>;
    spotifyAccessToken = tokenJson["access_token"] as String?;
    final expiresIn = (tokenJson["expires_in"] as num?)?.toInt();
    final newRefresh = tokenJson["refresh_token"] as String?;
    if (newRefresh != null && newRefresh.isNotEmpty) {
      spotifyRefreshToken = newRefresh;
      await prefs.setString("spotify_refresh_token", spotifyRefreshToken!);
    }

    if (spotifyAccessToken == null || expiresIn == null) {
      await _clearSpotifySession();
      return null;
    }

    spotifyTokenExpiry = DateTime.now().add(Duration(seconds: max(0, expiresIn - 30)));
    await prefs.setString("spotify_access_token", spotifyAccessToken!);
    await prefs.setString("spotify_token_expiry", spotifyTokenExpiry!.toIso8601String());
    return spotifyAccessToken;
  }
  /// ---------------- PERSISTENT SESSION ----------------

  Future<bool> loadLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return _isLoggedIn = prefs.getBool("is_logged_in") ?? false;
  }

  Future<void> loadSpotifySession() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("spotify_access_token");
    final expiryString = prefs.getString("spotify_token_expiry");
    final refresh = prefs.getString("spotify_refresh_token");

    if (token == null || expiryString == null) return;

    final expiry = DateTime.tryParse(expiryString);
    if (expiry == null || DateTime.now().isAfter(expiry)) {
      // Keep refresh token; allow auto-refresh later.
      spotifyRefreshToken = refresh;
    } else {
      spotifyAccessToken = token;
      spotifyTokenExpiry = expiry;
      spotifyRefreshToken = refresh;
      spotifyUserName = prefs.getString("spotify_user_name");
    }
  }

  /// ---------------- LOGOUT ----------------

  Future<void> logout() async {
    // Firebase logout
    await FirebaseAuth.instance.signOut();

    // Clear Spotify session
    await _clearSpotifySession();

    // Clear SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("is_logged_in");

    _isLoggedIn = false;
  }

  /// ---------------- PRIVATE ----------------

  Future<void> _clearSpotifySession() async {
    spotifyAccessToken = null;
    spotifyRefreshToken = null;
    spotifyUserName = null;
    spotifyTokenExpiry = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("spotify_access_token");
    await prefs.remove("spotify_token_expiry");
    await prefs.remove("spotify_refresh_token");
    await prefs.remove("spotify_user_name");
  }

  bool get isSpotifyLoggedIn {
    if (spotifyAccessToken == null || spotifyTokenExpiry == null) return false;
    return DateTime.now().isBefore(spotifyTokenExpiry!);
  }

  String _generateCodeVerifier() => _randomUrlSafeString(64);

  String _codeChallengeS256(String verifier) {
    final bytes = utf8.encode(verifier);
    final digest = sha256.convert(bytes).bytes;
    return base64Url.encode(digest).replaceAll("=", "");
  }

  String _randomUrlSafeString(int length) {
    const chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~";
    final rnd = Random.secure();
    return List.generate(length, (_) => chars[rnd.nextInt(chars.length)]).join();
  }
}
