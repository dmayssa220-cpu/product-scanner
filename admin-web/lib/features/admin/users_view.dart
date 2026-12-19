import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models/admin_list_models.dart';
import '../../data/repositories/admin_repository.dart';
import '../../l10n/app_localizations.dart';
import 'admin_shell.dart';
import 'paginated_list.dart';
import 'paginated_viewmodel.dart';

class UsersView extends StatefulWidget {
  const UsersView({super.key});

  @override
  State<UsersView> createState() => _UsersViewState();
}

class _UsersViewState extends State<UsersView> {
  final _searchController = TextEditingController();
  late final PaginatedViewModel<AdminUser> _viewModel;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final repository = context.read<AdminRepository>();
    _viewModel = PaginatedViewModel(
      (page, query) => repository.loadUsers(page: page, query: query),
    );
    _initialized = true;
    _viewModel.load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_initialized) _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return AdminShell(
      title: l10n.users,
      selectedRoute: '/users',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.users,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: l10n.searchUser,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onSubmitted: (value) =>
                      _viewModel.load(page: 1, query: value),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: () => _viewModel.load(
                  page: 1,
                  query: _searchController.text,
                ),
                child: Text(l10n.search),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: AnimatedBuilder(
              animation: _viewModel,
              builder: (context, _) => PaginatedList<AdminUser>(
                viewModel: _viewModel,
                itemBuilder: (context, user) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(user.email),
                    subtitle: Text(
                      user.createdAt == null
                          ? 'Utilisateur'
                          : l10n.registeredOn(user.createdAt!),
                    ),
                    trailing: Chip(
                      label: Text(
                        user.isAdmin ? l10n.administrator : l10n.user,
                      ),
                      avatar: Icon(
                        user.isAdmin
                            ? Icons.admin_panel_settings
                            : Icons.person_outline,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
