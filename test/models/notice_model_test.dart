import 'package:flutter_test/flutter_test.dart';
import 'package:student/models/notice_model.dart';

void main() {
  group('NoticeModel', () {
    test('maps id, title, and body from JSON and back', () {
      final notice = NoticeModel.fromJson(<String, dynamic>{
        'userId': 1,
        'id': 3,
        'title': 'Annual Sports Day',
        'body': 'Sports Day will be held next Friday at 9:00 AM.',
      });

      expect(notice.id, 3);
      expect(notice.title, 'Annual Sports Day');
      expect(notice.body, 'Sports Day will be held next Friday at 9:00 AM.');
      expect(NoticeModel.fromJson(notice.toJson()), notice);
    });
  });
}
