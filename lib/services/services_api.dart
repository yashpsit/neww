
import '../pages/goyam/models/service_request.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../pages/goyam/models/provider_model.dart';

class ServicesApiService {
  static const String baseUrl = 'https://goyam.abhinandansolutions.com/api';

  static final ServicesApiService _instance = ServicesApiService._internal();
  factory ServicesApiService() => _instance;
  ServicesApiService._internal();

  Future<List<Service>> getServices() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_services.php?usertype=user'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return (data['services'] as List)
              .map((service) => Service.fromJson(service))
              .toList();
        }
        throw Exception(data['message'] ?? 'Failed to load services');
      }
      throw Exception('Server error: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error fetching services: $e');
    }
  }

  Future<List<SubService>> getSubServices(String serviceCode) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/get_sub_services.php?service_code=$serviceCode&usertype=user'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return (data['sub_services'] as List)
              .map((subService) => SubService.fromJson(subService))
              .toList();
        }
        throw Exception(data['message'] ?? 'Failed to load sub-services');
      }
      throw Exception('Server error: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error fetching sub-services: $e');
    }
  }

  Future<Map<String, dynamic>> submitRequest(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/submit_request.php'),
        body: data,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to submit request');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  Future<List<Provider>> getProviders(
    String area,
    String serviceCode,
    String subServiceCode,
  ) async {
    try {
      print('Fetching providers with params: area=$area, serviceCode=$serviceCode, subServiceCode=$subServiceCode'); // Debug log

      final response = await http.post(
        Uri.parse('$baseUrl/get_providers.php'),
        body: {
          'area': area,
          'service_code': serviceCode,
          'sub_service_code': subServiceCode,
        },
      );

      print('Response status: ${response.statusCode}'); // Debug log
      print('Response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['success'] == true) {
          final List<dynamic> providersJson = data['providers'] as List;
          return providersJson.map((json) => Provider.fromJson(json)).toList();
        } else {
          throw Exception(data['message'] ?? 'Failed to load providers');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching providers: $e'); // Debug log
      throw Exception('Network error: $e');
    }
  }

  

  Future<List<String>> getAreas() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/get_areas.php'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['success'] == true) {
          final List<dynamic> areasJson = data['areas'] as List;
          return areasJson.map((area) => area.toString()).toList();
        } else {
          throw Exception(data['message'] ?? 'Failed to load areas');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching areas: $e');
      throw Exception('Network error: $e');
    }
  }

 

  Future<List<ServiceRequest>> getUserRequests(String userId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/get_user_requests.php'),
        body: {
          'user_id': userId,
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['success'] == true) {
          final List<dynamic> requests = data['requests'];
          return requests.map((json) => ServiceRequest.fromJson(json)).toList();
        } else {
          throw Exception(data['message'] ?? 'Failed to load requests');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching user requests: $e');
      throw Exception('Network error: $e');
    }
  }

  Future<bool> cancelServiceRequest(String requestId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/cancel_request.php'),
        body: {
          'request_id': requestId,
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        print('Cancel response: $data'); // Debug log
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error cancelling request: $e'); // Debug log
      throw Exception('Failed to cancel request: $e');
    }
  }
  
}

class Service {
  final String serviceCode;
  final String serviceName;
  final String description;

  Service({
    required this.serviceCode,
    required this.serviceName,
    required this.description,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      serviceCode: json['service_code'].toString(),
      serviceName: json['service_name'].toString(),
      description: json['description'].toString(),
    );
  }
}

class SubService {
  final String subServiceCode;
  final String subServiceName;
  final String description;
  final String serviceCode;
  final List<String> chips;

  SubService({
    required this.subServiceCode,
    required this.subServiceName,
    required this.description,
    required this.serviceCode,
    required this.chips,
  });

  factory SubService.fromJson(Map<String, dynamic> json) {
    return SubService(
      subServiceCode: json['sub_service_code'].toString(),
      subServiceName: json['sub_service_name'].toString(),
      description: json['description'].toString(),
      serviceCode: json['service_code'].toString(),
      chips: json['chips'].toString().split(','),
    );
  }
}