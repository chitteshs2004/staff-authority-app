import '../models/staff_member.dart';

class SampleData {
  static const List<StaffMember> staffMembers = [
    StaffMember(
      id: '5',
      name: 'Dr. A. Tamilarasi',
      department: 'MCA',
      position: 'Academic Advisor',
      email: 'detamil@kongu.ac.in',
      phone: '9443742212',
      avatar: 'assets/images/logos/academic_logo.jpg',
    ),
    StaffMember(
      id: '6',
      name: 'Dr. M. Pyingkodi',
      department: 'MCA',
      position: 'Association Coordinator',
      email: 'pyingkodi@kongu.ac.in',
      phone: '9943114104',
      avatar: 'assets/images/logos/associative coordinator_logo.jpg',
    ),
    StaffMember(
      id: '7',
      name: 'Dr. P. Vijayakumar',
      department: 'MCA',
      position: 'Library in Charge',
      email: 'vijayakumar@kongu.ac.in',
      phone: '9865668009',
      avatar: 'assets/images/logos/library_logo.jpg',
    ),
    StaffMember(
      id: '10',
      name: 'Dr. S. Hemalatha',
      department: 'MCA',
      position: 'Lab in Charge',
      email: 'hemalatha@kongu.ac.in',
      phone: '9786266777',
      avatar: 'assets/images/logos/lab_logo.jpg',
    ),
    StaffMember(
      id: '11',
      name: 'Dr. L. Rahunathan',
      department: 'MCA',
      position: 'Placement & Training Coordinator',
      email: 'rahunathan@kongu.ac.in',
      phone: '9095296777',
      avatar: 'assets/images/logos/placement_logo.jpg',
    ),
    StaffMember(
      id: '12',
      name: 'Dr. M. Jagadeesan',
      department: 'MCA',
      position: 'Facilities Coordinator',
      email: 'jagadeesan@kongu.edu',
      phone: '9965079892',
      avatar: 'assets/images/logos/facilities_logo.jpg',
    ),
  ];

  static const List<String> priorityLevels = [
    'Low',
    'Medium',
    'High',
    'Urgent',
  ];

  static const List<String> issueCategories = [
    'Academic',
    'Technical',
    'Administrative',
    'Facilities',
    'Personal',
    'Other',
  ];
}
