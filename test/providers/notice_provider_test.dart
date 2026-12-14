import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:student/providers/notice_provider.dart';
import 'package:student/services/notice_service.dart';

void main() {
  group('NoticeService & NoticeProvider', () {
    test('fetches up to 6 notices from the JSONPlaceholder endpoint', () async {
      late Uri requestedUri;
      final client = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode(<Map<String, dynamic>>[
            <String, dynamic>{
              'id': 1,
              'title': 'Holiday Circular',
              'body': 'School closed on Monday.',
            },
            <String, dynamic>{
              'id': 2,
              'title': 'PTM Schedule',
              'body': 'Parents meeting at 10 AM.',
            },
          ]),
          200,
        );
      });

      final provider = NoticeProvider(service: NoticeService(client: client));
      await provider.loadNotices();

      expect(
        requestedUri.toString(),
        'https://jsonplaceholder.typicode.com/posts?_limit=6',
      );
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.notices.length, 2);
      expect(provider.notices.first.id, 1);
      expect(provider.notices.first.title, 'Holiday Circular');
      expect(provider.notices.first.body, 'School closed on Monday.');
    });

    test('captures error message on HTTP failure and recovers on refresh', () async {
      var shouldFail = true;
      final client = MockClient((request) async {
        if (shouldFail) {
          return http.Response('Server error', 500);
        }
        return http.Response(
          jsonEncode(<Map<String, dynamic>>[
            <String, dynamic>{
              'id': 6,
              'title': 'Exam Timetable',
              'body': 'Final exams start March 10.',
            },
          ]),
          200,
        );
      });

      final provider = NoticeProvider(service: NoticeService(client: client));
      await provider.loadNotices();

      expect(provider.notices, isEmpty);
      expect(provider.errorMessage, contains('500'));

      shouldFail = false;
      await provider.refreshNotices();

      expect(provider.errorMessage, isNull);
      expect(provider.notices.length, 1);
      expect(provider.notices.single.title, 'Exam Timetable');
    });
  });
}
