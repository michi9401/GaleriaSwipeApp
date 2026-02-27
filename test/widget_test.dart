import 'package:flutter_test/flutter_test.dart';
import 'package:galeria_swipe_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const GaleriaSwipeApp());
    expect(find.byType(GaleriaSwipeApp), findsOneWidget);
  });
}