// ignore_for_file: deprecated_member_use
// This test intentionally exercises Flutter SDK Material widgets alongside
// material_ui widgets; SDK MaterialApp still needs the SDK delegates.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart' as sdk;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:shared_preferences/shared_preferences.dart';

import 'utils/test_asset_loaders.dart';

void main() async {
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();

  testWidgets('exposes SDK and material_ui MaterialLocalizations', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(EasyLocalization(
        path: 'path',
        supportedLocales: const [sdk.Locale('de')],
        assetLoader: const JsonAssetLoader(),
        child: sdk.Builder(
          builder: (context) => sdk.MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: sdk.Builder(
              builder: (context) {
                expect(sdk.MaterialLocalizations.of(context), isNotNull);
                expect(mui.MaterialLocalizations.of(context), isNotNull);
                return const sdk.SizedBox.shrink();
              },
            ),
          ),
        ),
      ));
      await tester.idle();
      await tester.pump();
    });
  });
}
