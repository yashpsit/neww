class Provider {
  final String providerId;
  final String name;
  final String phoneNo;
  final String email;
  final String serviceCode;
  final String subServiceCode;
  final String area;

  Provider({
    required this.providerId,
    required this.name,
    required this.phoneNo,
    required this.email,
    required this.serviceCode,
    required this.subServiceCode,
    required this.area,
  });

  factory Provider.fromJson(Map<String, dynamic> json) {
    return Provider(
      providerId: json['provider_id'],
      name: json['name'] ?? '',
      phoneNo: json['phone_no'].toString(),
      email: json['email'] ?? '',
      serviceCode: json['service_code'] ?? '',
      subServiceCode: json['sub_service_code'] ?? '',
      area: json['area'] ?? '',
    );
  }
}