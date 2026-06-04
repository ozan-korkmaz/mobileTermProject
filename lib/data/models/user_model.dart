class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String role;
  final String? avatarUrl;
  final DateTime createdAt;
  final bool isActive;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.avatarUrl,
    required this.createdAt,
    this.isActive = true,
  });

  bool get isAdmin => role == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] ?? '',
    email: json['email'] ?? '',
    fullName: json['full_name'] ?? '',
    role: json['role'] ?? 'user',
    avatarUrl: json['avatar_url'],
    createdAt: DateTime.parse(
      json['created_at'] ?? DateTime.now().toIso8601String(),
    ),
    isActive: json['is_active'] ?? true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'full_name': fullName,
    'role': role,
    'avatar_url': avatarUrl,
    'created_at': createdAt.toIso8601String(),
    'is_active': isActive,
  };

  UserModel copyWith({String? fullName, String? avatarUrl, bool? isActive}) =>
      UserModel(
        id: id,
        email: email,
        fullName: fullName ?? this.fullName,
        role: role,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        createdAt: createdAt,
        isActive: isActive ?? this.isActive,
      );
}
