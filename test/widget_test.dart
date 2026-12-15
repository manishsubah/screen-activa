import 'package:flutter_test/flutter_test.dart';
import 'package:screen_activa/main.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Screen Activa'), findsOneWidget);
  });
}
