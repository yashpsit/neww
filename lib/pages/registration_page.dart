import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:neww/main.dart';
import '../services/api_service.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String _errorMessage = '';

  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _occupationController = TextEditingController();
  final _flatNoController = TextEditingController();
  final _wingNameController = TextEditingController();
  final _floorController = TextEditingController();
  final _totalPersonsController = TextEditingController();
  final _childrensController = TextEditingController();
  final _seniorCitizensController = TextEditingController();

  String? _selectedInfraCode;
  String? _selectedInfraCategory;
  String? _selectedOccupation;
  List<Map<String, dynamic>> _societies = [];
  List<Map<String, dynamic>> _occupations = [];

  @override
  void initState() {
    super.initState();
    _loadSocieties();
    _loadOccupations();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _occupationController.dispose();
    _flatNoController.dispose();
    _wingNameController.dispose();
    _floorController.dispose();
    _totalPersonsController.dispose();
    _childrensController.dispose();
    _seniorCitizensController.dispose();
    super.dispose();
  }

  Future<void> _loadSocieties() async {
    try {
      final societies = await ApiService().fetchSocieties();
      if (mounted) {
        setState(() {
          _societies = societies;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _loadOccupations() async {
    try {
      final occupations = await ApiService().fetchOccupations();
      if (mounted) {
        setState(() {
          _occupations = occupations;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await ApiService().registerResident(
        name: _nameController.text,
        mobileNo: _mobileController.text,
        email: _emailController.text,
        occupation: _selectedOccupation ?? '',
        flatNo: _flatNoController.text,
        wingName: _selectedInfraCategory == 'Society' ? '' : _wingNameController.text,
        floor: _selectedInfraCategory == 'Society' ? '' : _floorController.text,
        totalPersons: _totalPersonsController.text.isEmpty ? '0' : _totalPersonsController.text,
        childrens: _childrensController.text.isEmpty ? '0' : _childrensController.text,
        seniorCitizens: _seniorCitizensController.text.isEmpty ? '0' : _seniorCitizensController.text,
        infraCode: _selectedInfraCode!,
      );

      if (mounted) {
        if (response['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registration successful!'),
              backgroundColor: Colors.green,
            ),
          );
          await flutterLocalNotificationsPlugin.show(
            1,
            'Registration Successfull',
            'Your Registration has been successfull. Please check your email for your Login Credentials.',
            NotificationDetails(
              android: AndroidNotificationDetails(
              'maintenance_channel',
              'Maintenance Notifications',
              importance: Importance.high,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
              ),
            ),
          );
          Navigator.pop(context); // Return to login page
        } else {
          setState(() {
            _errorMessage = response['message'] ?? 'Registration failed';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          color: Colors.grey[800],
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Create Account',
          style: TextStyle(
            color: Colors.grey[800],
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome to ResiGo',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please fill in your details to get started',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildListDelegate([
                  _buildSection(
                    title: 'Society Details',
                    children: [_buildSocietyContent()],
                  ),
                  _buildSection(
                    title: 'Personal Information',
                    children: [_buildPersonalContent()],
                  ),
                  _buildSection(
                    title: 'Residence Details',
                    children: [_buildResidenceContent()],
                  ),
                  _buildSection(
                    title: 'Family Information',
                    children: [_buildFamilyContent()],
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.grey[200]!),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_errorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    _errorMessage,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              FilledButton(
                onPressed: !_isLoading ? _register : null,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  backgroundColor: Theme.of(context).primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Create Account',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSocietyContent() {
    return _buildDropdownField(
      value: _selectedInfraCode,
      items: _societies.map((society) {
        return DropdownMenuItem<String>(
          value: society['infra_code'].toString(),
          child: Text(society['infra_name'].toString()),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedInfraCode = value;
          // Find and set the category of selected society
          if (value != null) {
            final selectedSociety = _societies.firstWhere(
              (society) => society['infra_code'].toString() == value,
            );
            _selectedInfraCategory = selectedSociety['category'];
            
            // Clear wing name and floor if society type
            if (_selectedInfraCategory == 'Society') {
              _wingNameController.clear();
              _floorController.clear();
            }
          }
        });
      },
      label: 'Select Society',
      icon: Icons.apartment,
      validator: (value) => value == null ? 'Please select a society' : null,
    );
  }

  Widget _buildPersonalContent() {
    return Column(
      children: [
        _buildTextField(
          controller: _nameController,
          label: 'Full Name',
          icon: Icons.person_outline,
          validator: (value) {
            if (value?.isEmpty ?? true) return 'Name is required';
            return null;
          },
        ),
        _buildTextField(
          controller: _mobileController,
          label: 'Mobile Number',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (value) {
            if (value?.isEmpty ?? true) return 'Mobile number is required';
            if (value!.length != 10) return 'Enter valid 10-digit number';
            return null;
          },
        ),
        _buildTextField(
          controller: _emailController,
          label: 'Email',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value?.isEmpty ?? true) return 'Email is required';
            if (!value!.contains('@')) return 'Enter valid email';
            return null;
          },
        ),
        _buildDropdownField(
          value: _selectedOccupation,
          items: _occupations.map((occupation) {
            return DropdownMenuItem<String>(
              value: occupation['occupation_name'].toString(),
              child: Text(occupation['occupation_name'].toString()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedOccupation = value;
            });
          },
          label: 'Occupation',
          icon: Icons.work_outline,
          validator: (value) {
            if (value?.isEmpty ?? true) return 'Occupation is required';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildResidenceContent() {
    return Column(
      children: [
      _buildTextField(
        controller: _flatNoController,
        label: 'Flat Number',
        icon: Icons.home_outlined,
        placeholder: _selectedInfraCategory == 'Society' ? 'Example: A-101' : 'Example: B-1204',
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\-]')),
          TextInputFormatter.withFunction((oldValue, newValue) {
            if (newValue.text.length < oldValue.text.length) {
              return newValue;
            }
            
            var text = newValue.text.toUpperCase();
            if (text.length == 1 && !text.contains('-')) {
              text = text.replaceAll(RegExp(r'[^A-Z]'), '');
            } else if (text.length == 2 && !text.contains('-')) {
              text = '${text[0]}-${text[1]}';
            }
            
            int maxLength = _selectedInfraCategory == 'Society' ? 5 : 6;
            if (text.length > maxLength) {
              text = text.substring(0, maxLength);
            }
            
            return TextEditingValue(
              text: text,
              selection: TextSelection.collapsed(offset: text.length),
            );
          }),
        ],
        validator: (value) {
          if (value?.isEmpty ?? true) return 'Flat number is required';
          final pattern = _selectedInfraCategory == 'Society' 
              ? r'^[A-Z]\-\d{1,3}$'
              : r'^[A-Z]\-\d{1,4}$';
          if (!RegExp(pattern).hasMatch(value!)) {
            return _selectedInfraCategory == 'Society'
                ? 'Format: Wing/Sector-Number (e.g., A-101)'
                : 'Format: Wing-FlatNumber (e.g., B-1204)';
          }
          return null;
        },
      ),
        if (_selectedInfraCategory != 'Society') ...[
          _buildTextField(
            controller: _wingNameController,
            label: 'Wing Name',
            icon: Icons.business_outlined,
            validator: (value) {
              if (_selectedInfraCategory != 'Society' && (value?.isEmpty ?? true)) {
                return 'Wing name is required';
              }
              return null;
            },
          ),
          _buildTextField(
            controller: _floorController,
            label: 'Floor',
            icon: Icons.stairs_outlined,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) {
              if (_selectedInfraCategory != 'Society' && (value?.isEmpty ?? true)) {
                return 'Floor is required';
              }
              return null;
            },
          ),
        ],
      ],
    );
  }

  Widget _buildFamilyContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 16,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 8),
              Text(
                'Optional Information',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        _buildTextField(
          controller: _totalPersonsController,
          label: 'Total Family Members',
          icon: Icons.groups_outlined,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        _buildTextField(
          controller: _childrensController,
          label: 'Number of Children',
          icon: Icons.child_care_outlined,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        _buildTextField(
          controller: _seniorCitizensController,
          label: 'Number of Senior Citizens',
          icon: Icons.elderly_outlined,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    String? placeholder,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          labelText: label,
          hintText: placeholder,
          prefixIcon: Icon(icon, size: 20),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Theme.of(context).primaryColor,
              width: 2,
            ),
          ),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        validator: validator,
      ),
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required void Function(String?) onChanged,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).primaryColor,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      items: items,
      validator: validator,
      onChanged: onChanged,
      icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[600]),
    );
  }
}