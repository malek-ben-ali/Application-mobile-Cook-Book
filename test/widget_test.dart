import 'package:flutter_test/flutter_test.dart';
import 'package:cookbook/main.dart';

void main() {
  testWidgets('CookBook app starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const CookBookApp());

    expect(find.text('CookBook'), findsOneWidget);
  });
}
