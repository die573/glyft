import 'package:flutter_test/flutter_test.dart';
import 'package:glyft/app/app.dart';

void main() {
  testWidgets('launches the Glyft home screen', (tester) async {
    await tester.pumpWidget(const GlyftApp());
    await tester.pumpAndSettle();

    expect(find.text('Glyft'), findsOneWidget);
    expect(find.text('Open Markdown file'), findsOneWidget);
    expect(find.text('Recent documents'), findsOneWidget);
  });
}
