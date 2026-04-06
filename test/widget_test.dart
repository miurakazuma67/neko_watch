import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neko_watch/main.dart';

void main() {
  testWidgets('App starts with model setup screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: NekoWatchApp()));
    expect(find.text('NekoWatch'), findsOneWidget);
  });
}
