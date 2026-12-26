import 'package:material_ui/material_ui.dart';
import 'package:product_scanner/data/repositories/favorites_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';
import '../../widgets/product_tile.dart';
import 'product_viewmodel.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/share_formatter.dart';
import '../../widgets/score_radar.dart';

class ProductView extends StatelessWidget {
  const ProductView({super.key, required this.productId, this.initialProduct});
  final String productId;
  final Product? initialProduct;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProductViewModel(
        context.read<ProductRepository>(),
        initialProduct: initialProduct,
      )..load(productId),
      child: Consumer<ProductViewModel>(
        builder: (context, vm, _) {
          if (vm.loading) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }
          if (vm.error != null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Produit')),
              body: Center(child: Text(vm.error!)),
            );
          }
          final p = vm.product!;
          return Scaffold(
            appBar: AppBar(
              title: Text(p.name),
              actions: [
                _FavoriteButton(productId: p.id),
                IconButton(
                  icon: const Icon(Icons.share_outlined),
                  tooltip: 'Partager',
                  onPressed: () => Share.share(
                    formatProductShareMessage(p),
                    subject: 'Product Scanner — ${p.name}',
                  ),
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (p.score != null)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 600;
                      final radar =
                          ScoreRadar(score: p.score!, size: isWide ? 240 : 200);
                      final card = _ScoreCard(score: p.score);
                      return isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(child: card),
                                const SizedBox(width: 16),
                                radar,
                              ],
                            )
                          : Column(
                              children: [
                                card,
                                const SizedBox(height: 16),
                                radar
                              ],
                            );
                    },
                  ),
                if (p.score?.explanation != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: _ScoreExplanationCard(
                      explanation: p.score!.explanation!,
                    ),
                  ),
                if (p.source == 'openfoodfacts')
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Icon(Icons.public,
                            size: 14,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(
                          'Données Open Food Facts',
                          style: TextStyle(
                            fontSize: 12,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                _InfoRow(label: 'Marque', value: p.brand ?? '—'),
                _InfoRow(label: 'Catégorie', value: p.category ?? '—'),
                _InfoRow(label: 'Code-barres', value: p.barcode ?? '—'),
                if (p.processingLevel != null)
                  _InfoRow(
                      label: 'Niveau de transformation (NOVA)',
                      value: '${p.processingLevel}'),
                const SizedBox(height: 24),
                if (p.compatibility != null)
                  _CompatibilityCard(
                    compatibility: p.compatibility!,
                  ),
                if (p.compatibility != null) const SizedBox(height: 16),
                if (p.ingredients.isNotEmpty) ...[
                  const Text('Ingrédients',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...p.ingredients.map((i) => Text('• $i')),
                ],
                if (p.warnings.isNotEmpty)
                  Column(
                    children: p.warnings
                        .map((w) => Card(
                              color: Colors.red.shade50,
                              child: ListTile(
                                leading: const Icon(Icons.warning_amber_rounded,
                                    color: Colors.red),
                                title: Text(w.message,
                                    style: const TextStyle(color: Colors.red)),
                                subtitle: w.matched == null
                                    ? null
                                    : Text('Ingrédient détecté : ${w.matched}'),
                              ),
                            ))
                        .toList(),
                  ),
                if (p.warnings.isNotEmpty) const SizedBox(height: 16),
                const SizedBox(height: 32),
                FutureBuilder<List<Product>>(
                  future:
                      context.read<ProductRepository>().findAlternatives(p.id),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Text(
                        'Impossible de charger les alternatives : ${snapshot.error}',
                      );
                    }
                    final alternatives = snapshot.data ?? const <Product>[];
                    if (alternatives.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Alternatives mieux notées',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...alternatives.map(
                          (alternative) => ProductTile(product: alternative),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _openComparePicker(context, p),
              icon: const Icon(Icons.compare_arrows),
              label: const Text('Comparer'),
            ),
          );
        },
      ),
    );
  }
}

