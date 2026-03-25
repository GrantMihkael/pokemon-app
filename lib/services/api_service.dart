import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  ApiService({required this.baseUrl});

  final String baseUrl;

  bool get isBaseUrlConfigured {
    final value = baseUrl.trim().toLowerCase();
    return value.isNotEmpty && !value.contains('your_ec2_public_ip_or_domain');
  }

  Map<String, dynamic> _configError() {
    return {
      'success': false,
      'message': 'Set your real server URL in lib/config.dart (AppConfig.baseUrl).',
    };
  }

  Uri _uri(String endpoint) => Uri.parse('$baseUrl/$endpoint');

  Map<String, dynamic> _decodeBody(http.Response response) {
    try {
      final parsed = jsonDecode(response.body);
      if (parsed is Map<String, dynamic>) {
        return parsed;
      }
      return {'success': false, 'message': 'Invalid API format: expected JSON object.'};
    } catch (_) {
      return {
        'success': false,
        'message': 'Server returned non-JSON response (HTTP ${response.statusCode}).',
      };
    }
  }

  Future<Map<String, dynamic>> _post(String endpoint, Map<String, dynamic> body) async {
    if (!isBaseUrlConfigured) {
      return _configError();
    }
    try {
      final response = await http.post(
        _uri(endpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      final decoded = _decodeBody(response);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        decoded['success'] = false;
        decoded['message'] = decoded['message'] ?? 'HTTP error ${response.statusCode}';
      }
      return decoded;
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  Future<Map<String, dynamic>> _get(String endpoint) async {
    if (!isBaseUrlConfigured) {
      return _configError();
    }
    try {
      final response = await http.get(_uri(endpoint));

      final decoded = _decodeBody(response);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        decoded['success'] = false;
        decoded['message'] = decoded['message'] ?? 'HTTP error ${response.statusCode}';
      }
      return decoded;
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Feature A
  Future<Map<String, dynamic>> register({
    required String playerName,
    required String username,
    required String password,
  }) {
    return _post('register.php', {
      'player_name': playerName,
      'username': username,
      'password': password,
    });
  }

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) {
    return _post('login.php', {
      'username': username,
      'password': password,
    });
  }

  Future<Map<String, dynamic>> playersRead() => _get('players_read.php');

  Future<Map<String, dynamic>> playersUpdate({
    required int playerId,
    required String playerName,
    required String username,
    String? newPassword,
  }) {
    return _post('players_update.php', {
      'player_id': playerId,
      'player_name': playerName,
      'username': username,
      'new_password': newPassword,
    });
  }

  Future<Map<String, dynamic>> playersDelete({required int playerId}) {
    return _post('players_delete.php', {'player_id': playerId});
  }

  // Feature B
  Future<Map<String, dynamic>> monstersCreate({
    required String monsterName,
    required String type,
    required double latitude,
    required double longitude,
    required double radius,
    required String picture,
  }) {
    return _post('monsters_create.php', {
      'monster_name': monsterName,
      'monster_type': type,
      'spawn_latitude': latitude,
      'spawn_longitude': longitude,
      'spawn_radius_meters': radius,
      'picture_url': picture,
    });
  }

  Future<Map<String, dynamic>> monstersRead() => _get('monsters_read.php');

  Future<Map<String, dynamic>> monstersUpdate({
    required int monsterId,
    required String monsterName,
    required String type,
    required double latitude,
    required double longitude,
    required double radius,
    required String picture,
  }) {
    return _post('monsters_update.php', {
      'monster_id': monsterId,
      'monster_name': monsterName,
      'monster_type': type,
      'spawn_latitude': latitude,
      'spawn_longitude': longitude,
      'spawn_radius_meters': radius,
      'picture_url': picture,
    });
  }

  Future<Map<String, dynamic>> monstersDelete({required int monsterId}) {
    return _post('monsters_delete.php', {'monster_id': monsterId});
  }

  // Feature C
  Future<Map<String, dynamic>> catchMonster({
    required int playerId,
    required double latitude,
    required double longitude,
  }) {
    return _post('catch_monster.php', {
      'player_id': playerId,
      'latitude': latitude,
      'longitude': longitude,
    });
  }

  // Feature D
  Future<Map<String, dynamic>> leaderboard() => _get('leaderboard.php');

  // Feature E
  Future<Map<String, dynamic>> ec2Start() => _post('ec2_start.php', {});

  Future<Map<String, dynamic>> ec2Stop() => _post('ec2_stop.php', {});

  Future<Map<String, dynamic>> ec2Status() => _get('ec2_status.php');
}
