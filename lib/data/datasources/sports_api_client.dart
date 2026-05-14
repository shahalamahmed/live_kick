import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/app_constants.dart';

class SportsApiClient {
  SportsApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<Map<String, dynamic>>> fetchEventsByDate(DateTime date) async {
    final Uri uri = Uri.parse('${AppConstants.apiBaseUrl}/eventsday.php?d=${_formatDate(date)}&s=Soccer');
    final http.Response response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load matches');
    }
    final Map<String, dynamic> data = jsonDecode(response.body) as Map<String, dynamic>;
    final List<dynamic> items = data['events'] as List<dynamic>? ?? <dynamic>[];
    return items.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<Map<String, dynamic>>> fetchStandings(String leagueId) async {
    final Uri uri = Uri.parse(
      '${AppConstants.apiBaseUrl}/lookuptable.php?l=$leagueId&s=${AppConstants.currentSeason}',
    );
    final http.Response response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load standings');
    }
    final Map<String, dynamic> data = jsonDecode(response.body) as Map<String, dynamic>;
    final List<dynamic> items = data['table'] as List<dynamic>? ?? <dynamic>[];
    return items.whereType<Map<String, dynamic>>().toList();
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
