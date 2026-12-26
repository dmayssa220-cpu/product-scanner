import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/ingredient_analysis.dart';
import '../../repositories/identify_repository.dart';

class IngredientScanView extends StatefulWidget {
  const IngredientScanView({super.key});

  @override
  State<IngredientScanView> createState() => _IngredientScanViewState();
}

class _IngredientScanViewState extends State<IngredientScanView> {
  final _picker = ImagePicker();
  bool _loading = false;
  String? _error;
  IngredientAnalysis? _analysis;

  Future<void> _pick(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked == null) return;
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
      _analysis = null;
    });

    try {
      final analysis = await context
          .read<IdentifyRepository>()
          .identifyIngredients(File(picked.path));
      if (!mounted) return;
      setState(() {
        _analysis = analysis;
        if (!analysis.matched) {
          _error = 'Liste d’ingrédients illisible ou insuffisamment claire.';
        }
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analyser les ingrédients')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Prenez une photo nette de la liste des ingrédients.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FilledButton.icon(
                onPressed: _loading ? null : () => _pick(ImageSource.camera),
                icon: const Icon(Icons.photo_camera),
                label: const Text('Caméra'),
              ),
              FilledButton.tonalIcon(
                onPressed: _loading ? null : () => _pick(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Galerie'),
              ),
            ],
          ),
          if (_loading) ...[
            const SizedBox(height: 24),
            const LinearProgressIndicator(),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
          ],
          if (_analysis?.matched == true) ...[
            const SizedBox(height: 24),
            _CompatibilityCard(analysis: _analysis!),
            const SizedBox(height: 16),
            if (_analysis!.warnings.isNotEmpty) ...[
              const Text(
                'Alertes',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._analysis!.warnings.map(
                (warning) => Card(
                  color: Colors.red.shade50,
                  child: ListTile(
                    leading: const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.red,
                    ),
                    title: Text(warning.message),
                    subtitle: warning.matched == null
                        ? null
                        : Text('Détecté dans : ${warning.matched}'),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (_analysis!.additives.isNotEmpty) ...[
              const Text(
                'Additifs détectés',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._analysis!.additives.map(
                (additive) => ListTile(
                  leading: const Icon(Icons.science_outlined),
                  title: Text(additive.code),
                  subtitle: Text(additive.ingredient),
                ),
              ),
              const SizedBox(height: 16),
            ],
            const Text(
              'Ingrédients lus',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._analysis!.ingredients.map(
              (ingredient) => Text('• $ingredient'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Cette analyse est indicative. Vérifiez l’emballage, '
              'notamment en cas d’allergie sévère.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _CompatibilityCard extends StatelessWidget {
  const _CompatibilityCard({required this.analysis});

  final IngredientAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final compatibility = analysis.compatibility;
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
          'Impossible de vérifier',
        ),
      _ => (
          Colors.grey,
          Icons.tune,
          'Configurez vos préférences',
        ),
    };

    return Card(
      color: color.withValues(alpha: 0.1),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(text, style: TextStyle(color: color)),
        subtitle: Text(
          'Confiance OCR : ${(analysis.confidence * 100).toStringAsFixed(0)} %',
        ),
      ),
    );
  }
}
