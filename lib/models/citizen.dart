class Citizen {
  final int? id;
  final String name;
  final String contact;
  final String address;
  final String username;
  final String passwordHash;
  final String createdAt;

  Citizen({
    this.id,
    required this.name,
    required this.contact,
    required this.address,
    required this.username,
    required this.passwordHash,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'contact': contact,
      'address': address,
      'username': username,
      'passwordHash': passwordHash,
      'createdAt': createdAt,
    };
  }

  factory Citizen.fromMap(Map<String, dynamic> map) {
    return Citizen(
      id: map['id'] as int?,
      name: map['name'] as String,
      contact: map['contact'] as String,
      address: map['address'] as String,
      username: map['username'] as String,
      passwordHash: map['passwordHash'] as String,
      createdAt: map['createdAt'] as String,
    );
  }
}
