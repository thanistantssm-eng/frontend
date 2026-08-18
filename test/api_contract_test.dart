import 'package:flutter_test/flutter_test.dart';
import 'package:whileaway/data/api_endpoints.dart';

void main() {
  test('frozen backend route manifest is embedded without loss', () {
    expect(FrozenApiContract.routeCount, 109);
    expect(FrozenApiContract.routes.length, FrozenApiContract.routeCount);
    expect(FrozenApiContract.sha256, 'ecc306315fe3ba68fe00e6ef6d673d3b40b85a6b90fad44151fca268d07489b8');
    expect(FrozenApiContract.routes.every((route) => route.path.startsWith('/api/v1')), isTrue);
  });
}
