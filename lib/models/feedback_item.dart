class FeedbackItem {
  final int? id;
  final int citizenId;
  final String message;
  final String createdAt;

  FeedbackItem({
    this.id,
    required this.citizenId,
    required this.message,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'citizenId': citizenId,
      'message': message,
      'createdAt': createdAt,
    };
  }

  factory FeedbackItem.fromMap(Map<String, dynamic> map) {
    return FeedbackItem(
      id: map['id'] as int?,
      citizenId: map['citizenId'] as int,
      message: map['message'] as String,
      createdAt: map['createdAt'] as String,
    );
  }
}
