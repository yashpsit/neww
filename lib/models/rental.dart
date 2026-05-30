class Rental {
  final String id;
  final String userId;
  final String name;
  final String mobileNo;
  final String email;
  final String occupation;
  final String dateOfJoining;
  final String? endDate;
  final String? rentAmount;
  final String wingName;
  final String floor;
  final String flatNo;
  final String totalPersons;
  final String childrens;
  final String seniorCitizens;
  final String infraCode;
  final String role;
  final String status;

  Rental({
    required this.id,
    required this.userId,
    required this.name,
    required this.mobileNo,
    required this.email,
    required this.occupation,
    required this.dateOfJoining,
    this.endDate,
    this.rentAmount,
    required this.wingName,
    required this.floor,
    required this.flatNo,
    required this.totalPersons,
    required this.childrens,
    required this.seniorCitizens,
    required this.infraCode,
    required this.role,
    required this.status,
  });

  factory Rental.fromJson(Map<String, dynamic> json) {
    return Rental(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      mobileNo: json['mobile_no']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      occupation: json['occupation']?.toString() ?? '',
      dateOfJoining: json['date_of_joining']?.toString() ?? '',
      endDate: json['end_date']?.toString(),
      rentAmount: json['rent_amount']?.toString(),
      wingName: json['wing_name']?.toString() ?? '',
      floor: json['floor']?.toString() ?? '',
      flatNo: json['flat_no']?.toString() ?? '',
      totalPersons: json['total_persons']?.toString() ?? '',
      childrens: json['childrens']?.toString() ?? '',
      seniorCitizens: json['senior_citizens']?.toString() ?? '',
      infraCode: json['infra_code']?.toString() ?? '',
      role: json['role']?.toString() ?? '3',
      status: json['status']?.toString() ?? '1',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'mobile_no': mobileNo,
      'email': email,
      'occupation': occupation,
      'date_of_joining': dateOfJoining,
      'end_date': endDate,
      'rent_amount': rentAmount,
      'wing_name': wingName,
      'floor': floor,
      'flat_no': flatNo,
      'total_persons': totalPersons,
      'childrens': childrens,
      'senior_citizens': seniorCitizens,
      'infra_code': infraCode,
      'role': role,
      'status': status,
    };
  }
} 