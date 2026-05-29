import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wortschatz/app.dart';
import 'package:wortschatz/core/router/app_router.dart';

void main() {
  testWidgets('Wortschatz app renders onboarding', (tester) async {
    final router = buildRouter(initialLocation: '/onboarding');

    await tester.pumpWidget(
      ProviderScope(
        child: WortschatzApp(router: router),
      ),
    );
    await tester.pump();

    expect(find.text('Wortschatz'), findsOneWidget);
  });
}
