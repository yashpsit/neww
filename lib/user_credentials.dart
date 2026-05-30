import 'package:shared_preferences/shared_preferences.dart';

class UserCredentials {
  static final UserCredentials _instance = UserCredentials._internal();

  factory UserCredentials() => _instance;

  UserCredentials._internal();

  String? email;
  String? user_id;
  String? role;
  
  // Resident details
  String? name;
  String? flatNo;
  String? mobileNo;
  String? floor;
  String? occupation;
  String? wingName;
  String? totalPersons;
  String? childrens;
  String? seniorCitizens;
  String? infra_code;
  String? status;
  String? infraCategory;
  String? isVisible;
  Map<String, dynamic>? additionalDetails;
  
  // Rental details for role 3 users
  Map<String, dynamic>? rentalDetails;

  void setResidentDetails(Map<String, dynamic> data) {
    print('Setting resident details with data: $data'); // Debug incoming data
    
    name = data['name']?.toString();
    flatNo = data['flat_no']?.toString();
    mobileNo = data['mobile_no']?.toString();
    floor = data['floor']?.toString();
    occupation = data['occupation']?.toString();
    wingName = data['wing_name']?.toString();
    totalPersons = data['total_persons']?.toString();
    childrens = data['childrens']?.toString();
    seniorCitizens = data['senior_citizens']?.toString();  
    infra_code = data['infra_code']?.toString();  
    status = data['status']?.toString();
    infraCategory = data['category']?.toString();
    isVisible = data['is_visible']?.toString(); // Assuming this is a string field
    // Store any additional fields that might come from the API
    additionalDetails = Map<String, dynamic>.from(data);
    
    // Debug print to verify all fields were set
    print('Resident details set: \n'
        'Name: $name\n'
        'Flat No: $flatNo\n'
        'Mobile: $mobileNo\n'
        'Floor: $floor\n'
        'Occupation: $occupation\n'
        'Wing Name: $wingName\n'
        'Total Persons: $totalPersons\n'
        'Children: $childrens\n'
        'Senior Citizens: $seniorCitizens\n'
        'Status: $status\n'
        'Infra Code: $infra_code\n'
        'Infra Category: $infraCategory\n'
        'Is Visible: $isVisible\n'
        );

  }

  void clearCredentials() {
    email = null;
    user_id = null;
    role = null;
    name = null;
    flatNo = null;
    mobileNo = null;
    floor = null;
    occupation = null;
    wingName = null;
    infra_code = null;
    status = null;
    totalPersons = null;
    additionalDetails = null;
    childrens = null;
    seniorCitizens = null;
    infraCategory = null;
    isVisible = null;
    rentalDetails = null;
  }

  Future<void> updateEmail(String newEmail) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('email', newEmail);
    email = newEmail;
  }

  @override
  String toString() {
    return 'UserCredentials{\n'
        '  email: $email,\n'
        '  user_id: $user_id,\n'
        '  role: $role,\n'
        '  name: $name,\n'
        '  flatNo: $flatNo,\n'
        '  mobileNo: $mobileNo,\n'
        '  floor: $floor,\n'
        '  occupation: $occupation,\n'
        '  wingName: $wingName,\n'
        '  totalPersons: $totalPersons,\n'
        '  childrens: $childrens,\n'
        '  seniorCitizens: $seniorCitizens,\n'
        '  infra_code: $infra_code\n'
        '  status: $status,\n'
        '  infraCategory: $infraCategory,\n'
        '  isVisible: $isVisible,\n'
        '  rentalDetails: $rentalDetails,\n'
        '}';
  }
}