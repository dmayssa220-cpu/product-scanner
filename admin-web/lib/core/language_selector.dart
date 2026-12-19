import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import 'locale_controller.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LocaleController>();
    final l10n = AppLocalizations.of(context);
    return DropdownButtonFormField<Locale>(
      initialValue: controller.locale,
      decoration: InputDecoration(
        labelText: l10n.language,
        prefixIcon: const Icon(Icons.language),
      ),
      items: [
        DropdownMenuItem(value: const Locale('fr'), child: Text(l10n.french)),
        DropdownMenuItem(value: const Locale('en'), child: Text(l10n.english)),
        DropdownMenuItem(value: const Locale('ar'), child: Text(l10n.arabic)),
      ],
      onChanged: (locale) {
        if (locale != null) controller.setLocale(locale);
      },
    );
  }
}
