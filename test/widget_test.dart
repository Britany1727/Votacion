import 'package:flutter_test/flutter_test.dart';
import 'package:repaso_prueba/main.dart';

void main() {
  testWidgets('App loads auth screen', (WidgetTester tester) async {
    await tester.pumpWidget(const TrepApp());
    expect(find.text('TREP - Inicio Sesión'), findsOneWidget);
  });
}
