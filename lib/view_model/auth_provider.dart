import 'package:flutter/material.dart';
import 'package:playlist_maker/view_model/database_provider.dart';
import 'package:provider/provider.dart';
import '../model/authentication_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthenticationService _authService = AuthenticationService();

  // Controllers for login/register forms
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final FocusNode emailFocus = FocusNode();
  final FocusNode passwordFocus = FocusNode();
  final FocusNode nameFocus = FocusNode();


  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _spotifyUserName;
  String? get spotifyUserName => _spotifyUserName;

  // Login with email/password
  Future<String?> login(DatabaseProvider dbProvider) async {
    _setLoading(true);
    final result = await _authService.login(
      emailController.text,
      passwordController.text,
    );
    clear();

    // Refresh user details immediately after login
    await dbProvider.refreshUser();

    _setLoading(false);
    notifyListeners();
    return result;
  }

  Future<void> logout()async{
    await _authService.logout();
    _spotifyUserName = null;
    notifyListeners();
  }
  // Register
  Future<String?> register() async {
    _setLoading(true);
    final result = await _authService.register(
      emailController.text,
      passwordController.text,
      nameController.text,
    );
    clear();
    _setLoading(false);
    notifyListeners();
    return result;
  }

  Future<String> loginWithSpotify() async {
    _setLoading(true);

    final msg = await _authService.loginWithSpotify();

    // Update provider state
    _spotifyUserName = _authService.spotifyUserName;

    _setLoading(false);
    notifyListeners();
    return msg;
  }

  Future<void> loadSpotifySessionOnStart() async {
    await _authService.loadSpotifySession();
    _spotifyUserName = _authService.spotifyUserName;
    notifyListeners();
  }

  String? get spotifyAccessToken => _authService.spotifyAccessToken;
  bool get isSpotifyLoggedIn => _authService.isSpotifyLoggedIn;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clear() {
    nameController.clear();
    emailController.clear();
    passwordController.clear();
  }
  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

}
