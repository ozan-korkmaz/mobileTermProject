class TaskModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String priority;
  final DateTime? dueDate;
  final bool isCompleted;
  final bool hasAlarm;
  final bool addedToCalendar;
  final String? location;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? calendarEventId;

  const TaskModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.priority,
    this.dueDate,
    this.isCompleted = false,
    this.hasAlarm = false,
    this.addedToCalendar = false,
    this.location,
    this.latitude,
    this.longitude,
    required this.createdAt,
    this.completedAt,
    this.calendarEventId,
  });

  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    return dueDate!.isBefore(DateTime.now());
  }

  int get priorityOrder {
    switch (priority) {
      case 'Kritik':
        return 4;
      case 'Yüksek':
        return 3;
      case 'Orta':
        return 2;
      case 'Düşük':
        return 1;
      default:
        return 0;
    }
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
    id: json['id'] ?? '',
    userId: json['user_id'] ?? '',
    title: json['title'] ?? '',
    description: json['description'] ?? '',
    priority: json['priority'] ?? 'Orta',
    dueDate: json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
    isCompleted: json['is_completed'] ?? false,
    hasAlarm: json['has_alarm'] ?? false,
    addedToCalendar: json['added_to_calendar'] ?? false,
    location: json['location'],
    latitude: json['latitude']?.toDouble(),
    longitude: json['longitude']?.toDouble(),
    calendarEventId: json['calendar_event_id'],

    createdAt: DateTime.parse(
      json['created_at'] ?? DateTime.now().toIso8601String(),
    ),
    completedAt: json['completed_at'] != null
        ? DateTime.parse(json['completed_at'])
        : null,
  );

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'title': title,
    'description': description,
    'priority': priority,
    'due_date': dueDate?.toIso8601String(),
    'is_completed': isCompleted,
    'has_alarm': hasAlarm,
    'added_to_calendar': addedToCalendar,
    'location': location,
    'latitude': latitude,
    'longitude': longitude,
    'created_at': createdAt.toIso8601String(),
    'completed_at': completedAt?.toIso8601String(),
    'calendar_event_id': calendarEventId,
  };

  TaskModel copyWith({
    String? title,
    String? description,
    String? priority,
    DateTime? dueDate,
    bool? isCompleted,
    bool? hasAlarm,
    bool? addedToCalendar,
    String? location,
    double? latitude,
    double? longitude,
    DateTime? completedAt,
    String? calendarEventId,
  }) => TaskModel(
    id: id,
    userId: userId,
    title: title ?? this.title,
    description: description ?? this.description,
    priority: priority ?? this.priority,
    dueDate: dueDate ?? this.dueDate,
    isCompleted: isCompleted ?? this.isCompleted,
    hasAlarm: hasAlarm ?? this.hasAlarm,
    addedToCalendar: addedToCalendar ?? this.addedToCalendar,
    location: location ?? this.location,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    createdAt: createdAt,
    completedAt: completedAt ?? this.completedAt,
    calendarEventId: calendarEventId ?? this.calendarEventId,
  );
}
