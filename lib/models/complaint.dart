class Complaint {
  static const String statusPending = 'Pending';
  static const String statusInProgress = 'In Progress';
  static const String statusResolved = 'Resolved';

  final int? id;
  final int citizenId;
  final String title;
  final String description;
  final String category;
  final String location;
  final String? imagePath;
  final String status;
  final String createdAt;

  Complaint({
    this.id,
    required this.citizenId,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    this.imagePath,
    this.status = statusPending,
    required this.createdAt,
  });

  Complaint copyWith({String? status}) {
    return Complaint(
      id: id,
      citizenId: citizenId,
      title: title,
      description: description,
      category: category,
      location: location,
      imagePath: imagePath,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'citizenId': citizenId,
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'imagePath': imagePath,
      'status': status,
      'createdAt': createdAt,
    };
  }

  factory Complaint.fromMap(Map<String, dynamic> map) {
    return Complaint(
      id: map['id'] as int?,
      citizenId: map['citizenId'] as int,
      title: map['title'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      location: map['location'] as String,
      imagePath: map['imagePath'] as String?,
      status: map['status'] as String,
      createdAt: map['createdAt'] as String,
    );
  }
}
