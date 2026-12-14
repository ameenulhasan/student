/// Represents a school notice or circular fetched from the notices endpoint.
class NoticeModel {
  const NoticeModel({
    required this.id,
    required this.title,
    required this.body,
  });

  /// Creates a [NoticeModel] from a JSON map.
  factory NoticeModel.fromJson(Map<String, dynamic> json) {
    return NoticeModel(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      body: json['body'] as String,
    );
  }

  final int id;
  final String title;
  final String body;

  /// Converts this [NoticeModel] into a JSON-serializable map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'body': body,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NoticeModel &&
        other.id == id &&
        other.title == title &&
        other.body == body;
  }

  @override
  int get hashCode => Object.hash(id, title, body);

  @override
  String toString() => 'NoticeModel(id: $id, title: $title, body: $body)';
}
