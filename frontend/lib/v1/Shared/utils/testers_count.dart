import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:chronon/v1/Shared/config/api_config.dart';

Future<int> fetchRegisteredCount() async {
  final uri = Uri.parse('https://chronon-backend.vercel.app/api/v1/statistics/testers_count');
  final response = await http.get(uri);

  if (response.statusCode == 200) {
    final decoded = jsonDecode(response.body);

    if (decoded is Map<String, dynamic> && decoded['count'] is int) {
      return decoded['count'] as int;
    }

    throw const FormatException('Unexpected response format');
  } else {
    throw Exception('Failed to load count (${response.statusCode})');
  }
}