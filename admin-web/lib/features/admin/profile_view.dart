import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_viewmodel.dart';
import 'admin_shell.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AuthViewModel>().profile;
    final l10n = AppLocalizations.of(context);
    return AdminShell(
      title: l10n.profile,
      selectedRoute: '/profile',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.profileTitle,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 36,
                    child: Icon(Icons.person_outline, size: 36),
                  ),
                  const SizedBox(height: 20),
                  _ProfileLine(label: l10n.profileEmail, value: profile?.email),
                  _ProfileLine(label: l10n.profileId, value: profile?.id),
                  _ProfileLine(
                    label: l10n.profileRole,
                    value: profile?.isAdmin == true
                        ? l10n.administrator
                        : l10n.user,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileLine extends StatelessWidget {
  const _ProfileLine({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          SelectableText(value ?? '-'),
        ],
      ),
    );
  }
}
