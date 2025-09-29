import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

class NotificationModel extends Equatable {
  final int id;
  final String type;
  final String? title;
  final String? body;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  final DateTime? readAt;

  const NotificationModel({
    required this.id,
    required this.type,
    this.title,
    this.body,
    this.data = const {},
    required this.createdAt,
    this.readAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString()) ?? 0,
      type: json['type']?.toString() ?? 'notification',
      title: json['title']?.toString(),
      body: json['body']?.toString(),
      data: json['data'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['data'] as Map)
          : json['data'] is Map
              ? json['data'].map((key, value) => MapEntry(key.toString(), value))
              : const {},
      createdAt: _parseDate(json['created_at']) ?? DateTime.now(),
      readAt: _parseDate(json['read_at']),
    );
  }

  NotificationModel copyWith({
    int? id,
    String? type,
    String? title,
    String? body,
    Map<String, dynamic>? data,
    DateTime? createdAt,
    DateTime? readAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
    );
  }

  bool get isRead => readAt != null;

  String get createdAtDisplay => DateFormat('MMM d, h:mm a').format(createdAt);

  @override
  List<Object?> get props => [id, type, title, body, data, createdAt, readAt];

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
