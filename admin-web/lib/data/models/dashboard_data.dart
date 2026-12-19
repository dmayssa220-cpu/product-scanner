class DashboardData {
  DashboardData({
    required this.products,
    required this.users,
    required this.pendingSubmissions,
    required this.approvedSubmissions,
    required this.rejectedSubmissions,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      products: json['products'] as int,
      users: json['users'] as int,
      pendingSubmissions: json['pending_submissions'] as int,
      approvedSubmissions: json['approved_submissions'] as int,
      rejectedSubmissions: json['rejected_submissions'] as int,
    );
  }

  final int products;
  final int users;
  final int pendingSubmissions;
  final int approvedSubmissions;
  final int rejectedSubmissions;
}
