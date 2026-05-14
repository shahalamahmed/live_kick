import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/app_constants.dart';

class BackendApiClient {
  BackendApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<Map<String, dynamic>>> fetchTodayMatches() async {
    return _getList('/matches/date/${_formatDate(DateTime.now())}');
  }

  Future<List<Map<String, dynamic>>> fetchMatchesByDate(DateTime date) async {
    return _getList('/matches/date/${_formatDate(date)}');
  }

  Future<List<Map<String, dynamic>>> fetchStandings(String leagueId) async {
    return _getList('/standings/$leagueId');
  }

  Future<List<Map<String, dynamic>>> fetchHighlights() async {
    return _getList('/highlights');
  }

  Future<List<Map<String, dynamic>>> fetchStreams(String matchId) async {
    return _getList('/matches/$matchId/streams');
  }

  Future<List<Map<String, dynamic>>> _getList(String path) async {
    final http.Response response = await _client.get(Uri.parse('${AppConstants.apiBaseUrl}$path'));
    if (response.statusCode != 200) {
      throw Exception('Request failed');
    }
    final dynamic payload = jsonDecode(response.body);
    if (payload is List<dynamic>) {
      return payload.whereType<Map<String, dynamic>>().toList();
    }
    return <Map<String, dynamic>>[];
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