Future<void> _openComparePicker(
  BuildContext context,
  Product current,
) async {
  final favorites = await context.read<FavoritesRepository>().list();
  if (!context.mounted) return;
  final candidate = await showModalBottomSheet<Product>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: favorites.length <= 1
          ? const Padding(
              padding: EdgeInsets.all(24),
              child:
                  Text('Ajoutez un autre produit aux favoris pour comparer.'),
            )
          : ListView(
              shrinkWrap: true,
              children: favorites
                  .where((favorite) => favorite.id != current.id)
                  .map(
                    (favorite) => ListTile(
                      title: Text(favorite.name),
                      subtitle: Text(favorite.brand ?? ''),
                      onTap: () =>
                          Navigator.of(sheetContext).pop<Product>(favorite),
                    ),
                  )
                  .toList(),
            ),
    ),
  );
  if (candidate != null && context.mounted) {
    context.push('/compare', extra: [current, candidate]);
  }
}

class _CompatibilityCard extends StatelessWidget {
  const _CompatibilityCard({required this.compatibility});

  final ProductCompatibility compatibility;

  @override
  Widget build(BuildContext context) {
    final (color, icon, text) = switch (compatibility.status) {
      'incompatible' => (
          Colors.red,
          Icons.warning_amber_rounded,
          'Incompatible avec vos préférences',
        ),
      'compatible' => (
          Colors.green,
          Icons.check_circle_outline,
          'Compatible avec vos préférences',
        ),
      'unknown' => (
          Colors.orange,
          Icons.help_outline,
          'Impossible de vérifier avec les données disponibles',
        ),
      _ => (
          Colors.grey,
          Icons.tune,
          'Configurez vos préférences pour recevoir des alertes',
        ),
    };

    return Card(
      color: color.withValues(alpha: 0.1),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(text, style: TextStyle(color: color)),
        subtitle: compatibility.warningCount > 0
            ? Text('${compatibility.warningCount} alerte(s) détectée(s)')
            : null,
      ),
    );
  }
}

class _ScoreExplanationCard extends StatelessWidget {
  const _ScoreExplanationCard({required this.explanation});

  final ScoreExplanation explanation;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pourquoi ce score ?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(explanation.summary),
            const SizedBox(height: 16),
            ...explanation.factors.map(
              (factor) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            factor.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${factor.score.toStringAsFixed(0)}/100',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${factor.detail} '
                      'Poids : ${(factor.weight * 100).toStringAsFixed(0)} %, '
                      'contribution : '
                      '${factor.contribution.toStringAsFixed(1)} points.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.score});
  final ProductScore? score;

  @override
  Widget build(BuildContext context) {
    final productScore = score;
    if (productScore == null) return const SizedBox.shrink();
    final total = productScore.total;
    final color = total >= 75
        ? Colors.green
        : total >= 50
            ? Colors.orange
            : Colors.red;
    return Card(
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('${total.toStringAsFixed(0)}/100',
                style: TextStyle(
                    fontSize: 48, fontWeight: FontWeight.bold, color: color)),
            const Text('Score global'),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _SubScore(label: 'Nutrition', value: productScore.nutrition),
                _SubScore(label: 'Additifs', value: productScore.additives),
                _SubScore(
                    label: 'Transformation', value: productScore.processing),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SubScore extends StatelessWidget {
  const _SubScore({required this.label, required this.value});
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value.toStringAsFixed(0),
            style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _FavoriteButton extends StatefulWidget {
  const _FavoriteButton({required this.productId});
  final String productId;
  @override
  State<_FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<_FavoriteButton> {
  bool? _isFav;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = context.read<FavoritesRepository>();
    final v = await repo.isFavorite(widget.productId);
    if (mounted) setState(() => _isFav = v);
  }

  Future<void> _toggle() async {
    final repo = context.read<FavoritesRepository>();
    if (_isFav == true) {
      await repo.remove(widget.productId);
    } else {
      await repo.add(widget.productId);
    }
    setState(() => _isFav = !(_isFav ?? false));
  }

  @override
  Widget build(BuildContext context) {
    if (_isFav == null) return const SizedBox(width: 48, height: 48);
    return IconButton(
      icon: Icon(_isFav! ? Icons.favorite : Icons.favorite_border,
          color: _isFav! ? Colors.red : null),
      onPressed: _toggle,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
              width: 140,
              child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
