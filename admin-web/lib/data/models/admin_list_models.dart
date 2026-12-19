class PaginatedResult<T> {
  PaginatedResult({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final int total;
}

class AdminProduct {
  AdminProduct({
    required this.id,
    required this.name,
    required this.barcode,
    required this.brand,
    required this.category,
    required this.source,
    required this.createdAt,
  });

  factory AdminProduct.fromJson(Map<String, dynamic> json) {
    return AdminProduct(
      id: json['id'] as String,
      name: json['name'] as String,
      barcode: json['barcode'] as String?,
      brand: json['brand'] as String?,
      category: json['category'] as String?,
      source: json['source'] as String? ?? 'local',
      createdAt: json['created_at'] as String?,
    );
  }

  final String id;
  final String name;
  final String? barcode;
  final String? brand;
  final String? category;
  final String source;
  final String? createdAt;
}

class AdminUser {
  AdminUser({
    required this.id,
    required this.email,
    required this.isAdmin,
    required this.createdAt,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: json['id'] as String,
      email: json['email'] as String,
      isAdmin: json['is_admin'] as bool,
      createdAt: json['created_at'] as String?,
    );
  }

  final String id;
  final String email;
  final bool isAdmin;
  final String? createdAt;
}

class AdminSubmission {
  AdminSubmission({
    required this.id,
    required this.userId,
    required this.barcode,
    required this.payload,
    required this.status,
    required this.rejectionReason,
    required this.createdAt,
  });

  factory AdminSubmission.fromJson(Map<String, dynamic> json) {
    return AdminSubmission(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      barcode: json['barcode'] as String?,
      payload: Map<String, dynamic>.from(json['payload'] as Map),
      status: json['status'] as String,
      rejectionReason: json['rejection_reason'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  final String id;
  final String userId;
  final String? barcode;
  final Map<String, dynamic> payload;
  final String status;
  final String? rejectionReason;
  final String? createdAt;

  String get name => payload['name'] as String? ?? 'Produit sans nom';
  String? get brand => payload['brand'] as String?;
  String? get category => payload['category'] as String?;
}
