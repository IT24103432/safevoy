class AlertComment {
  final String id;
  final String alertId;
  final String author;
  final String text;
  final DateTime createdAt;

  AlertComment({
    required this.id,
    required this.alertId,
    required this.author,
    required this.text,
    required this.createdAt,
  });

  factory AlertComment.fromJson(Map<String, dynamic> json) {
    return AlertComment(
      id: json['id'].toString(),
      alertId: json['alert_id']?.toString() ?? '',
      author: json['author'] ?? 'Unknown',
      text: json['text'] ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
