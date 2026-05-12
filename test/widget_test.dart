import 'package:flutter_test/flutter_test.dart';
import 'package:ai_meal_planner/main.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('App shows meal cards and nutrient input fields', (WidgetTester tester) async {
    // Set a large surface size to avoid scrolling issues in tests
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const MyApp());

    // Verify Meal Cards
    expect(find.text('Breakfast'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Dinner'), findsOneWidget);

    // Verify Nutrient Fields (using find.widgetWithText to be more specific)
    expect(find.text('Protein (g)'), findsOneWidget);
    expect(find.text('Carbs (g)'), findsOneWidget);
    expect(find.text('Calories'), findsOneWidget);

    // Verify Button
    expect(find.text('Plan Meals'), findsOneWidget);
    
    // Reset view size
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
