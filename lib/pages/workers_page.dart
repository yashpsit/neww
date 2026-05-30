// ignore_for_file: no_leading_underscores_for_local_identifiers

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_drawer.dart';
import '../user_credentials.dart';
import '../pages/worker_profile_page.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class WorkersPage extends StatefulWidget {
  const WorkersPage({super.key});

  @override
  State<WorkersPage> createState() => _WorkersPageState();
}

class _WorkersPageState extends State<WorkersPage> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _workers = [];
  final Map<String, bool> _expandedSections = {
    'Security': false,
    'Cleaning': false,
    'Driver': false,
    'Gardener': false,
    'Others': false,
  };

  // Validation constants
  static final _nameRegex = RegExp(r'^[a-zA-Z\s]{3,50}$');
  static final _phoneRegex = RegExp(r'^\d{10}$');
  static final _emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,}$');

  @override
  void initState() {
    super.initState();
    _fetchWorkers();
  }

  Future<void> _fetchWorkers() async {
    try {
      final workers = await ApiService().getWorkers();
      setState(() {
        _workers = workers;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
      setState(() => _isLoading = false);
    }
  }

  Future<File?> _pickImage(bool isProfile) async {
    try {
      final XFile? image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        imageQuality: 80,
      );
      if (image != null) {
        return File(image.path);
      }
    } catch (e) {
      print('Error picking image: $e');
    }
    return null;
  }

  Widget _buildImagePreview(File? image, VoidCallback onPick, String label) {
    return Container(
      width: double.infinity,
      height: 120,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: image == null
          ? InkWell(
              onTap: onPick,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 32,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Upload $label',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          : Stack(
              children: [
                Center(
                  child: Image.file(
                    image,
                    fit: BoxFit.cover,
                    height: 120,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () => setState(() {
                      if (label.contains('Profile')) {
                      } else {
                      }
                    }),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildDashboardStats() {
    // Calculate various stats
    final totalWorkers = _workers.length;
    final departmentsCount = _workers.map((w) => w['department']).toSet().length;
    
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStatCard(
                  title: 'Total Workers',
                  value: totalWorkers.toString(),
                  icon: Icons.groups_rounded,
                  color: Theme.of(context).primaryColor,
                ),
                _buildStatCard(
                  title: 'Departments',
                  value: departmentsCount.toString(),
                  icon: Icons.category_outlined,
                  color: Colors.orange,
                ),
                _buildStatCard(
                  title: 'Recent Additions',
                  value: _workers
                      .where((w) => DateTime.parse(w['created_at'])
                          .isAfter(DateTime.now().subtract(const Duration(days: 30))))
                      .length
                      .toString(),
                  subtitle: 'Last 30 days',
                  icon: Icons.person_add_outlined,
                  color: Colors.blue,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    String? subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }


  Widget _buildDepartmentSections() {
    final Map<String, List<Map<String, dynamic>>> workersByDepartment = {};
    for (var worker in _workers) {
      final dept = worker['department'] as String;
      if (!workersByDepartment.containsKey(dept)) {
        workersByDepartment[dept] = [];
      }
      workersByDepartment[dept]!.add(worker);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
         
          
          ...workersByDepartment.entries.map((entry) {
            final department = entry.key;
            final departmentWorkers = entry.value;

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
              child: Column(
                children: [
                  ListTile(
                    onTap: () => setState(() {
                      _expandedSections[department] =
                          !(_expandedSections[department] ?? false);
                    }),
                    contentPadding: const EdgeInsets.all(16),
                    leading: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getDepartmentIcon(department),
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(
                      department,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Text(
                      '${departmentWorkers.length} Workers',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    trailing: AnimatedRotation(
                      turns: _expandedSections[department] ?? false ? 0.25 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        Icons.arrow_forward_ios,
                        size: 20,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  AnimatedCrossFade(
                    firstChild: Container(),
                    secondChild: Column(
                      children: departmentWorkers.map((worker) {
                        return _buildWorkerListItem(worker, showDepartment: false);
                      }).toList(),
                    ),
                    crossFadeState: _expandedSections[department] ?? false
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 300),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // Add this method to handle responsive layout
  bool isSmallScreen(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const CustomDrawer(),
      appBar: CustomAppBar(
        title: 'Society Workers',
        showBackButton: false,
        actions: [
          if (!isSmallScreen(context))
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.groups_rounded,
                    size: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_workers.length} Workers',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _buildDashboardStats(),
                    ),
                    SliverToBoxAdapter(
                      child: _buildDepartmentSections(),
                    ),
                  ],
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddWorkerDialog,
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Add Worker'),
      ),
    );
  }

  IconData _getDepartmentIcon(String department) {
    switch (department.toLowerCase()) {
      case 'security':
        return Icons.security_outlined;
      case 'cleaning':
        return Icons.cleaning_services_outlined;
      case 'driver':
        return Icons.drive_eta_outlined;
      case 'gardener':
        return Icons.grass_outlined;
      case 'maid':
        return Icons.cleaning_services_outlined;
      case 'cook':
        return Icons.restaurant_outlined;
      case 'tuition teacher':
        return Icons.school_outlined;
      default:
        return Icons.work_outline;
    }
  }

  Widget _buildWorkerListItem(Map<String, dynamic> worker, {bool showDepartment = true}) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkerProfilePage(worker: worker),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Hero(
                tag: 'worker_${worker['user_id']}',
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  backgroundImage: worker['profile_photo'] != null
                      ? NetworkImage('${ApiService.baseUrl}${worker['profile_photo']}')
                      : null,
                  child: worker['profile_photo'] == null
                      ? Text(
                          worker['name'][0].toUpperCase(),
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    worker['name'],
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (showDepartment) ...[
                    const SizedBox(height: 4),
                    Text(worker['department']),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.phone_outlined,
                        size: 14,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 4),
                      Text(worker['mobile_no'].toString()),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_vert,
                  color: Colors.grey[600],
                  size: 20,
                ),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'view',
                    child: Text('View Profile'),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete',
                      style: TextStyle(color: Colors.red[400]),
                    ),
                  ),
                ],
                onSelected: (value) async {
                  switch (value) {
                    case 'view':
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => WorkerProfilePage(worker: worker),
                        ),
                      );
                      break;
                    case 'edit':
                      final result = await _showEditWorkerDialog(worker);
                      if (result == true) {
                        await _fetchWorkers();
                      }
                      break;
                    case 'delete':
                      final confirmed = await _confirmDeleteWorker(worker);
                      if (confirmed == true) {
                        try {
                          await ApiService().deleteWorker(worker['user_id'].toString());
                          await _fetchWorkers();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Worker deleted successfully'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error deleting worker: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      }
                      break;
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddWorkerDialog() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final mobileController = TextEditingController();
    final emailController = TextEditingController();
    final ageController = TextEditingController();
    final addressController = TextEditingController();
    String selectedDepartment = 'Maid';
    int currentStep = 0;
    File? tempProfilePhoto;
    File? tempAadharDocument;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: 600,
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: StatefulBuilder(
              builder: (context, setState) => Form(
                key: formKey,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.white,
                            child: Icon(Icons.person_add, color: Theme.of(context).primaryColor),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Add New Worker',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Step ${currentStep + 1} of 3',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    LinearProgressIndicator(
                      value: (currentStep + 1) / 3,
                      backgroundColor: Colors.grey[200],
                      color: Theme.of(context).primaryColor,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: List.generate(3, (index) {
                                  final isActive = currentStep >= index;
                                  return Expanded(
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      child: Column(
                                        children: [
                                          CircleAvatar(
                                            radius: 20,
                                            backgroundColor: isActive
                                                ? Theme.of(context).primaryColor
                                                : Colors.grey[300],
                                            child: Text(
                                              '${index + 1}',
                                              style: TextStyle(
                                                color: isActive ? Colors.white : Colors.grey[600],
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            ['Basic Info', 'Contact', 'Documents'][index],
                                            style: TextStyle(
                                              color: isActive
                                                  ? Theme.of(context).primaryColor
                                                  : Colors.grey[600],
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ),
                              const SizedBox(height: 32),
                              if (currentStep == 0) ...[
                                _buildFormField(
                                  controller: nameController,
                                  label: 'Full Name',
                                  icon: Icons.person_outline,
                                  helperText: 'Enter 3-50 characters, letters only',
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Name is required';
                                    }
                                    if (!_nameRegex.hasMatch(value)) {
                                      return 'Enter valid name (3-50 letters)';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                _buildDropdownField(
                                  value: selectedDepartment,
                                  label: 'Department',
                                  icon: Icons.work_outline,
                                  items: const ['Maid', 'Security', 'Cook', 'Driver', 'Gardener', 'Milkman',
                                    'Tuition Teacher', 'Laundry', 'Flower Delivery', 'Scrap Dealer'],
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please select a department';
                                    }
                                    return null;
                                  },
                                  onChanged: (value) {
                                    setState(() => selectedDepartment = value!);
                                  },
                                ),
                                const SizedBox(height: 16),
                                _buildFormField(
                                  controller: ageController,
                                  label: 'Age',
                                  icon: Icons.cake_outlined,
                                  keyboardType: TextInputType.number,
                                  maxLength: 2,
                                  helperText: 'Age must be between 18-80 years',
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Age is required';
                                    }
                                    final age = int.tryParse(value);
                                    if (age == null) {
                                      return 'Enter valid age';
                                    }
                                    if (age < 18) {
                                      return 'Worker must be at least 18 years old';
                                    }
                                    if (age > 80) {
                                      return 'Age cannot exceed 80 years';
                                    }
                                    return null;
                                  },
                                ),
                              ] else if (currentStep == 1) ...[
                                _buildFormField(
                                  controller: mobileController,
                                  label: 'Mobile Number',
                                  icon: Icons.phone_outlined,
                                  keyboardType: TextInputType.phone,
                                  maxLength: 10,
                                  helperText: 'Enter 10-digit mobile number',
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Mobile number is required';
                                    }
                                    if (!_phoneRegex.hasMatch(value)) {
                                      return 'Enter valid 10-digit mobile number';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                _buildFormField(
                                  controller: emailController,
                                  label: 'Email',
                                  icon: Icons.email_outlined,
                                  keyboardType: TextInputType.emailAddress,
                                  helperText: 'Enter valid email address',
                                  validator: (value) {
                                    if (value != null && value.isNotEmpty && !_emailRegex.hasMatch(value)) {
                                      return 'Enter valid email address';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                _buildFormField(
                                  controller: addressController,
                                  label: 'Address',
                                  icon: Icons.location_on_outlined,
                                  maxLines: 3,
                                  helperText: 'Enter complete address with pincode',
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Address is required';
                                    }
                                    if (value.length < 10) {
                                      return 'Address is too short';
                                    }
                                    if (value.length > 200) {
                                      return 'Address is too long';
                                    }
                                    return null;
                                  },
                                ),
                              ] else ...[
                                _buildImagePreview(
                                  tempProfilePhoto,
                                  () async {
                                    final image = await _pickImage(true);
                                    if (image != null) {
                                      setState(() => tempProfilePhoto = image);
                                    }
                                  },
                                  'Profile Photo',
                                ),
                                _buildImagePreview(
                                  tempAadharDocument,
                                  () async {
                                    final image = await _pickImage(false);
                                    if (image != null) {
                                      setState(() => tempAadharDocument = image);
                                    }
                                  },
                                  'Aadhar Document (with address)',
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        border: Border(top: BorderSide(color: Colors.grey[200]!)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (currentStep > 0)
                            TextButton.icon(
                              onPressed: () => setState(() => currentStep--),
                              icon: const Icon(Icons.arrow_back),
                              label: const Text('Back'),
                            )
                          else
                            const SizedBox.shrink(),
                          ElevatedButton(
                            onPressed: () {
                              if (currentStep < 2) {
                                setState(() => currentStep++);
                              } else {
                                if (formKey.currentState?.validate() ?? false) {
                                  ApiService().addWorker(
                                    name: nameController.text,
                                    mobileNo: mobileController.text,
                                    email: emailController.text,
                                    department: selectedDepartment,
                                    age: int.parse(ageController.text),
                                    address: addressController.text,
                                    infraCode: UserCredentials().infra_code ?? '',
                                    profilePhoto: tempProfilePhoto,
                                    aadharDocument: tempAadharDocument,
                                  ).then((success) {
                                    Navigator.pop(context);
                                    if (success) {
                                      _fetchWorkers();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Worker added successfully'),
                                        ),
                                      );
                                    }
                                  }).catchError((e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Error: ${e.toString()}'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  });
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(currentStep == 2 ? 'Submit' : 'Continue'),
                                const SizedBox(width: 8),
                                Icon(
                                  currentStep == 2
                                      ? Icons.check
                                      : Icons.arrow_forward,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int? maxLines = 1,
    int? maxLength,
    String? Function(String?)? validator,
    String? helperText,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: '$label*',
        helperText: helperText,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      keyboardType: keyboardType,
      maxLines: maxLines,
      maxLength: maxLength,
      validator: validator,
    );
  }

  Widget _buildDropdownField({
    required String value,
    required String label,
    required IconData icon,
    required List<String> items,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      items: items.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }

  Future<bool?> _showEditWorkerDialog(Map<String, dynamic> worker) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: worker['name']);
    final mobileController = TextEditingController(text: worker['mobile_no'].toString());
    final emailController = TextEditingController(text: worker['email']);
    final ageController = TextEditingController(text: worker['age'].toString());
    final addressController = TextEditingController(text: worker['address']);
    String selectedDepartment = worker['department'];
    // ignore: unused_local_variable
    int _selectedTab = 0;

    return showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: DefaultTabController(
            length: 3,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with Worker Info
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).primaryColor,
                        Theme.of(context).primaryColor.withOpacity(0.8),
                      ],
                    ),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.white,
                            child: Text(
                              worker['name'][0].toUpperCase(),
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  worker['name'],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  worker['department'],
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      TabBar(
                        onTap: (index) => setState(() => _selectedTab = index),
                        isScrollable: true,
                        tabs: [
                          Tab(
                            child: Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: const [
                                Icon(Icons.person_outline, size: 20),
                                Text('Basic'),
                              ],
                            ),
                          ),
                          Tab(
                            child: Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: const [
                                Icon(Icons.contact_phone_outlined, size: 20),
                                Text('Contact'),
                              ],
                            ),
                          ),
                          Tab(
                            child: Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: const [
                                Icon(Icons.work_outline, size: 20),
                                Text('Work'),
                              ],
                            ),
                          ),
                        ],
                        indicatorColor: Colors.white,
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.white70,
                      ),
                    ],
                  ),
                ),
                // Form Content in TabBarView
                Flexible(
                  child: Container(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.5,
                    ),
                    child: Form(
                      key: formKey,
                      child: TabBarView(
                        children: [
                          // Basic Info Tab
                          SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                _buildFormField(
                                  controller: nameController,
                                  label: 'Full Name',
                                  icon: Icons.person_outline,
                                  validator: (value) {
                                    if (value?.isEmpty ?? true) {
                                      return 'Name is required';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                _buildFormField(
                                  controller: ageController,
                                  label: 'Age',
                                  icon: Icons.cake_outlined,
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value?.isEmpty ?? true) return 'Required';
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          // Contact Tab
                          SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                _buildFormField(
                                  controller: mobileController,
                                  label: 'Mobile Number',
                                  icon: Icons.phone_outlined,
                                  keyboardType: TextInputType.phone,
                                ),
                                const SizedBox(height: 16),
                                _buildFormField(
                                  controller: emailController,
                                  label: 'Email',
                                  icon: Icons.email_outlined,
                                ),
                                const SizedBox(height: 16),
                                _buildFormField(
                                  controller: addressController,
                                  label: 'Address',
                                  icon: Icons.location_on_outlined,
                                  maxLines: 3,
                                ),
                              ],
                            ),
                          ),
                          // Work Tab
                          SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                _buildDropdownField(
                                  value: selectedDepartment,
                                  label: 'Department',
                                  icon: Icons.work_outline,
                                  items: const ['Maid', 'Security', 'Cook', 'Driver', 
                                    'Gardener', 'Others'],
                                  onChanged: (value) {
                                    if (value != null) {
                                      selectedDepartment = value;
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Action Buttons
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    border: Border(top: BorderSide(color: Colors.grey[200]!)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () async {
                          if (formKey.currentState?.validate() ?? false) {
                            try {
                              await ApiService().updateWorker(
                                userId: worker['user_id'].toString(),
                                name: nameController.text,
                                mobileNo: mobileController.text,
                                email: emailController.text,
                                age: int.parse(ageController.text),
                                address: addressController.text,
                                department: selectedDepartment,
                              );
                              if (mounted) {
                                Navigator.pop(context, true);
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(e.toString()),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Save Changes'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDeleteWorker(Map<String, dynamic> worker) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Worker'),
        content: Text(
          'Are you sure you want to delete ${worker['name']}? This action cannot be undone.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
