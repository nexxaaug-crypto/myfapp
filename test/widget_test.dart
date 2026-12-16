import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myshop/app.dart';
import 'package:myshop/core/config/app_config.dart';
import 'package:myshop/providers/app_providers.dart';

void main() {
  testWidgets('App renders splash then home', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    const config = AppConfig(supabaseUrl: '', supabaseAnonKey: '');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appConfigProvider.overrideWithValue(config),
        ],
        child: const MyShopApp(),
      ),
    );

    // Splash visible
    expect(find.text('MyShop'), findsWidgets);
    expect(find.text('Shop smart. Live better.'), findsOneWidget);

    // Let splash timer finish and navigate
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pumpAndSettle();

    // Home visible
    expect(find.text('Find what you love'), findsOneWidget);
    expect(find.text('Categories'), findsWidgets);
  });
}
