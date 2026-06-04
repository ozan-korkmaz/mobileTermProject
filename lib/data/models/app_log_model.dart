class AppLogModel {
  final String id;
  final String level;
  final String message;
  final String tag;
  final String? userId;
  final String? errorDetail;
  final DateTime createdAt;

  const AppLogModel({
    required this.id,
    required this.level,
    required this.message,
    required this.tag,
    this.userId,
    this.errorDetail,
    required this.createdAt,
  });

  factory AppLogModel.fromJson(Map<String, dynamic> json) => AppLogModel(
    id: json['id'] ?? '',
    level: json['level'] ?? 'INFO',
    message: json['message'] ?? '',
    tag: json['tag'] ?? 'APP',
    userId: json['user_id'],
    errorDetail: json['error_detail'],
    createdAt: DateTime.parse(
      json['created_at'] ?? DateTime.now().toIso8601String(),
    ),
  );

  bool get isError => level == 'ERROR';
  bool get isWarning => level == 'WARNING';
  bool get isInfo => level == 'INFO';
}
