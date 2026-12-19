import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models/admin_list_models.dart';
import '../../data/repositories/admin_repository.dart';
import '../../l10n/app_localizations.dart';
import 'admin_shell.dart';
import 'paginated_list.dart';
import 'paginated_viewmodel.dart';

class ProductsView extends StatefulWidget {
  const ProductsView({super.key});

  @override
  State<ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<ProductsView> {
  final _searchController = TextEditingController();
  late final PaginatedViewModel<AdminProduct> _viewModel;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final repository = context.read<AdminRepository>();
    _viewModel = PaginatedViewModel(
      (page, query) => repository.loadProducts(page: page, query: query),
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
      title: l10n.products,
      selectedRoute: '/products',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.products,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: l10n.searchProduct,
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
              builder: (context, _) => PaginatedList<AdminProduct>(
                viewModel: _viewModel,
                itemBuilder: (context, product) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.inventory_2_outlined),
                    title: Text(product.name),
                    subtitle: Text(
                      [
                        if (product.brand != null) product.brand!,
                        if (product.category != null) product.category!,
                        if (product.barcode != null)
                          l10n.barcode(product.barcode!),
                      ].join(' • '),
                    ),
                    trailing: Text(product.source),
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
