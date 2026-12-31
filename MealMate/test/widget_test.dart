import 'package:flutter_test/flutter_test.dart';
import 'package:meal_mate/main.dart';

void main() {
  testWidgets('Renders Meal Mate sign-in screen and toggles register mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MealMateApp());

    expect(find.text('Meal Mate'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    await tester.tap(find.text('New to Meal Mate? Create Account'));
    await tester.pump();

    expect(find.text('Display Name'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
  });
}
