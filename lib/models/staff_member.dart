class StaffMember {
  const StaffMember({
    required this.id,
    required this.name,
    required this.department,
    required this.position,
    required this.email,
    required this.phone,
    required this.avatar,
  });

  // Create StaffMember from Firestore JSON
  factory StaffMember.fromJson(Map<String, dynamic> json) {
    return StaffMember(
      id: json['id'] as String,
      name: json['name'] as String,
      department: json['department'] as String,
      position: json['position'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      avatar: json['avatar'] as String,
    );
  }

  final String id;
  final String name;
  final String department;
  final String position;
  final String email;
  final String phone;
  final String avatar;

  // Convert StaffMember to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'department': department,
      'position': position,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'createdAt': DateTime.now().toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'StaffMember(id: $id, name: $name, department: $department, position: $position)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StaffMember && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
