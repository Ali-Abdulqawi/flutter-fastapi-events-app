import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/event.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class ApiService {
  final http.Client _client;
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  static const _timeout = Duration(seconds: 15);

  Future<List<Event>> fetchEvents({String? query}) async {
    final uri = Uri.parse('$apiBaseUrl/events').replace(
      queryParameters: (query != null && query.isNotEmpty) ? {'q': query} : null,
    );
    try {
      final res = await _client.get(uri).timeout(_timeout);
      if (res.statusCode != 200) {
        throw ApiException('Server error (${res.statusCode})');
      }
      // utf8.decode keeps Arabic text correct.
      final List<dynamic> data = jsonDecode(utf8.decode(res.bodyBytes));
      return data.map((e) => Event.fromJson(e as Map<String, dynamic>)).toList();
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'Could not reach the server. Check that the API is running at $apiBaseUrl',
      );
    }
  }

  Future<Event> createEvent({
    required String title,
    required String description,
    required String location,
    required DateTime date,
  }) async {
    final res = await _client
        .post(
          Uri.parse('$apiBaseUrl/events'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(Event.toCreateJson(
            title: title,
            description: description,
            location: location,
            date: date,
          )),
        )
        .timeout(_timeout);
    if (res.statusCode != 201) {
      throw ApiException('Could not create event (${res.statusCode})');
    }
    return Event.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
  }
}
