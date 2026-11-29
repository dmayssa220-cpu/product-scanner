import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../data/models/product.dart';
import '../../data/services/api_client.dart';
import '../widgets/product_tile.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});
  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final _ctrl = TextEditingController();
  String? _category;
  double? _minScore;
  String _sort = 'score_desc';
  List<Product> _results = [];
  bool _loading = false;
  String? _error;

  static const _categories = ['Confiserie', 'Condiment', 'Boisson', 'Pâte à tartiner', 'Biscuit'];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_ctrl.text.trim().length < 2) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final params = {
        'q': _ctrl.text.trim(),
        'sort': _sort,
        if (_category != null) 'category': _category!,
        if (_minScore != null) 'min_score': _minScore!.toString(),
      };
      final query = params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
      final data = await context.read<ApiClient>().getList('/products/search?$query');
      setState(() => _results = data.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList());
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rechercher')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: const InputDecoration(
                      hintText: 'Nom ou marque',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  icon: const Icon(Icons.tune),
                  onPressed: _openFilters,
                ),
              ],
            ),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          Expanded(
            child: _results.isEmpty
                ? const Center(child: Text('Aucun résultat'))
                : ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (_, i) => ProductTile(product: _results[i]),
                  ),
          ),
        ],
      ),
    );
  }

  void _openFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setModal) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Catégorie', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Toutes'),
                      selected: _category == null,
                      onSelected: (_) => setModal(() => _category = null),
                    ),
                    ..._categories.map((c) => ChoiceChip(
                          label: Text(c),
                          selected: _category == c,
                          onSelected: (_) => setModal(() => _category = c),
                        )),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Score minimum : ${_minScore?.toStringAsFixed(0) ?? "—"}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Slider(
                  value: _minScore ?? 0,
                  min: 0,
                  max: 100,
                  divisions: 10,
                  label: (_minScore ?? 0).toStringAsFixed(0),
                  onChanged: (v) => setModal(() => _minScore = v == 0 ? null : v),
                ),
                const SizedBox(height: 8),
                const Text('Tri', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Score ↓'),
                      selected: _sort == 'score_desc',
                      onSelected: (_) => setModal(() => _sort = 'score_desc'),
                    ),
                    ChoiceChip(
                      label: const Text('Score ↑'),
                      selected: _sort == 'score_asc',
                      onSelected: (_) => setModal(() => _sort = 'score_asc'),
                    ),
                    ChoiceChip(
                      label: const Text('Nom A→Z'),
                      selected: _sort == 'name_asc',
                      onSelected: (_) => setModal(() => _sort = 'name_asc'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _search();
                    },
                    child: const Text('Appliquer'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}