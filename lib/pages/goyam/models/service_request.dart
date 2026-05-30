class ServiceRequest {
  final String requestId; // Make sure this matches the type from API
  final String serviceCode;
  final String serviceName;
  final String subServiceCode;
  final String subServiceName;
  final String serviceDate;
  final String serviceTime;
  final String serviceAddress;
  final String area;
  final String status;
  final String? providerId;

  ServiceRequest({
    required this.requestId,
    required this.serviceCode,
    required this.serviceName,
    required this.subServiceCode,
    required this.subServiceName,
    required this.serviceDate,
    required this.serviceTime,
    required this.serviceAddress,
    required this.area,
    required this.status,
    this.providerId,
  });

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    return ServiceRequest(
      requestId: json['request_id'].toString(), // Convert to string if needed
      serviceCode: json['service_code'] ?? '',
      serviceName: json['service_name'] ?? '',
      subServiceCode: json['sub_service_code'] ?? '',
      subServiceName: json['sub_service_name'] ?? '',
      serviceDate: json['service_date'] ?? '',
      serviceTime: json['service_time'] ?? '',
      serviceAddress: json['service_address'] ?? '',
      area: json['area'] ?? '',
      status: json['status'] ?? '',
      providerId: json['provider_id']?.toString(),
    );
  }
}