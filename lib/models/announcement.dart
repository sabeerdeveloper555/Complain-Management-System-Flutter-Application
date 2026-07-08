class Announcement {
  final int? id;
  final String title;
  final String message;
  final String createdAt;

  Announcement({
    this.id,
    required this.title,
    required this.message,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'createdAt': createdAt,
    };
  }

  factory Announcement.fromMap(Map<String, dynamic> map) {
    return Announcement(
      id: map['id'] as int?,
      title: map['title'] as String,
      message: map['message'] as String,
      createdAt: map['createdAt'] as String,
    );
  }
}
