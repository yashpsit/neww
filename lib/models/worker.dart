class Worker {
  final String id;
  final String name;
  final String? role;
  final String? phone;
  final String? email;
  final String? address;
  final int? monthlyAttendance;
  final int? weeklyAttendance;

  Worker({
    required this.id,
    required this.name,
    this.role,
    this.phone,
    this.email,
    this.address,
    this.monthlyAttendance,
    this.weeklyAttendance,
  });

  factory Worker.fromJson(Map<String, dynamic> json) {
    return Worker(
      id: json['user_id'],
      name: json['name'],
      role: json['role'],
      phone: json['phone'],
      email: json['email'],
      address: json['address'],
      monthlyAttendance: json['monthly_attendance'],
      weeklyAttendance: json['weekly_attendance'],
    );
  }
} 