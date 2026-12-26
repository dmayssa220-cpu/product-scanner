import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../repositories/preferences_repository.dart';

const _allergenOptions = {
  'gluten': 'Gluten',
  'lactose': 'Lactose',
  'arachides': 'Arachides',
  'fruits_a_coque': 'Fruits à coque',
  'soja': 'Soja',
  'oeufs': 'Œufs',
};
const _dietOptions = {
  'halal': 'Halal',
  'vegetarien': 'Végétarien',
  'vegan': 'Vegan',
};

class PreferencesView extends StatefulWidget {
  const PreferencesView({super.key});
  @override
  State<PreferencesView> createState() => _PreferencesViewState();
}

class _PreferencesViewState extends State<PreferencesView> {
  final Set<String> _allergens = {};
  final Set<String> _diets = {};
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final prefs = await context.read<PreferencesRepository>().get();
      if (!mounted) return;
      setState(() {
        _allergens
          ..clear()
          ..addAll(prefs.allergens);
        _diets
          ..clear()
          ..addAll(prefs.diets);
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final prefs = UserPreferences(
      allergens: _allergens.toList(),
      diets: _diets.toList(),
    );
    try {
      await context.read<PreferencesRepository>().save(prefs);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Préférences enregistrées')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Échec de l’enregistrement : $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mes préférences')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 16),
                const Text('Impossible de charger vos préférences.'),
                const SizedBox(height: 8),
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Mes préférences')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Allergènes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _allergenOptions.entries
                .map(
                  (entry) => FilterChip(
                    label: Text(entry.value),
                    selected: _allergens.contains(entry.key),
                    onSelected: (selected) => setState(() {
                      selected
                          ? _allergens.add(entry.key)
                          : _allergens.remove(entry.key);
                    }),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 24),
          const Text('Régimes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _dietOptions.entries
                .map(
                  (entry) => FilterChip(
                    label: Text(entry.value),
                    selected: _diets.contains(entry.key),
                    onSelected: (selected) => setState(() {
                      selected
                          ? _diets.add(entry.key)
                          : _diets.remove(entry.key);
                    }),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 32),
          const Text(
            'Ces alertes utilisent la liste des ingrédients. '
            'Vérifiez toujours l’emballage, surtout en cas d’allergie sévère.',
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}
