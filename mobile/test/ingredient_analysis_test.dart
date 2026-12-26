import 'package:flutter_test/flutter_test.dart';
import 'package:product_scanner/data/models/ingredient_analysis.dart';

void main() {
  test('IngredientAnalysis décode une analyse OCR', () {
    final analysis = IngredientAnalysis.fromJson({
      'matched': true,
      'ingredients': ['farine de blé', 'E322'],
      'additives': [
        {'code': 'E322', 'ingredient': 'E322'},
      ],
      'warnings': [
        {
          'type': 'allergen',
          'key': 'gluten',
          'message': 'Contient un allergène : gluten',
          'matched': 'farine de blé',
          'severity': 'danger',
        },
      ],
      'compatibility': {
        'status': 'incompatible',
        'warning_count': 1,
      },
      'confidence': 0.92,
    });

    expect(analysis.ingredients, ['farine de blé', 'E322']);
    expect(analysis.additives.first.code, 'E322');
    expect(analysis.warnings.first.key, 'gluten');
    expect(analysis.compatibility.status, 'incompatible');
    expect(analysis.confidence, 0.92);
  });
}
