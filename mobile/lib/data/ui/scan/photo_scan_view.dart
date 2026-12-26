import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../repositories/identify_repository.dart';

class PhotoScanView extends StatefulWidget {
  const PhotoScanView({super.key});

  @override
  State<PhotoScanView> createState() => _PhotoScanViewState();
}

class _PhotoScanViewState extends State<PhotoScanView> {
  final _picker = ImagePicker();
  File? _image;
  bool _loading = false;
  String? _error;
  String? _matchedProductId;
  String? _lastBarcode;
  String? _matchSource;

  Future<void> _pick(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked == null) return;
    setState(() {
      _image = File(picked.path);
      _error = null;
      _matchedProductId = null;
      _lastBarcode = null;
      _matchSource = null;
    });
    await _identify();
  }

  Future<void> _identify() async {
    if (_image == null) return;
    setState(() => _loading = true);
    try {
      final result = await context.read<IdentifyRepository>().identify(_image!);
      final id = result['product_id'] as String?;
      final barcode = result['barcode'] as String?;
      final source = result['source'] as String?;
      if (id == null) {
        setState(() {
          _lastBarcode = barcode;
          _error = barcode == null
              ? 'Produit non reconnu dans notre base.'
              : 'Code-barres $barcode introuvable dans Open Food Facts.';
        });
      } else {
        setState(() {
          _matchedProductId = id;
          _lastBarcode = barcode;
          _matchSource = source;
        });
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Identifier par photo')),
      body: Column(
        children: [
          Expanded(
            child: _image == null
                ? const Center(child: Text('Prenez une photo du produit'))
                : Image.file(_image!, fit: BoxFit.contain),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          if (_matchSource != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                _matchSource == 'openfoodfacts'
                    ? 'Produit trouvé via Open Food Facts.'
                    : 'Produit trouvé dans la base locale.',
                textAlign: TextAlign.center,
              ),
            ),
          if (_error != null)
            TextButton.icon(
              onPressed: () =>
                  context.push('/submissions/new', extra: _lastBarcode),
              icon: const Icon(Icons.add),
              label: const Text('Proposer ce produit'),
            ),
          if (_matchedProductId != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                onPressed: () => context.push('/product/$_matchedProductId'),
                icon: const Icon(Icons.visibility),
                label: const Text('Voir la fiche produit'),
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton.filled(
                    iconSize: 32,
                    onPressed:
                        _loading ? null : () => _pick(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera),
                  ),
                  IconButton.filledTonal(
                    iconSize: 32,
                    onPressed:
                        _loading ? null : () => _pick(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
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
