import 'package:flutter_test/flutter_test.dart';
import 'package:whileaway/core/utils/json_utils.dart';

void main() {
  test('safe JSON coercion never exposes bad casts to UI', () {
    expect(text(null, fallback: 'safe'), 'safe');
    expect(integer('12'), 12);
    expect(boolean('true'), true);
    expect(asMap(null), isEmpty);
    expect(mapList([{'id': 1}, {'id': 2}]).length, 2);
  });
}
