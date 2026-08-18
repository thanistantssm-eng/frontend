import 'package:flutter_test/flutter_test.dart';
import 'package:whileaway/app/route_names.dart';

void main() {
  test('hierarchy exposes exactly 93 unique screens/sheets/system states', () {
    expect(WaRoutes.all.length, 93);
    expect(WaRoutes.all.toSet().length, 93);
  });
}
