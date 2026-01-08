class UserModel {
  final int id;
  final String name;
  final String email;
  final bool isActive;
  final String phone;
  final int vendorId;
  final bool mustChangePassword;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.isActive,
    required this.phone,
    required this.vendorId,
    required this.mustChangePassword,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      isActive: json['is_active'] ?? false,
      phone: json['phone'] ?? '',
      vendorId: json['vendor_id'] ?? 0,
      mustChangePassword: json['must_change_password'] ?? false,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "email": email,
      "is_active": isActive,
      "phone": phone,
      "vendor_id": vendorId,
      "must_change_password": mustChangePassword,
      "created_at": createdAt.toIso8601String(),
      "updated_at": updatedAt.toIso8601String(),
    };
  }
}
