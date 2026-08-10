// Smoke test for the Cureo app shell.
//
// The default Flutter counter template test was left in place after the
// app was built out and no longer matched it: MyApp reads UserProvider
// via Provider.of in its build method, so pumping it without the same
// MultiProvider main() wraps it in throws a ProviderNotFoundException,
// and there is no counter/'+' button anywhere in this app.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cureo/main.dart';
import 'package:cureo/providers/notification_provider.dart';
import 'package:cureo/providers/user_provider.dart';

void main() {
  testWidgets('Signed-out user lands on the entry page', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (context) => UserProvider()),
          ChangeNotifierProvider(create: (context) => NotificationProvider()),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Welcome to Cureo!'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
