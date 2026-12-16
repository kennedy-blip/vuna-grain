import 'dart:convert';

import 'package:http/http.dart' as http;

class HomeBeaconService {
  HomeBeaconService({http.Client? client}) : _client = client ?? http.Client();

  static const projectId = '33fd3f66-2ddd-410a-bd79-877e72b58ce7';
  static const supabaseUrl = 'https://suaukmetnxjciwmejofj.supabase.co';
  static const publishableKey = 'sb_publishable_nHxMdQ3LWqSOVOjxZHDWhQ_T8f0uZO-';

  final http.Client _client;

  Future<dynamic> _rpc(String function, Map<String, dynamic> payload) async {
    final response = await _client.post(
      Uri.parse('$supabaseUrl/rest/v1/rpc/$function'),
      headers: {
        'apikey': publishableKey,
        'Content-Type': 'application/json',
      },
      body: jsonEncode(payload),
    ).timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HomeBeaconException(
        'Home Beacon request failed (${response.statusCode}). Please try again.',
      );
    }
    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }

  Future<List<Map<String, dynamic>>> fetchAnnouncements() async {
    final data = await _rpc('home_beacon_public_feed', {
      'p_project_id': projectId,
    });
    if (data is! List) return const [];
    return data.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
  }

  Future<Map<String, dynamic>> fetchConfig() async {
    final data = await _rpc('home_beacon_public_config', {
      'p_project_id': projectId,
    });
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is List && data.isNotEmpty && data.first is Map) {
      return Map<String, dynamic>.from(data.first as Map);
    }
    return const {};
  }

  Future<bool> submitFeedback({
    required String category,
    required String message,
    required String senderName,
  }) async {
    final data = await _rpc('home_beacon_submit_feedback', {
      'p_project_id': projectId,
      'p_category': category,
      'p_message': message,
      'p_sender_name': senderName,
      'p_website': '',
    });
    return data == true;
  }

  void close() => _client.close();
}

class HomeBeaconException implements Exception {
  const HomeBeaconException(this.message);
  final String message;

  @override
  String toString() => message;
}
