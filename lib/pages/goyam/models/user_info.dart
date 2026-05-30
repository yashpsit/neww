class User {
  final String userId;
  final String name;
  final String email;
  final String phone;
  final String area;

  User({
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.area,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['user_id'].toString(),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      area: json['area']?.toString() ?? '',
    );
  }
}