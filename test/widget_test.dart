import 'package:flutter_test/flutter_test.dart';
import 'package:power_house/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PowerHouseApp());
    expect(find.byType(PowerHouseApp), findsOneWidget);
  });
}
