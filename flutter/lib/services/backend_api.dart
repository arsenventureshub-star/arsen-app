import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/chat_thread.dart';
import '../models/message.dart';
import '../models/report.dart';

class BackendApi {
  static const String defaultBaseUrl =
      'https://arsen-app-backend.onrender.com/api';
  static const String baseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: defaultBaseUrl);
  static const String _tokenKey = 'auth_token';
  static const int maxRetries = 2;
  static const Duration retryDelay = Duration(milliseconds: 500);

  static String? _lastError;
  static String? get lastError => _lastError;

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Map<String, String> _headers({bool requireAuth = true}) {
    final headers = {'Content-Type': 'application/json'};
    return headers;
  }

  static Future<Map<String, String>> _headersWithAuth(
      {bool requireAuth = true}) async {
    final headers = _headers(requireAuth: requireAuth);
    if (requireAuth) {
      final token = await _getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  static String _parseErrorMessage(String responseBody) {
    try {
      final data = jsonDecode(responseBody);
      return data['message'] ?? data['error'] ?? 'Unknown error';
    } catch (_) {
      return 'Network error';
    }
  }

  // Auth
  static Future<Map<String, dynamic>?> login(
      String emailOrPhone, String password) async {
    try {
      _lastError = null;

      if (emailOrPhone.isEmpty || password.isEmpty) {
        _lastError = 'Email/phone and password are required';
        return null;
      }

      final payload = emailOrPhone.contains('@')
          ? {'email': emailOrPhone.toLowerCase(), 'password': password}
          : {'phoneNumber': emailOrPhone, 'password': password};

      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/login'),
            headers: _headers(requireAuth: false),
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['token'] != null) {
          await _saveToken(data['token']);
        }
        return data;
      } else if (response.statusCode == 401) {
        _lastError = 'Invalid email/phone or password';
      } else if (response.statusCode == 400) {
        _lastError = _parseErrorMessage(response.body);
      } else {
        _lastError = 'Login failed: ${response.statusCode}';
      }
      return null;
    } on http.ClientException catch (e) {
      _lastError = 'Network error: ${e.message}';
      print('Network error: $e');
      return null;
    } catch (e) {
      _lastError = 'Login error: $e';
      print('Login error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> register(
      String displayName, String emailOrPhone, String password,
      {String? gender, String? bio}) async {
    try {
      _lastError = null;

      // Validate inputs
      if (displayName.isEmpty) {
        _lastError = 'Display name is required';
        return null;
      }
      if (emailOrPhone.isEmpty) {
        _lastError = 'Email or phone number is required';
        return null;
      }
      if (password.length < 6) {
        _lastError = 'Password must be at least 6 characters';
        return null;
      }

      final payload = emailOrPhone.contains('@')
          ? {
              'displayName': displayName,
              'email': emailOrPhone.toLowerCase(),
              'password': password,
              if (gender != null) 'gender': gender,
              if (bio != null) 'bio': bio,
            }
          : {
              'displayName': displayName,
              'phoneNumber': emailOrPhone,
              'password': password,
              if (gender != null) 'gender': gender,
              if (bio != null) 'bio': bio,
            };

      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/register'),
            headers: _headers(requireAuth: false),
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['token'] != null) {
          await _saveToken(data['token']);
        }
        return data;
      } else if (response.statusCode == 409) {
        _lastError = _parseErrorMessage(response.body);
      } else if (response.statusCode == 400) {
        _lastError = _parseErrorMessage(response.body);
      } else {
        _lastError = 'Registration failed: ${response.statusCode}';
      }
      print('Registration response: ${response.statusCode} - ${response.body}');
      return null;
    } on http.ClientException catch (e) {
      _lastError = 'Network error: ${e.message}';
      print('Network error: $e');
      return null;
    } catch (e) {
      _lastError = 'Registration error: $e';
      print('Registration error: $e');
      return null;
    }
  }

  static Future<bool> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.remove(_tokenKey);
    } catch (e) {
      print('Logout error: $e');
      return false;
    }
  }

  // Users
  static Future<User?> fetchUserProfile(String uid) async {
    try {
      final headers = await _headersWithAuth();
      final response = await http.get(
        Uri.parse('$baseUrl/users/$uid'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return User.fromJson(jsonDecode(response.body));
      }
      return null;
    } catch (e) {
      print('Fetch user profile error: $e');
      return null;
    }
  }

  static Future<User?> saveUserProfile(User user) async {
    try {
      final headers = await _headersWithAuth();
      final response = await http.put(
        Uri.parse('$baseUrl/users/${user.id}'),
        headers: headers,
        body: jsonEncode(user.toJson()),
      );

      if (response.statusCode == 200) {
        return User.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        // Try POST if user doesn't exist
        final postResponse = await http.post(
          Uri.parse('$baseUrl/users'),
          headers: headers,
          body: jsonEncode(user.toJson()),
        );
        if (postResponse.statusCode == 201) {
          return User.fromJson(jsonDecode(postResponse.body));
        }
      }
      return null;
    } catch (e) {
      print('Save user profile error: $e');
      return null;
    }
  }

  // Discovery & Matches
  static Future<List<User>> fetchDiscoveryUsers(
    String currentUid, {
    String? gender,
    int? maxDistance,
    bool favoritesOnly = false,
    bool matchedOnly = false,
  }) async {
    try {
      final headers = await _headersWithAuth();
      final uri = Uri.parse('$baseUrl/matches').replace(queryParameters: {
        'userId': currentUid,
        if (gender != null) 'gender': gender,
        if (maxDistance != null) 'maxDistance': maxDistance.toString(),
        if (favoritesOnly) 'favorites': 'true',
        if (matchedOnly) 'matched': 'true',
      });
      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => User.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Fetch discovery users error: $e');
      return [];
    }
  }

  static Future<List<User>> fetchMatches(
    String currentUid, {
    String? gender,
    int? maxDistance,
    bool favoritesOnly = false,
    bool matchedOnly = false,
  }) async {
    return fetchDiscoveryUsers(
      currentUid,
      gender: gender,
      maxDistance: maxDistance,
      favoritesOnly: favoritesOnly,
      matchedOnly: matchedOnly,
    );
  }

  static Future<List<ChatThread>> fetchChatThreads(String currentUid) async {
    try {
      final headers = await _headersWithAuth();
      final response = await http.get(
        Uri.parse('$baseUrl/chats').replace(queryParameters: {
          'userId': currentUid,
        }),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => ChatThread.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Fetch chat threads error: $e');
      return [];
    }
  }

  static Future<List<User>> fetchUsersByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    try {
      final headers = await _headersWithAuth();
      final uri = Uri.parse('$baseUrl/users/batch').replace(queryParameters: {
        'ids': ids.join(','),
      });
      final response = await http.get(uri, headers: headers);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => User.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Fetch users by ids error: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> swipeUser(
    String swiperId,
    String swipedUserId,
    String action,
  ) async {
    try {
      final headers = await _headersWithAuth();
      final response = await http.post(
        Uri.parse('$baseUrl/swipes'),
        headers: headers,
        body: jsonEncode({
          'swiperId': swiperId,
          'swipedUserId': swipedUserId,
          'action': action,
        }),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      _lastError = _parseErrorMessage(response.body);
      return null;
    } catch (e) {
      _lastError = 'Swipe error: $e';
      print('Swipe error: $e');
      return null;
    }
  }

  static Future<bool> addFavorite(String userId, String favoriteUserId) async {
    try {
      final headers = await _headersWithAuth();
      final response = await http.post(
        Uri.parse('$baseUrl/favorites'),
        headers: headers,
        body: jsonEncode({'userId': userId, 'favoriteUserId': favoriteUserId}),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('Add favorite error: $e');
      return false;
    }
  }

  static Future<List<String>> fetchFavorites(String userId) async {
    try {
      final headers = await _headersWithAuth();
      final response = await http.get(
        Uri.parse('$baseUrl/favorites/$userId'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => item.toString()).toList();
      }
      return [];
    } catch (e) {
      print('Fetch favorites error: $e');
      return [];
    }
  }

  static Future<User?> updateLocation(
      String userId, double latitude, double longitude,
      {String? locationName}) async {
    try {
      final headers = await _headersWithAuth();
      final response = await http.post(
        Uri.parse('$baseUrl/users/$userId/location'),
        headers: headers,
        body: jsonEncode({
          'latitude': latitude,
          'longitude': longitude,
          if (locationName != null) 'locationName': locationName,
        }),
      );
      if (response.statusCode == 200) {
        return User.fromJson(jsonDecode(response.body));
      }
      return null;
    } catch (e) {
      print('Update location error: $e');
      return null;
    }
  }

  // Matches
  static Future<String?> createOrGetChat(String userId1, String userId2) async {
    try {
      final headers = await _headersWithAuth();
      final response = await http.post(
        Uri.parse('$baseUrl/chats'),
        headers: headers,
        body: jsonEncode({'userId1': userId1, 'userId2': userId2}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data['id'];
      }
      return null;
    } catch (e) {
      print('Create/get chat error: $e');
      return null;
    }
  }

  static Future<List<Message>> fetchChatMessages(String chatId) async {
    try {
      final headers = await _headersWithAuth();
      final response = await http.get(
        Uri.parse('$baseUrl/chats/$chatId/messages'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => Message.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Fetch chat messages error: $e');
      return [];
    }
  }

  static Future<Message?> sendMessage(
    String chatId,
    String content, {
    String? serializedMessage,
    String? fromUser,
    String? toUser,
  }) async {
    try {
      final headers = await _headersWithAuth();
      final payload = {
        'content': content,
        if (serializedMessage != null) 'serializedMessage': serializedMessage,
        if (fromUser != null) 'fromUser': fromUser,
        if (toUser != null) 'toUser': toUser,
      };
      final response = await http.post(
        Uri.parse('$baseUrl/chats/$chatId/messages'),
        headers: headers,
        body: jsonEncode(payload),
      );

      if (response.statusCode == 201) {
        return Message.fromJson(jsonDecode(response.body));
      }
      return null;
    } catch (e) {
      print('Send message error: $e');
      return null;
    }
  }

  // Reports
  static Future<Report?> submitReport(Report report) async {
    try {
      final headers = await _headersWithAuth();
      final response = await http.post(
        Uri.parse('$baseUrl/reports'),
        headers: headers,
        body: jsonEncode(report.toJson()),
      );

      if (response.statusCode == 201) {
        return Report.fromJson(jsonDecode(response.body));
      }
      return null;
    } catch (e) {
      print('Submit report error: $e');
      return null;
    }
  }

  // Health check
  static Future<bool> ping() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/ping'));
      return response.statusCode == 200;
    } catch (e) {
      print('Ping error: $e');
      return false;
    }
  }
}
