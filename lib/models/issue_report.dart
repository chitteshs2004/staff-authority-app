class IssueReport {
  const IssueReport({
    required this.id,
    required this.studentName,
    required this.studentId,
    required this.studentEmail,
    required this.staffMemberId,
    required this.staffMemberName,
    required this.staffMemberEmail,
    required this.title,
    required this.description,
    required this.priority,
    required this.createdAt,
    this.status = 'Pending',
    this.category,
    this.attachmentUrl,
    this.studentDepartment,
  });

  // Create IssueReport from Firestore JSON
  factory IssueReport.fromJson(Map<String, dynamic> json) {
    return IssueReport(
      id: json['id'] as String,
      studentName: json['studentName'] as String,
      studentId: json['studentId'] as String,
      studentEmail: json['studentEmail'] as String,
      staffMemberId: json['staffMemberId'] as String,
      staffMemberName: json['staffMemberName'] as String,
      staffMemberEmail: json['staffMemberEmail'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      priority: json['priority'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: json['status'] as String? ?? 'Pending',
      category: json['category'] as String?,
      attachmentUrl: json['attachmentUrl'] as String?,
      studentDepartment: json['studentDepartment'] as String?,
    );
  }

  final String id;
  final String studentName;
  final String studentId;
  final String studentEmail;
  final String staffMemberId;
  final String staffMemberName;
  final String staffMemberEmail;
  final String title;
  final String description;
  final String priority;
  final DateTime createdAt;
  final String status;
  final String? category;
  final String? attachmentUrl;
  final String? studentDepartment;

  // Convert IssueReport to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentName': studentName,
      'studentId': studentId,
      'studentEmail': studentEmail,
      'staffMemberId': staffMemberId,
      'staffMemberName': staffMemberName,
      'staffMemberEmail': staffMemberEmail,
      'title': title,
      'description': description,
      'priority': priority,
      'createdAt': createdAt.toIso8601String(),
      'status': status,
      'category': category,
      'attachmentUrl': attachmentUrl,
      'studentDepartment': studentDepartment,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'IssueReport(id: $id, title: $title, staffMember: $staffMemberName, status: $status)';
  }
}
