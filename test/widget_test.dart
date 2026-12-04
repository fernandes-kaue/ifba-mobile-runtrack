import 'package:flutter_test/flutter_test.dart';
import 'package:runtrack/main.dart';

void main() {
  testWidgets('Smoke test de inicializacao do aplicativo', (WidgetTester tester) async {
    await tester.pumpWidget(const RunTrack());
    await tester.pump(const Duration(milliseconds: 100));
    // Drena qualquer timer residual do toast
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(find.byType(RunTrack), findsOneWidget);
  });
}
