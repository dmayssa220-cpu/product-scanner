import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'paginated_viewmodel.dart';

class PaginatedList<T> extends StatelessWidget {
  const PaginatedList({
    super.key,
    required this.viewModel,
    required this.itemBuilder,
  });

  final PaginatedViewModel<T> viewModel;
  final Widget Function(BuildContext, T) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (viewModel.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(viewModel.error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => viewModel.load(
                page: viewModel.page,
                query: viewModel.query,
              ),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ],
        ),
      );
    }
    if (viewModel.items.isEmpty) {
      return Center(child: Text(l10n.noResults));
    }

    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            itemCount: viewModel.items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) =>
                itemBuilder(context, viewModel.items[index]),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: l10n.previousPage,
              onPressed: viewModel.page > 1
                  ? () => viewModel.load(
                        page: viewModel.page - 1,
                        query: viewModel.query,
                      )
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Text(l10n.pageIndicator(viewModel.page, viewModel.pageCount)),
            IconButton(
              tooltip: l10n.nextPage,
              onPressed: viewModel.page < viewModel.pageCount
                  ? () => viewModel.load(
                        page: viewModel.page + 1,
                        query: viewModel.query,
                      )
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }
}
