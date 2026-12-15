// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:vimand/main.dart';

void main() {
  testWidgets('VimandApp renders dashboard smoke test', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const VimandApp());
    expect(find.text('ویمند (VimanD)'), findsOneWidget);
  });
}
