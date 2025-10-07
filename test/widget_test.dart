import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('placeholder smoke test', (tester) async {
    // Ensures the Flutter test environment is wired up without bootstrapping the full app.
    expect(1 + 1, equals(2));
  });
}
