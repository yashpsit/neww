import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/personal_worker.dart';
import '../user_credentials.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vehicle.dart';
import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:http_parser/http_parser.dart';
import '../models/society_image.dart';

class ApiService {

  // Base URL for the API 
  static const String baseUrl = 'https://pureskill.in/resident/resitech_api';
  // static const String baseUrl = 'https://shiv-portfolio.infinityfree.me/resident/resitech_api';

  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Login API endpoint
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login.php'),
        body: json.encode({'email': email, 'password': password}),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('Login Response: ${response.body}'); // For debugging

      final decodedResponse = json.decode(response.body);
      if (decodedResponse['success'] == true) {
        final decodedResponse = json.decode(response.body);

        if (decodedResponse['error'] != null) {
          throw Exception(decodedResponse['error']);

        }
        

        // Ensure the response matches the expected format
        return {
          'status': 'success',
          'user_id': decodedResponse['user_id']?.toString(),
          'role': decodedResponse['role']?.toString(),
          'message': decodedResponse['message'] ?? 'Login successful',
        };
      } else {
        return {
          'status': 'error',
          'message': decodedResponse['message'] ?? 'Login failed',
        };
      }
    } catch (e) {
      print('Login Error: $e'); // For debugging
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  // Get resident details API endpoint
  Future<Map<String, dynamic>> getResidentDetails() async {
    try {
      final userId = UserCredentials().user_id; // Using password as user_id

      final response = await http.post(
        Uri.parse('$baseUrl/get_resident.php'),
        body: json.encode({'user_id': userId}),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('Get Resident Response: ${response.body}'); // For debugging

      if (response.statusCode == 200) {
        final decodedResponse = json.decode(response.body);

        if (decodedResponse == null) {
          throw Exception('No data found');
        }

        // Store resident details in UserCredentials
        if (decodedResponse != null) {
          UserCredentials().setResidentDetails(decodedResponse);

          // Save infra_code to SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(
            'infra_code',
            decodedResponse['infra_code']?.toString() ?? '',
          );
        }

        return decodedResponse;
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('Get Resident Error: $e'); // For debugging
      throw Exception('Failed to load resident details: $e');
    }
  }

  // Get dashboard counts
  Future<Map<String, dynamic>> getDashboardCounts() async {
    try {
      final userId = UserCredentials().user_id;
      final flatNo = UserCredentials().flatNo;
      final infraCode = UserCredentials().infra_code;

      // Validate required data
      if (infraCode == null || infraCode.isEmpty) {
        throw Exception('infra_code is required but not available');
      }

      print('Dashboard Request Parameters:'); // Detailed debug info
      print('userId: $userId');
      print('flatNo: $flatNo');
      print('infraCode: $infraCode');

      final response = await http.post(
        Uri.parse('$baseUrl/get_dashboard_counts.php'),
        body: {
          'user_id': userId ?? '',
          'flat_no': flatNo ?? '',
          'infra_code': infraCode,
        },
      );

      print('Dashboard Raw Response: ${response.body}'); // Debug response

      if (response.statusCode == 200) {
        try {
          final decodedResponse = json.decode(response.body);

          // Debug decoded response
          print('Dashboard Decoded Response: $decodedResponse');

          if (decodedResponse['error'] != null) {
            throw Exception(decodedResponse['error']);
          }

          return {
            'visitors': decodedResponse['visitors']?.toString() ?? '0',
            'events': decodedResponse['events']?.toString() ?? '0',
            'notices': decodedResponse['notices']?.toString() ?? '0',
            'residents': decodedResponse['residents']?.toString() ?? '0',
          };
        } catch (e) {
          print('JSON Decode Error: $e');
          rethrow;
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('Dashboard API Error: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getNoticesdash() async {
    try {
      final infraCode = UserCredentials().infra_code;

      final response = await http.post(
        Uri.parse('$baseUrl/get_notices.php'),
        body: {'infra_code': infraCode ?? ''},
        // Remove JSON headers since we're using form-data
      );

      print('Notices Response: ${response.body}'); // Debug

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['notices'] != null) {
          return List<Map<String, dynamic>>.from(data['notices']);
        }
        return [];
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('Notices Error: $e'); // Debug
      throw Exception('Failed to load notices: $e');
    }
  }

  // Get notices
  Future<List<Map<String, dynamic>>> getNotices() async {
    try {
      final infraCode = UserCredentials().infra_code;
      if (infraCode == null) {
        throw Exception('Infra code not found');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/get_notices.php'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
        body: {'infra_code': infraCode},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('API Response: $data');
        if (data['notices'] != null) {
          return List<Map<String, dynamic>>.from(data['notices']);
        }
        return [];
      } else {
        print('Error Status Code: ${response.statusCode}');
        print('Error Response: ${response.body}');
        throw Exception('Failed to load notices');
      }
    } catch (e) {
      print('Notices API Error: $e');
      throw Exception('Failed to load notices: $e');
    }
  }

  // Add notice
  Future<void> addNotice({
    required String subject,
    required String description,
    required String issuedBy,
    required String infraCode,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add_notice.php'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
        body: {
          'subject': subject,
          'description': description,
          'issued_by': issuedBy,
          'infra_code': infraCode,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] != 'success') {
          print('Add Notice Error: ${data['message']}'); // Debug log
          throw Exception(data['message'] ?? 'Failed to add notice');
        }
      } else {
        throw Exception(
          'Server error (${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Failed to add notice: $e');
    }
  }

  // Get complaints
  Future<List<Map<String, dynamic>>> getComplaints() async {
    try {
      final infraCode = UserCredentials().infra_code;
      if (infraCode == null) {
        throw Exception('Infra code not found');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/get_complaints.php'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
        body: {'infra_code': infraCode},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Complaints API Response: $data');
        if (data['complaints'] != null) {
          return List<Map<String, dynamic>>.from(data['complaints']);
        }
        return [];
      } else {
        throw Exception('Failed to load complaints');
      }
    } catch (e) {
      print('Complaints API Error: $e');
      throw Exception('Failed to load complaints: $e');
    }
  }

  // Add complaint
  Future<void> addComplaint({
    required String category,
    required String description,
  }) async {
    try {
      final userId = UserCredentials().user_id;
      final name = UserCredentials().name;
      final phoneNo = UserCredentials().mobileNo;
      final flatNo = UserCredentials().flatNo;
      final infraCode = UserCredentials().infra_code;

      if (userId == null ||
          name == null ||
          phoneNo == null ||
          flatNo == null ||
          infraCode == null) {
        throw Exception('User credentials not found');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/add_complaint.php'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
        body: {
          'user_id': userId,
          'name': name,
          'category': category,
          'phone_no': phoneNo,
          'flat_no': flatNo,
          'description': description,
          'infra_code': infraCode,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] != 'success') {
          throw Exception(data['message'] ?? 'Failed to add complaint');
        }
      } else {
        throw Exception('Server error (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Failed to add complaint: $e');
    }
  }

  // Method to get the base URL
  String getBaseUrl() {
    return baseUrl;
  }

  Future<void> updateComplaintStatus(String complaintId, String status) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_complaint_status.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({'complaint_id': complaintId, 'status': status}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] != 'success') {
          throw Exception(
            data['message'] ?? 'Failed to update complaint status',
          );
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to update complaint status: $e');
    }
  }

  Future<List<dynamic>> getVisitors(String flatNo) async {
    final response = await http.get(
      Uri.parse('$baseUrl/get_visitors.php?flat_no=$flatNo'),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load visitors');
    }
  }

  Future<List<Map<String, dynamic>>> getMaintenanceRequests(
    String flatNo,
    String infraCode,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/get_maintenance.php'),
        body: {'flat_no': flatNo, 'infra_code': infraCode},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return List<Map<String, dynamic>>.from(data['data']);
        } else {
          throw Exception(data['message']);
        }
      } else {
        throw Exception('Failed to fetch maintenance requests');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

 Future<bool> addMaintenanceRecord({
    required String date,
    required String duration,
    required String type,
    required String amount,
    required String name,
    required String flatNo,
    required String userId,
    required String infraCode,
    File? receiptImage,  // Add this parameter
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/add_maintenance.php'),
      );

      // Add text fields
      request.fields.addAll({
        'date': date,
        'duration': duration,
        'type': type,
        'amount': amount,
        'name': name,
        'flat_no': flatNo,
        'user_id': userId,
        'infra_code': infraCode,
      });

      // Add image if selected
      if (receiptImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'receipt_image',
            receiptImage.path,
          ),
        );
      }

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final jsonData = json.decode(responseData);

      if (jsonData['status'] != 'success') {
        throw jsonData['message'] ?? 'Failed to add maintenance record';
      }

      return true;
    } catch (e) {
      throw Exception('Failed to add maintenance record: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getResidents(String infraCode) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/get_residents.php'),
        body: {'infra_code': infraCode,
          'user_type': UserCredentials().role == '1' ? 'admin' : 'resident'
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data);
      } else {
        throw Exception('Failed to load residents');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<Map<String, dynamic>> getSocietyMaintenanceData(String infraCode) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/get_society_maintenance.php'),
        body: {'infra_code': infraCode},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Maintenance API Response: $data'); // Debug log
        
        if (data['status'] == 'success') {
          return {
            'stats': data['stats'] ?? {},
            'maintenances': List<Map<String, dynamic>>.from(data['maintenances'] ?? []),
          };
        } else {
          throw Exception(data['message'] ?? 'Failed to load maintenance data');
        }
      } else {
        throw Exception('Failed to load maintenance data');
      }
    } catch (e) {
      print('Maintenance Error: $e'); // Debug log
      throw Exception('Error: $e');
    }
  }

  Future<void> updateMaintenanceStatus(
    String transactionId,
    String status,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_maintenance_status.php'),
        body: {'transaction_id': transactionId, 'status': status},
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update status');
      }

      final data = json.decode(response.body);
      if (data['status'] != 'success') {
        throw Exception(data['message']);
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<Map<String, dynamic>> getSocietyProfile(String infraCode) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/get_society_profile.php'),
        body: {'infra_code': infraCode},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'error') {
          throw Exception(data['message']);
        }
        return data['data'];
      } else {
        throw Exception('Failed to load society profile');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<void> addResidentMaintenance({
    required String date,
    required String duration,
    required String type,
    required String amount,
    required String name,
    required String flatNo,
    required String userId,
    required String infraCode,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add_resident_maintenance.php'),
        body: {
          'date': date,
          'duration': duration,
          'type': type,
          'amount': amount,
          'name': name,
          'flat_no': flatNo,
          'user_id': userId,
          'infra_code': infraCode,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] != 'success') {
          throw Exception(data['message']);
        }
      } else {
        throw Exception('Failed to add maintenance');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getEvents(String infraCode) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/get_events.php'),
        body: {'infra_code': infraCode},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return List<Map<String, dynamic>>.from(data['events']);
        } else {
          throw data['message'] ?? 'Failed to fetch events';
        }
      } else {
        throw 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      throw 'Error fetching events: $e';
    }
  }

  Future<Map<String, dynamic>> createEvent(
    Map<String, dynamic> eventData,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/create_event.php'),
        body: eventData,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return data;
        } else {
          throw data['message'] ?? 'Failed to create event';
        }
      } else {
        throw 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      throw 'Error creating event: $e';
    }
  }

  Future<void> updateEventStatus(String eventId, String status) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_event_status.php'),
        body: {'event_id': eventId, 'status': status},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] != 'success') {
          throw data['message'] ?? 'Failed to update event status';
        }
      } else {
        throw 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      throw 'Error updating event status: $e';
    }
  }

  Future<Map<String, dynamic>> addPropertyListing(
    Map<String, dynamic> propertyData,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add_property_listing.php'),
        body: json.encode(propertyData),
        headers: {'Content-Type': 'application/json'},
      );

      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    }
  }

  Future<List<Map<String, dynamic>>> getWings() async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/get_wings.php'),
        body: {'infra_code': UserCredentials().infra_code},
      );

      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        // Convert string values to appropriate numeric types
        return List<Map<String, dynamic>>.from(data['data']).map((wing) {
          return {
            'id': int.parse(wing['id'].toString()),
            'wing_name': wing['wing_name'],
            'maintenance': double.parse(wing['maintenance'].toString()),
            'bhk': int.parse(wing['bhk'].toString()),
            'floors': int.parse(wing['floors'].toString()),
            'flats_per_floor': int.parse(wing['flats_per_floor'].toString()),
            'infra_code': wing['infra_code'],
          };
        }).toList();
      }
      throw Exception(data['message']);
    } catch (e) {
      throw Exception('Failed to fetch wings: $e');
    }
  }

  Future<bool> addWing({
    required String wingName,
    required double maintenance,
    required int bhk,
    required int floors,
    required int flatsPerFloor,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add_wing.php'),
        body: {
          'infra_code': UserCredentials().infra_code,
          'wing_name': wingName,
          'maintenance': maintenance.toString(),
          'bhk': bhk.toString(),
          'floors': floors.toString(),
          'flats_per_floor': flatsPerFloor.toString(),
        },
      );

      final data = json.decode(response.body);
      return data['status'] == 'success';
    } catch (e) {
      throw Exception('Failed to add wing: $e');
    }
  }

  Future<bool> addResident({
    required String name,
    required String mobileNo,
    required String email,
    required String occupation,
    required String wingName,
    required int floor,
    required String flatNo,
    required int totalPersons,
    required int childrens,
    required int seniorCitizens,
    required String infraCode,
    required String role,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add_resident.php'),
        body: {
          'name': name,
          'mobile_no': mobileNo,
          'email': email,
          'occupation': occupation,
          'wing_name': wingName,
          'floor': floor.toString(),
          'flat_no': flatNo,
          'total_persons': totalPersons.toString(),
          'childrens': childrens.toString(),
          'senior_citizens': seniorCitizens.toString(),
          'infra_code': infraCode,
          'role': role,
        },
      );

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        return result['success'] == true;
      }
      return false;
    } catch (e) {
      throw Exception('Failed to add resident: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getWorkers() async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/get_workers.php'),
        body: {'infra_code': UserCredentials().infra_code},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data);
      }
      throw Exception('Failed to fetch workers');
    } catch (e) {
      throw Exception('Failed to fetch workers: $e');
    }
  }

 Future<bool> addWorker({
    required String name,
    required String mobileNo,
    required String email,
    required String department,
    required int age,
    required String address,
    required String infraCode,
    File? profilePhoto,
    File? aadharDocument,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/add_worker.php'),
      );

      // Add text fields
      request.fields.addAll({
        'name': name,
        'mobile_no': mobileNo,
        'email': email,
        'department': department,
        'age': age.toString(),
        'address': address,
        'infra_code': infraCode,
      });

      // Add profile photo if provided
      if (profilePhoto != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'profile_photo',
          profilePhoto.path,
          filename: 'profile_${DateTime.now().millisecondsSinceEpoch}${path.extension(profilePhoto.path)}',
        ));
      }

      // Add aadhar document if provided
      if (aadharDocument != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'aadhar_document',
          aadharDocument.path,
          filename: 'aadhar_${DateTime.now().millisecondsSinceEpoch}${path.extension(aadharDocument.path)}',
        ));
      }

      // Debug log for request data
      print('Sending worker data: ${request.fields}');
      if (request.files.isNotEmpty) {
        print('Files attached: ${request.files.length}');
      }

      // Send request and get response
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      // Debug log for response
      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      // Handle empty response
      if (response.body.isEmpty) {
        print('Empty response received');
        return false;
      }

      // Try to parse response
      try {
        var jsonResponse = json.decode(response.body);
        return jsonResponse['success'] == true;
      } catch (e) {
        print('Error parsing response: $e');
        return false;
      }

    } catch (e) {
      print('Error adding worker: $e');
      return false;
    }
  }

  Future<List<Worker>> getWorkersByDepartment(String department) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/get_workers_by_department.php?department=$department'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Worker.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        throw 'Failed to load workers';
      }
    } catch (e) {
      throw 'Error: $e';
    }
  }

  Future<bool> assignPersonalWorker({
    required String workerId,
    required String flatNo,
    required String infraCode,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/assign_personal_worker.php'),
        body: {
          'worker_id': workerId.toString(),
          'flat_no': flatNo,
          'infra_code': infraCode,
        },
      );

      final data = json.decode(response.body);
      if (response.statusCode != 200) {
        throw Exception('Failed to assign personal worker');
      }
      if (data['success'] != true) {
        throw (data['error'] ?? 'Failed to assign personal worker');
      }
      return data['success'] ?? false;
    } catch (e) {
      throw '$e';
    }
  }

  Future<bool> assignWorker({
    required String workerId,
    required String flatNo,
    required String infraCode,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/assign_worker.php'),
        body: {
          'worker_id': workerId,
          'flat_no': flatNo,
          'infra_code': infraCode,
        },
      );

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        return result['success'] == true;
      }
      return false;
    } catch (e) {
      throw Exception('Failed to assign worker: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getWorkerAssignments(
    String workerId,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/get_worker_assignments.php'),
        body: {
          'worker_id': workerId,
          'infra_code': UserCredentials().infra_code,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data);
      }
      throw Exception('Failed to fetch worker assignments');
    } catch (e) {
      throw Exception('Failed to fetch worker assignments: $e');
    }
  }

  Future<bool> removeWorkerAssignment({
    required String workerId,
    required String flatNo,
    required String infraCode,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/remove_worker_assignment.php'),
        body: {
          'worker_id': workerId,
          'flat_no': flatNo,
          'infra_code': infraCode,
        },
      );

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        return result['success'] == true;
      }
      return false;
    } catch (e) {
      throw Exception('Failed to remove worker assignment: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getAssignedWorkers(String flatNo) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/get_assigned_workers.php'),
        body: {'flat_no': flatNo, 'infra_code': UserCredentials().infra_code},
      );

      if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map<Map<String, dynamic>>((worker) => {
        'user_id': worker['user_id'].toString(), // Convert to String
        'name': worker['name'],
        'department': worker['department'],
        'mobile_no': worker['mobile_no'],
      }).toList();
    } else {
      throw 'Failed to load workers';
    }
    } catch (e) {
      throw Exception('Failed to fetch assigned workers: $e');
    }
  }

  Future<void> deleteAssignedWorker(String workerId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/delete_assigned_worker.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'flat_no': UserCredentials().flatNo,
          'worker_id': workerId,
        }),
      );

      final data = json.decode(response.body);
      if (data['status'] != 'success') {
        throw Exception(data['message'] ?? 'Failed to delete worker');
      }
    } catch (e) {
      throw Exception('Failed to delete worker: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getPropertyListings() async {
    try {
      final userId = UserCredentials().user_id;
      
      final response = await http.post(
        Uri.parse('$baseUrl/get_property_listing.php'),
        body: {
          'user_id': userId,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return List<Map<String, dynamic>>.from(data['listings']);
        }
      }
      return [];
    } catch (e) {
      print('Error fetching property listings: $e');
      return [];
    }
  }

  Future<bool> deletePropertyListing(String propertyId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/delete_property_listing.php'),
        body: {
          'property_id': propertyId,
          'user_id': UserCredentials().user_id,
          'infra_code': UserCredentials().infra_code,
        },
      );

      final data = json.decode(response.body);
      return data['success'] ?? false;
    } catch (e) {
      throw 'Failed to delete property: $e';
    }
  }

  Future<Map<String, dynamic>> checkExistingListing() async {
    try {
      final userId = UserCredentials().user_id;
      final infraCode = UserCredentials().infra_code;
      
      final response = await http.post(
        Uri.parse('$baseUrl/check_existing_listing.php'),
        body: {
          'user_id': userId,
          'infra_code': infraCode,
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return {'has_listing': false, 'listing_details': null};
    } catch (e) {
      print('Error checking existing listing: $e');
      return {'has_listing': false, 'listing_details': null};
    }
  }

  Future<bool> updateResidentAdminStatus(String userId, String infraCode) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_admin_status.php'),
        body: {
          'user_id': userId,
          'infra_code': infraCode,
          'admin_id': UserCredentials().user_id, // Current admin's ID
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['status'] == 'success';
      }
      return false;
    } catch (e) {
      print('Error updating admin status: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> registerResident({
    required String name,
    required String mobileNo,
    required String email,
    required String occupation,
    required String flatNo,
    required String wingName,
    required String floor,
    required String totalPersons,
    required String childrens,
    required String seniorCitizens,
    required String infraCode,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register_resident.php'),
        body: {
          'name': name,
          'mobile_no': mobileNo,
          'email': email,
          'occupation': occupation,
          'flat_no': flatNo,
          'wing_name': wingName,
          'floor': floor,
          'total_persons': totalPersons,
          'childrens': childrens,
          'senior_citizens': seniorCitizens,
          'infra_code': infraCode,
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        
        // Check if response has exception field
        if (body['exception'] != null) {
          return {
            'status': 'error',
            'message': body['exception'],
          };
        }

        if (body['status'] == 'success') {
          return {
            'status': 'success', 
            'message': body['message'],
          };
        } else {
          return {
            'status': 'error',
            'message': body['message'] ?? 'Registration failed',
          };
        }
      }
      
      throw Exception('Server error: ${response.statusCode}');

    } catch (e) {
      print('Register resident error: $e'); // For debugging
      return {
        'status': 'error',
        'message': e.toString().replaceAll('Exception:', '').trim(),
      };
    }
  }

  Future<List<Map<String, dynamic>>> fetchSocieties() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/fetch_societies.php'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return List<Map<String, dynamic>>.from(data['societies']);
        }
      }
      return [];
    } catch (e) {
      print('Error fetching societies: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> addFrequentVisitor({
    required String name,
    required String phoneNo,
    required String visitPurpose,
    required String flatNo,
    String? vehicleNo,
    required String infraCode,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add_frequent_visitor.php'),
        body: {
          'name': name,
          'phone_no': phoneNo,
          'visit_purpose': visitPurpose,
          'flat_no': flatNo,
          'vehicle_no': vehicleNo ?? '',
          'infra_code': infraCode,
          'category': 'warm', // For frequent visitors
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to add visitor');
    } catch (e) {
      return {
        'status': 'error',
        'message': e.toString(),
      };
    }
  }

  Future<List<Vehicle>> getVehicles(String flatNo) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/get_vehicle.php?flat_no=$flatNo'),
      );
     if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return List<Vehicle>.from(data['data'].map((vehicle) => Vehicle.fromJson(vehicle)));
        }
      }
     return [];
    } catch (e) {
      throw 'Failed to load vehicles: $e';
    }
  }

  Future<bool> addVehicle({
    required String type,
    required String number,
    required String color,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add_vehicle.php'),
        body: {
          'type': type,
          'number': number,
          'color': color,
          'flat_no': UserCredentials().flatNo,
          'infra_code': UserCredentials().infra_code,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['status'] == 'success';
      }
      return false;
    } catch (e) {
      print('Error adding vehicle: $e');
      return false;
    }
  }

  Future<void> deleteVehicle(String vehicleId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/delete_vehicle.php?id=$vehicleId'),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to delete vehicle');
      }
    } catch (e) {
      throw 'Failed to delete vehicle: $e';
    }
  }

  Future<List<Map<String, dynamic>>> getWorkersAttendance() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/worker_attendance.php'),
      );
      
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(json.decode(response.body)['data']);
      } else {
        throw json.decode(response.body)['message'] ?? 'Failed to load attendance data';
      }
    } catch (e) {
      throw 'Failed to load attendance data: $e';
    }
  }

  Future<List<Map<String, dynamic>>> getWorkerAttendanceHistory(String workerId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/worker_attendance_history.php?worker_id=$workerId'),
              );
      
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(json.decode(response.body)['data']);
      } else {
        throw json.decode(response.body)['message'] ?? 'Failed to load attendance history';
      }
    } catch (e) {
      throw 'Failed to load attendance history: $e';
    }
  }

  Future<List<Map<String, dynamic>>> getFloorNeighbors() async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/get_floor_neighbors.php'),
        body: {
          'infra_code': UserCredentials().infra_code,
          'flat_no': UserCredentials().flatNo,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return List<Map<String, dynamic>>.from(data['neighbors']);
        } else {
          throw Exception(data['message'] ?? 'Failed to load neighbors');
        }
      } else {
        throw Exception('Server error');
      }
    } catch (e) {
      throw Exception('Failed to fetch neighbors: $e');
    }
  }
  
  // Get society images
  Future<List<SocietyImage>> getSocietyImages(String infraCode) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/get_society_images.php?infra_code=$infraCode'),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => SocietyImage.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load images: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching images: $e');
      throw Exception('Network error: $e');
    }
  }

  // Upload society image
  Future<Map<String, dynamic>> uploadSocietyImage({
    required String infraCode,
    required String title,
    required String category,
    required List<int> imageBytes,
    required String fileName,
  }) async {
    var uri = Uri.parse('$baseUrl/upload_society_image.php');
    var request = http.MultipartRequest('POST', uri);

    // Add text fields
    request.fields.addAll({
      'infra_code': infraCode,
      'title': title,
      'category': category,
    });

    // Add file
    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: fileName,
        contentType: MediaType('image', 'jpeg'),
      ),
    );

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to upload image: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> submitAppIssue({
    required String title,
    required String description,
    required String category,
    required String platform,
    required String userId,
  }) async {
    try {
      // Print request data for debugging
      print('Submitting issue with data:');
      print('Title: $title');
      print('Category: $category');
      print('Device Info: $platform');
      print('User ID: $userId');

      final response = await http.post(
        Uri.parse('$baseUrl/submit-app-issue.php'),
        body: {
          'title': title,
          'description': description,
          'category': category,
          'platform': platform,
          'user_id': userId,
        },
      );

      // Print response for debugging
      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }

      final responseData = json.decode(response.body);
      
      if (responseData['status'] == 'error') {
        throw Exception(responseData['message']);
      }

      return responseData;
    } catch (e) {
      print('Error in submitAppIssue: $e');
      if (e is FormatException) {
        throw Exception('Invalid response format from server');
      }
      throw Exception('Error submitting app issue: $e');
    }
  }

  Future<Map<String, dynamic>> getVisibilityStatus() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/get_visibility.php?user_id=${UserCredentials().user_id}'),
        headers: {  
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Failed to fetch visibility status');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load visibility status: $e');
    }
  }

  Future<void> updateVisibilityStatus(String status) async {
    try {
        final  response =  await http.post(
        Uri.parse('$baseUrl/update_visibility_status.php'),
        body: {
          'user_id': UserCredentials().user_id,
          'visibility': status,
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] != 'success') {
          throw Exception(data['message'] ?? 'Failed to update visibility status');
        } else {
          print('Visibility status updated successfully: $status');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
      
    } catch (e) {
      throw Exception('Failed to update visibility status: $e');
    }
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_password.php'),
        headers: {
          'Accept': 'application/json',
        },
        body: {
          'user_id': UserCredentials().user_id,
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );

      final data = json.decode(response.body);
      if (data['status'] != 'success') {
        throw Exception(data['message'] ?? 'Failed to update password');
      }
    } catch (e) {
      throw Exception('Failed to update password: $e');
    }
  }

  Future<void> updateEmail(String newEmail) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_email.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'user_id': UserCredentials().user_id,
          'new_email': newEmail,
        }),
      );

      final data = json.decode(response.body);
      if (data['status'] != 'success') {
        throw Exception(data['message'] ?? 'Failed to update email');
      }
    } catch (e) {
      throw Exception('Failed to update email: $e');
    }
  }

  Future<void> deleteSocietyDocument(String documentId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/delete_society_document.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'document_id': documentId,
          'user_id': UserCredentials().user_id,
        }),
      );

      final data = json.decode(response.body);
      if (data['status'] != 'success') {
        throw Exception(data['message'] ?? 'Failed to delete document');
      }
    } catch (e) {
      throw Exception('Failed to delete document: $e');
    }
  }

  Future<void> deleteResident(String userId, String infraCode) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/delete_resident.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'user_id': userId,
          'infra_code': infraCode,
          'admin_id': UserCredentials().user_id,
        }),
      );

      final data = json.decode(response.body);
      if (data['status'] != 'success') {
        throw Exception(data['message'] ?? 'Failed to delete resident');
      }
    } catch (e) {
      throw Exception('Failed to delete resident: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchOccupations() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/get_occupations.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return List<Map<String, dynamic>>.from(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Failed to fetch occupations');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load occupations: $e');
    }
  }

  Future<void> updateWorker({
    required String userId,
    required String name,
    required String mobileNo,
    required String department,
    required int age,
    required String address,
    String? email,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_worker.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': userId,
          'name': name,
          'mobile_no': mobileNo,
          'email': email,
          'age': age,
          'address': address,
          'department': department,
        }),
      );

      final data = json.decode(response.body);
      if (data['status'] != 'success') {
        throw Exception(data['message']);
      }
    } catch (e) {
      throw Exception('Failed to update worker: $e');
    }
  }

  Future<void> deleteWorker(String userId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/delete_worker.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': userId}),
      );

      final data = json.decode(response.body);
      if (data['status'] != 'success') {
        throw Exception(data['message']);
      }
    } catch (e) {
      throw Exception('Failed to delete worker: $e');
    }
  }

  Future<bool> updateResidentStatus(String userId, String infraCode, bool isActive) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_resident_status.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': userId,
          'infra_code': infraCode,
          'status': isActive,
        }),
      );

      final data = json.decode(response.body);
      if (data['status'] != 'success') {
        throw Exception(data['message']);
      }
      return true;
    } catch (e) {
      throw Exception('Failed to update resident status: $e');
    }
  }

  Future<String> getResidentStatus(String userId, String infraCode) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/get_resident_status.php?user_id=$userId&infra_code=$infraCode'
        ),
      );

      final data = json.decode(response.body);
      if (data['status'] != 'success') {
        throw Exception(data['message']);
      }

      return data['data']['is_active'];
    } catch (e) {
      throw Exception('Failed to fetch resident status: $e');
    }
  }

  Future<bool> updateResidentWingAdminStatus(String userId, String infraCode) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_wing_admin_status.php'),
        body: {
          'user_id': userId,
          'infra_code': infraCode,
          'admin_id': UserCredentials().user_id, // Current admin's ID
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['status'] == 'success';
      }
      return false;
    } catch (e) {
      print('Error updating wing admin status: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getSocietyExpenses(String infraCode) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/get_society_expenses.php?infra_code=$infraCode'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch expenses: Server error');
      }

      final data = json.decode(response.body);
      if (data['status'] != 'success') {
        throw data['message'] ?? 'Failed to fetch expenses';
      }

      return List<Map<String, dynamic>>.from(data['expenses']);
    } catch (e) {
      throw Exception('Failed to fetch expenses: $e');
    }
  }

  Future<bool> addSocietyExpense({
    required String name,
    required String amount,
    required String date,
    required String paymentType,
    required String expenseType,
    required String infraCode,
    File? expenseImage,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/add_society_expense.php'),
      );

      request.fields.addAll({
        'name': name,
        'amount': amount,
        'date': date,
        'payment_type': paymentType,
        'expenses_type': expenseType,
        'infra_code': infraCode,
      });

      if (expenseImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'expense_image',
            expenseImage.path,
          ),
        );
      }

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final jsonData = json.decode(responseData);

      if (jsonData['status'] != 'success') {
        throw jsonData['message'] ?? 'Failed to add expense';
      }

      return true;
    } catch (e) {
      throw Exception('Failed to add expense: $e');
    }
  }

  Future<Map<String, dynamic>> getSocietyStats(String infraCode) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/get_society_stats.php?infra_code=$infraCode'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch stats');
      }

      final data = json.decode(response.body);
      if (data['status'] != 'success') {
        throw data['message'] ?? 'Failed to fetch stats';
      }

      return data['stats'];
    } catch (e) {
      throw Exception('Failed to fetch stats: $e');
    }
  }
  Future<Map<String, dynamic>> getRentals() async {
    try {
      final flatNo = UserCredentials().flatNo;
      final infraCode = UserCredentials().infra_code;
      
      if (flatNo == null || infraCode == null) {
        throw Exception('Missing required parameters: flat_no or infra_code');
      }
      
      final response = await http.post(
        Uri.parse('$baseUrl/get_rentals.php'),
        body: {
          'flat_no': flatNo,
          'infra_code': infraCode,
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('Get Rentals Error: $e');
      throw Exception('Failed to load rental details: $e');
    }
  }
  
  Future<Map<String, dynamic>> addRental({
    required String name,
    required String mobileNo,
    required String email,
    required String occupation,
    required String wingName,
    required String floor,
    required String flatNo,
    required String totalPersons,
    required String childrens,
    required String seniorCitizens,
    required String infraCode,
    required String dateOfJoining,
    String endDate = '',
    String rentAmount = '',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add_rental.php'),
        body: {
          'name': name,
          'mobile_no': mobileNo,
          'email': email,
          'occupation': occupation,
          'wing_name': wingName,
          'floor': floor,
          'flat_no': flatNo,
          'total_persons': totalPersons,
          'childrens': childrens,
          'senior_citizens': seniorCitizens,
          'infra_code': infraCode,
          'date_of_joining': dateOfJoining,
          'end_date': endDate,
          'rent_amount': rentAmount,
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('Add Rental Error: $e');
      throw Exception('Failed to add rental: $e');
    }
  }
  
  // Delete rental
  Future<Map<String, dynamic>> deleteRental({
    required String userId,
    required String infraCode,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/delete_rental.php'),
        body: {
          'user_id': userId,
          'infra_code': infraCode,
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('Delete Rental Error: $e');
      throw Exception('Failed to delete rental: $e');
    }
  }

  Future<bool> addWingTransaction({
    required String remarks,
    required String date,
    String? duration,
    required String transactionType,
    required String paymentMode,
    required String amount,
    required String category,
    required String infraCode,
    File? receiptImage,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/add_wing_transaction.php'),
      );

      request.fields.addAll({
        'user_id': UserCredentials().user_id ?? '',
        'wing_name': UserCredentials().wingName ?? '',
        'flat_no': UserCredentials().flatNo ?? '',
        'remarks': remarks,
        'date': date,
        'transaction_type': transactionType,
        'payment_mode': paymentMode,
        'amount': amount,
        'category': category,
        'infra_code': infraCode,
      });

      if (duration != null) {
        request.fields['duration'] = duration;
      }

      if (receiptImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'receipt_image',
            receiptImage.path,
          ),
        );
      }

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final jsonData = json.decode(responseData);

      if (jsonData['status'] != 'success') {
        throw jsonData['message'] ?? 'Failed to add transaction';
      }

      return true;
    } catch (e) {
      throw Exception('Failed to add transaction: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getWingTransactions({
    required String infraCode,
    required String wingName,
  }) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/get_wing_transactions.php?infra_code=$infraCode&wing_name=$wingName',
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch transactions');
      }

      final data = json.decode(response.body);
      if (data['status'] != 'success') {
        throw data['message'] ?? 'Failed to fetch transactions';
      }

      return List<Map<String, dynamic>>.from(data['transactions']);
    } catch (e) {
      throw Exception('Failed to fetch transactions: $e');
    }
  }

  Future<Map<String, dynamic>> getWingStats(String infraCode, String wingName) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/get_wing_stats.php?infra_code=$infraCode&wing_name=$wingName',
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch stats');
      }

      final data = json.decode(response.body);
      if (data['status'] != 'success') {
        throw data['message'] ?? 'Failed to fetch stats';
      }

      return data['stats'];
    } catch (e) {
      throw Exception('Failed to fetch stats: $e');
    }
  }

  Future<void> saveFcmToken() async {
  try {
    final String? token = await FirebaseMessaging.instance.getToken();
    final String? flatNo = UserCredentials().flatNo;
    final String? infraCode = UserCredentials().infra_code;
 

    // Check if required values are available
    if (token == null || flatNo == null || infraCode == null) {
      print('Missing required data for FCM token save:');
      print('Token: ${token ?? 'missing'}');
      print('Flat No: ${flatNo ?? 'missing'}');
    
      return;
    }

    final response = await http.post(
      Uri.parse('$baseUrl/save_fcm_token.php'),
      body: {
        'flat_no': flatNo,
        'token': token,
        'infra_code': infraCode,
        'user_id': UserCredentials().user_id ?? '',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        print('FCM token saved successfully');
      } else {
        print('Failed to save FCM token: ${data['message']}');
      }
    } else {
      print('Server error while saving FCM token: ${response.statusCode}');
    }
  } catch (e) {
    print('Error saving FCM token: $e');
  }
}

  Future<List<Map<String, dynamic>>> getAgencies() async {
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/get_agencies.php'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch agencies');
    }

    final data = json.decode(response.body);
    if (data['status'] != 'success') {
      throw data['message'] ?? 'Failed to fetch agencies';
    }

    return List<Map<String, dynamic>>.from(data['agencies']);
  } catch (e) {
    throw Exception('Failed to fetch agencies: $e');
  }
}
}

