import 'package:flutter_test/flutter_test.dart';
import 'package:almnest_app/main.dart';

void main() {
  testWidgets('AImNest launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const AlmNestApp());

    expect(find.byType(AlmNestApp), findsOneWidget);
  });
}
