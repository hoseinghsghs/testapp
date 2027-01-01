import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/core/utils/api_response_parser.dart';

void main() {
  group('extractApiRows', () {
    test('reads a plain data list', () {
      final rows = extractApiRows({
        'data': [
          {'id': 1},
          {'id': 2},
        ],
      });

      expect(rows, hasLength(2));
      expect(rows.first['id'], 1);
    });

    test('reads Laravel paginator data nested under data', () {
      final rows = extractApiRows({
        'current_page': 1,
        'data': {
          'data': [
            {'id': 15},
            {'id': 16},
          ],
          'total': 2,
        },
      });

      expect(rows, hasLength(2));
      expect(rows.last['id'], 16);
    });

    test('returns an empty list for an unexpected response', () {
      expect(extractApiRows({'message': 'ok'}), isEmpty);
    });
  });
}
