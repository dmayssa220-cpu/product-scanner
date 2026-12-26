class ProductScore {
  const ProductScore({
    required this.total,
    required this.nutrition,
    required this.additives,
    required this.processing,
    this.explanation,
  });

  final double total;
  final double nutrition;
  final double additives;
  final double processing;
  final ScoreExplanation? explanation;

  factory ProductScore.fromJson(Map<String, dynamic> json) => ProductScore(
        total: (json['total'] as num).toDouble(),
        nutrition: (json['nutrition'] as num).toDouble(),
        additives: (json['additives'] as num).toDouble(),
        processing: (json['processing'] as num).toDouble(),
        explanation: json['explanation'] != null
            ? ScoreExplanation.fromJson(
                json['explanation'] as Map<String, dynamic>,
              )
            : null,
      );
}

class ScoreExplanation {
  const ScoreExplanation({
    required this.summary,
    required this.factors,
  });

  final String summary;
  final List<ScoreFactor> factors;

  factory ScoreExplanation.fromJson(Map<String, dynamic> json) =>
      ScoreExplanation(
        summary: json['summary'] as String,
        factors: (json['factors'] as List)
            .map((factor) =>
                ScoreFactor.fromJson(factor as Map<String, dynamic>))
            .toList(),
      );
}

class ScoreFactor {
  const ScoreFactor({
    required this.key,
    required this.label,
    required this.score,
    required this.weight,
    required this.contribution,
    required this.status,
    required this.detail,
  });

  final String key;
  final String label;
  final double score;
  final double weight;
  final double contribution;
  final String status;
  final String detail;

  factory ScoreFactor.fromJson(Map<String, dynamic> json) => ScoreFactor(
        key: json['key'] as String,
        label: json['label'] as String,
        score: (json['score'] as num).toDouble(),
        weight: (json['weight'] as num).toDouble(),
        contribution: (json['contribution'] as num).toDouble(),
        status: json['status'] as String,
        detail: json['detail'] as String,
      );
}

class Product {
  const Product({
    required this.id,
    this.barcode,
    required this.name,
    this.brand,
    this.category,
    this.imageUrl,
    this.processingLevel,
    this.nutritionFacts = const {},
    this.ingredients = const [],
    this.score,
    this.source = '',
    this.warnings = const [],
    this.compatibility,
  });

  final String id;
  final String? barcode;
  final String name;
  final String? brand;
  final String? category;
  final String? imageUrl;
  final int? processingLevel;
  final Map<String, dynamic> nutritionFacts;
  final List<dynamic> ingredients;
  final ProductScore? score;
  final List<ProductWarning> warnings;
  final ProductCompatibility? compatibility;
  final String source;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        barcode: json['barcode'] as String?,
        name: json['name'] as String,
        brand: json['brand'] as String?,
        category: json['category'] as String?,
        imageUrl: json['image_url'] as String?,
        source: json['source'] as String? ?? 'local',
        processingLevel: json['processing_level'] as int?,
        nutritionFacts:
            (json['nutrition_facts'] as Map?)?.cast<String, dynamic>() ??
                const {},
        ingredients: (json['ingredients'] as List?) ?? const [],
        score: json['score'] != null
            ? ProductScore.fromJson(json['score'] as Map<String, dynamic>)
            : null,
        warnings: (json['warnings'] as List?)
                ?.map((e) => ProductWarning.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        compatibility: json['compatibility'] != null
            ? ProductCompatibility.fromJson(
                json['compatibility'] as Map<String, dynamic>,
              )
            : null,
      );
}

class ProductWarning {
  const ProductWarning(
      {required this.type,
      required this.key,
      required this.message,
      this.matched,
      this.severity = 'danger'});
  final String type;
  final String key;
  final String message;
  final String? matched;
  final String severity;

  factory ProductWarning.fromJson(Map<String, dynamic> json) => ProductWarning(
        type: json['type'] as String,
        key: json['key'] as String,
        message: json['message'] as String,
        matched: json['matched'] as String?,
        severity: json['severity'] as String? ?? 'danger',
      );
}

class ProductCompatibility {
  const ProductCompatibility({
    required this.status,
    required this.warningCount,
  });

  final String status;
  final int warningCount;

  factory ProductCompatibility.fromJson(Map<String, dynamic> json) =>
      ProductCompatibility(
        status: json['status'] as String,
        warningCount: (json['warning_count'] as num).toInt(),
      );
}
