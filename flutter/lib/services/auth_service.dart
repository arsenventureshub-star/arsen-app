import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'dart:convert';
import '../models/user.dart';
import 'backend_api.dart';

class AuthService extends ChangeNotifier {
  static const String _userKey = 'current_user';
  static const String _tokenKey = 'auth_token';

  bool _isInitializing = true;
  bool _isSignedIn = false;
  User? _currentUser;
  String? _token;
  String? _lastError;

  bool get isInitializing => _isInitializing;
  bool get isSignedIn => _isSignedIn;
  User? get currentUser => _currentUser;
  String? get token => _token;
  String? get lastError => _lastError ?? BackendApi.lastError;

  AuthService() {
    _initialize();
  }

  Future<User?> _refreshUserProfileById(String userId) async {
    try {
      final profile = await BackendApi.fetchUserProfile(userId);
      if (profile != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_userKey, jsonEncode(profile.toJson()));
      }
      return profile;
    } catch (e) {
      print('Refresh user profile error: $e');
      return null;
    }
  }

  Future<void> _saveAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    if (_token != null) {
      await prefs.setString(_tokenKey, _token!);
    }
    if (_currentUser != null) {
      await prefs.setString(_userKey, jsonEncode(_currentUser!.toJson()));
    }
  }

  Future<void> _initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString(_tokenKey);
      final userJson = prefs.getString(_userKey);

      if (_token != null && !JwtDecoder.isExpired(_token!)) {
        if (userJson != null) {
          try {
            final decoded = jsonDecode(userJson);
            _currentUser = User.fromJson(decoded);
          } catch (e) {
            print('Error parsing user: $e');
          }
        }

        if (_currentUser != null) {
          final refreshed = await _refreshUserProfileById(_currentUser!.id);
          if (refreshed != null) {
            _currentUser = refreshed;
          }
        } else {
          try {
            final decodedToken = JwtDecoder.decode(_token!);
            final userId = decodedToken['sub']?.toString();
            if (userId != null && userId.isNotEmpty) {
              _currentUser = await _refreshUserProfileById(userId);
            }
          } catch (e) {
            print('Error decoding token: $e');
          }
        }

        _isSignedIn = _currentUser != null;
      } else {
        _token = null;
        _currentUser = null;
        _isSignedIn = false;
      }
    } catch (e) {
      print('Initialization error: $e');
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> login(String emailOrPhone, String password) async {
    try {
      final result = await BackendApi.login(emailOrPhone, password);
      if (result != null && result['token'] != null) {
        _token = result['token'];
        await _saveAuthState();

        if (result['user'] != null) {
          _currentUser = User.fromJson(result['user']);
          final refreshed = await _refreshUserProfileById(_currentUser!.id);
          if (refreshed != null) {
            _currentUser = refreshed;
          }
        }

        _isSignedIn = true;
        await _saveAuthState();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  Future<bool> register(
    String displayName,
    String emailOrPhone,
    String password, {
    String? gender,
    String? bio,
  }) async {
    try {
      final result = await BackendApi.register(
        displayName,
        emailOrPhone,
        password,
        gender: gender,
        bio: bio,
      );

      if (result != null && result['token'] != null) {
        _token = result['token'];
        await _saveAuthState();

        if (result['user'] != null) {
          _currentUser = User.fromJson(result['user']);
          final refreshed = await _refreshUserProfileById(_currentUser!.id);
          if (refreshed != null) {
            _currentUser = refreshed;
          }
        }

        _isSignedIn = true;
        await _saveAuthState();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Registration error: $e');
      return false;
    }
  }

  Future<bool> logout() async {
    try {
      _isSignedIn = false;
      _currentUser = null;
      _token = null;

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_userKey);

      notifyListeners();
      return true;
    } catch (e) {
      print('Logout error: $e');
      return false;
    }
  }

  Future<bool> updateProfile(User user) async {
    try {
      final updated = await BackendApi.saveUserProfile(user);
      if (updated != null) {
        _currentUser = updated;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_userKey, jsonEncode(updated.toJson()));

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Update profile error: $e');
      return false;
    }
  }
}
