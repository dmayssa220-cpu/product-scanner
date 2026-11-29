import '../data/models/product.dart';


String formatProductShareMessage(Product product) {
  final score = product.score?.total ?? 0;
  final emoji = score >= 75 ? '🟢' : (score >= 50 ? '🟠' : '🔴');
  final brand = product.brand != null ? ' (${product.brand})' : '';
  final buffer = StringBuffer()
    ..writeln('J\'ai scanné ${product.name}$brand avec Product Scanner :')
    ..writeln('Score : $score/100 $emoji');

  if (product.warnings.isNotEmpty) {
    buffer.writeln('⚠️ ${product.warnings.length} alerte(s) détectée(s)');
  }
  buffer
    ..writeln()
    ..write('Découvrez l\'app pour scanner vos produits.');
  return buffer.toString();
}