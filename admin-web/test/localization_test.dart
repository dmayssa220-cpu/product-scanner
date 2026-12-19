import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_scanner_admin/core/locale_controller.dart';
import 'package:product_scanner_admin/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Arabic localization is available', () async {
    final localizations = await AppLocalizations.delegate.load(
      const Locale('ar'),
    );

    expect(localizations.dashboard, 'لوحة التحكم');
    expect(localizations.products, 'المنتجات');
  });

  test('Saved locale is restored', () async {
    SharedPreferences.setMockInitialValues({'admin_locale': 'ar'});

    final controller = await LocaleController.load();

    expect(controller.locale, const Locale('ar'));
  });
}
