import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../models.dart';

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  static const baseUrl = String.fromEnvironment(
    'GAMEGRAM_API_BASE_URL',
    defaultValue: 'https://gamegram-backend-1.onrender.com',
  );

  final http.Client _client;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> signUp({
    required String email,
    required String username,
    required String password,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/v1/auth/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'username': username,
        'password': password
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Signup failed: ${response.body}');
    }
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/v1/auth/login'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'username': username,
        'password': password
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Login failed: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    await _storage.write(
      key: 'access_token',
      value: data['access_token']
    );
  }

  Future<UserProfile> getCurrentUser() async {
    final response = await _client.get(
      Uri.parse('$baseUrl/v1/auth/getuser'),
      headers: await _authHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load current user: ${response.body}');
    }

    return UserProfile.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>
    );
  }

  Future<List<SandboxGame>> getSandboxes() async {
    final response = await _client.get(
      Uri.parse('$baseUrl/sandboxes/'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load sandboxes: ${response.body}');
    }

    final data = jsonDecode(response.body) as List<dynamic>;

    return data
        .map((item) => SandboxGame.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<SandboxGame> selectSandbox(String sandboxId) async {
    final response = await _client.get(
      Uri.parse('$baseUrl/sandboxes/select/$sandboxId'),
      headers: await _authHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to select sandbox: ${response.body}');
    }

    return SandboxGame.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>
    );
  }

  Future<List<Game>> getGameFeed({int counter = 1}) async {
    final response = await _client.get(
      Uri.parse('$baseUrl/games/?counter=$counter'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load game feed: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final games = data['games'] as List<dynamic>;

    return games
        .map((item) => Game.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Game> getGame(String gameId) async {
    final response = await _client.get(
      Uri.parse('$baseUrl/games/$gameId'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load game: ${response.body}');
    }

    return Game.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>
    );
  }

  Future<List<Game>> getUserGames(String userId) async {
    final response = await _client.get(
      Uri.parse('$baseUrl/users/$userId/games'),
      headers: await _authHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load user games: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final games = data['games'] as List<dynamic>;

    return games
        .map((item) => Game.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, String>> _authHeaders() async {
    final token = await _storage.read(key: 'access_token');

    return {
      if (token != null) 'Authorization': 'Bearer $token'
    };
  }
}