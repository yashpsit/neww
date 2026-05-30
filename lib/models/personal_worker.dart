class Worker {
  final String id;
  final String name;
  final String department;
  final String mobileNo;
  final bool isAssigned;

  Worker({
    required this.id,
    required this.name,
    required this.department,
    required this.mobileNo,
    this.isAssigned = false,
  });

  factory Worker.fromJson(Map<String, dynamic> json) {
    return Worker(
      id: json['user_id'].toString(),
      name: json['name'],
      department: json['department'],
      mobileNo: json['mobile_no'].toString(),
      isAssigned: json['is_assigned'] == 1,
    );
  }
}