import 'package:flutter_test/flutter_test.dart';
import 'package:basheer_flutter_my_first_app/main.dart';

void main() {
  testWidgets('LibraryNavigationApp builds HomeScreen smoke test',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LibraryNavigationApp());
    await tester.pumpAndSettle();

    expect(find.byType(LibraryNavigationApp), findsOneWidget);
  });
}