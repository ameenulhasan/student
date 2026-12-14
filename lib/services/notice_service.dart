import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:student/models/notice_model.dart';

/// Fetches school notices / circulars from the public JSONPlaceholder API.
class NoticeService {
  NoticeService({http.Client? client}) : _client = client ?? http.Client();

  static final Uri noticesEndpoint = Uri.parse(
    'https://jsonplaceholder.typicode.com/posts?_limit=6',
  );

  final http.Client _client;

  /// Fetches the list of [NoticeModel] items from [noticesEndpoint].
  Future<List<NoticeModel>> fetchNotices() async {
    final response = await _client.get(noticesEndpoint);
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load notices (HTTP ${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Expected a JSON array of notices.');
    }

    return decoded
        .map((item) => NoticeModel.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }
}
