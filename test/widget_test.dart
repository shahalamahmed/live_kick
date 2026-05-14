import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:live_kick/app.dart';

void main() {
  testWidgets('app boots', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: FootballStreamApp(),
      ),
    );

    await tester.pump();

    expect(find.text('Live Kick'), findsWidgets);
  });
}
