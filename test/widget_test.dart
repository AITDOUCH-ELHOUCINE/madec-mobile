import 'package:flutter_test/flutter_test.dart';
import 'package:my_madec/core/di/service_locator.dart';
import 'package:my_madec/main.dart';

void main() {
  testWidgets('App boots with providers', (WidgetTester tester) async {
    ServiceLocator.init();
    await tester.pumpWidget(const MyMadecApp());
    await tester.pump();

    expect(find.byType(MyMadecApp), findsOneWidget);
  });
}
