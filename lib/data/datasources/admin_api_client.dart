import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/app_constants.dart';
import '../../domain/entities/stream_type.dart';

class AdminApiClient {
  AdminApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<void> createStream({
    required String adminToken,
    required String matchId,
    required String label,
    required String url,
    required StreamType type,
    required String quality,
    required int priority,
    String? referer,
    String? userAgent,
  }) async {
    final http.Response response = await _client.post(
      Uri.parse('${AppConstants.apiBaseUrl}/admin/matches/$matchId/streams'),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'x-admin-token': adminToken,
      },
      body: jsonEncode(
        <String, dynamic>{
          'label': label,
          'url': url,
          'type': type == StreamType.embed ? 'embed' : 'm3u8',
          'quality': quality,
          'priority': priority,
          'referer': referer,
          'userAgent': userAgent,
        },
      ),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to create stream');
    }
  }

  Future<void> updateStream({
    required String adminToken,
    required String streamId,
    required String label,
    required String url,
    required StreamType type,
    required String quality,
    required int priority,
    String? referer,
    String? userAgent,
    required bool isAvailable,
  }) async {
    final http.Response response = await _client.patch(
      Uri.parse('${AppConstants.apiBaseUrl}/admin/streams/$streamId'),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'x-admin-token': adminToken,
      },
      body: jsonEncode(
        <String, dynamic>{
          'label': label,
          'url': url,
          'type': type == StreamType.embed ? 'embed' : 'm3u8',
          'quality': quality,
          'priority': priority,
          'referer': referer,
          'userAgent': userAgent,
          'isAvailable': isAvailable,
        },
      ),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to update stream');
    }
  }

  Future<void> deleteStream({
    required String adminToken,
    required String streamId,
  }) async {
    final http.Response response = await _client.delete(
      Uri.parse('${AppConstants.apiBaseUrl}/admin/streams/$streamId'),
      headers: <String, String>{
        'x-admin-token': adminToken,
      },
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to delete stream');
    }
  }

  Future<Map<String, dynamic>> syncFixtures({
    required String adminToken,
    required DateTime date,
  }) async {
    final http.Response response = await _client.post(
      Uri.parse('${AppConstants.apiBaseUrl}/admin/sync/fixtures'),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'x-admin-token': adminToken,
      },
      body: jsonEncode(<String, dynamic>{
        'date': _formatDate(date),
      }),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to sync fixtures');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> syncStandings({
    required String adminToken,
    required String leagueId,
    required String season,
  }) async {
    final http.Response response = await _client.post(
      Uri.parse('${AppConstants.apiBaseUrl}/admin/sync/standings'),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'x-admin-token': adminToken,
      },
      body: jsonEncode(<String, dynamic>{
        'leagueId': leagueId,
        'season': season,
      }),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to sync standings');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  void dispose() {
    _client.close();
  }

  String _formatDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
