import 'package:dashboard_adsm/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('dashboard renders primary sections', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Top Rating\nProject'), findsOneWidget);
    expect(find.text('All Projects'), findsOneWidget);
    expect(find.text('Top Creators'), findsOneWidget);
  });
}
