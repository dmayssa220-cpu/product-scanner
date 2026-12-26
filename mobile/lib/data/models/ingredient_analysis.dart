import 'product.dart';

class IngredientAnalysis {
  const IngredientAnalysis({
    required this.matched,
    required this.ingredients,
    required this.additives,
    required this.warnings,
    required this.compatibility,
    required this.confidence,
  });

  final bool matched;
  final List<String> ingredients;
  final List<DetectedAdditive> additives;
  final List<ProductWarning> warnings;
  final ProductCompatibility compatibility;
  final double confidence;

  factory IngredientAnalysis.fromJson(Map<String, dynamic> json) =>
      IngredientAnalysis(
        matched: json['matched'] as bool,
        ingredients: List<String>.from(json['ingredients'] ?? const []),
        additives: (json['additives'] as List? ?? const [])
            .map((item) =>
                DetectedAdditive.fromJson(item as Map<String, dynamic>))
            .toList(),
        warnings: (json['warnings'] as List? ?? const [])
            .map(
                (item) => ProductWarning.fromJson(item as Map<String, dynamic>))
            .toList(),
        compatibility: ProductCompatibility.fromJson(
          json['compatibility'] as Map<String, dynamic>,
        ),
        confidence: (json['confidence'] as num).toDouble(),
      );
}

class DetectedAdditive {
  const DetectedAdditive({
    required this.code,
    required this.ingredient,
  });

  final String code;
  final String ingredient;

  factory DetectedAdditive.fromJson(Map<String, dynamic> json) =>
      DetectedAdditive(
        code: json['code'] as String,
        ingredient: json['ingredient'] as String,
      );
}
