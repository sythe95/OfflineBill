import 'package:flutter_test/flutter_test.dart';
import 'package:offline_bill/core/ids/id_generator.dart';

void main() {
  group('UuidGenerator', () {
    const generator = UuidGenerator();

    test('generates valid UUID v4 string', () {
      final id = generator.newId();
      expect(id, isNotEmpty);
      expect(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          caseSensitive: false,
        ).hasMatch(id),
        isTrue,
      );
    });

    test('generates distinct IDs on consecutive calls', () {
      final id1 = generator.newId();
      final id2 = generator.newId();
      expect(id1, isNot(equals(id2)));
    });
  });
}
