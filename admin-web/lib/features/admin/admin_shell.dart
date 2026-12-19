import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/language_selector.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_viewmodel.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({
    super.key,
    required this.title,
    required this.selectedRoute,
    required this.content,
  });

  final String title;
  final String selectedRoute;
  final Widget content;

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthViewModel>().logout();
    if (context.mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final email = auth.profile?.email ?? '';
    return LayoutBuilder(
      builder: (context, constraints) {
        final contentArea = Padding(
          padding: const EdgeInsets.all(24),
          child: content,
        );
        if (constraints.maxWidth >= 900) {
          return Scaffold(
            body: Row(
              children: [
                _AdminNavigation(
                  email: email,
                  selectedRoute: selectedRoute,
                  onLogout: () => _logout(context),
                ),
                Expanded(child: contentArea),
              ],
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(title)),
          drawer: _AdminDrawer(
            email: email,
            selectedRoute: selectedRoute,
            onLogout: () => _logout(context),
          ),
          body: contentArea,
        );
      },
    );
  }
}

class _AdminNavigation extends StatelessWidget {
  const _AdminNavigation({
    required this.email,
    required this.selectedRoute,
    required this.onLogout,
  });

  final String email;
  final String selectedRoute;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: SizedBox(
        width: 260,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Product Scanner',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              _NavigationItems(selectedRoute: selectedRoute),
              const Spacer(),
              Text(email, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 8),
              const LanguageSelector(),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout),
                label: Text(l10n.logout),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminDrawer extends StatelessWidget {
  const _AdminDrawer({
    required this.email,
    required this.selectedRoute,
    required this.onLogout,
  });

  final String email;
  final String selectedRoute;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Product Scanner',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            _NavigationItems(selectedRoute: selectedRoute),
            const Spacer(),
            Text(email),
            const SizedBox(height: 8),
            const LanguageSelector(),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onLogout,
              icon: const Icon(Icons.logout),
              label: Text(AppLocalizations.of(context).logout),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavigationItems extends StatelessWidget {
  const _NavigationItems({required this.selectedRoute});

  final String selectedRoute;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        _NavItem(
          route: '/dashboard',
          label: l10n.dashboard,
          icon: Icons.dashboard_outlined,
          selected: selectedRoute == '/dashboard',
        ),
        _NavItem(
          route: '/products',
          label: l10n.products,
          icon: Icons.inventory_2_outlined,
          selected: selectedRoute == '/products',
        ),
        _NavItem(
          route: '/users',
          label: l10n.users,
          icon: Icons.people_outline,
          selected: selectedRoute == '/users',
        ),
        _NavItem(
          route: '/submissions',
          label: l10n.submissions,
          icon: Icons.assignment_outlined,
          selected: selectedRoute == '/submissions',
        ),
        _NavItem(
          route: '/profile',
          label: l10n.profile,
          icon: Icons.account_circle_outlined,
          selected: selectedRoute == '/profile',
        ),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.route,
    required this.label,
    required this.icon,
    required this.selected,
  });

  final String route;
  final String label;
  final IconData icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      selected: selected,
      onTap: () {
        if (Scaffold.of(context).isDrawerOpen) {
          Navigator.of(context).pop();
        }
        context.go(route);
      },
    );
  }
}
