import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../user_credentials.dart';
import '../models/rental.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_drawer.dart';

class RentalsPage extends StatefulWidget {
  const RentalsPage({super.key});

  @override
  State<RentalsPage> createState() => _RentalsPageState();
}

class _RentalsPageState extends State<RentalsPage> {
  bool _isLoading = true;
  bool _hasRental = false;
  Rental? _rental;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadRentalData();
  }

  Future<void> _loadRentalData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await ApiService().getRentals();

      if (response['status'] == 'success') {
        if (response['has_rental']) {
          setState(() {
            _hasRental = true;
            _rental = Rental.fromJson(response['rental']);
          });
        } else {
          setState(() {
            _hasRental = false;
            _rental = null;
          });
        }
      } else {
        setState(() {
          _errorMessage = response['message'] ?? 'Failed to load rental data';
          _hasRental = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _hasRental = false;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteRental() async {
    if (_rental == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await ApiService().deleteRental(
        userId: _rental!.userId,
        infraCode: UserCredentials().infra_code ?? '',
      );

      if (response['status'] == 'success') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Rental deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          _loadRentalData();
        }
      } else {
        setState(() {
          _errorMessage = response['message'] ?? 'Failed to delete rental';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Rental Record'),
        content: const Text(
          'Are you sure you want to delete this rental record? This action cannot be undone and will remove the tenant from the system.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteRental();
            },
            child: const Text('DELETE', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Rental Management',
        actions: [
          if (_hasRental)
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _loadRentalData,
              tooltip: 'Refresh',
            ),
        ],
      ),
      drawer: const CustomDrawer(),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage.isNotEmpty
              ? _buildErrorWidget()
              : _hasRental
              ? _buildRentalDetails()
              : _buildNoRentalFound(),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 70, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              'Error Loading Data',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadRentalData,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoRentalFound() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.home_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'No Rental Found',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'There are no rental records associated with your flat. Add a rental to manage tenant information.',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddRentalPage(),
                    ),
                  ).then((_) => _loadRentalData());
                },
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text('Add Rental', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRentalDetails() {
    if (_rental == null) return const SizedBox();

    final rental = _rental!;
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tenant Info Card
              _buildSectionCard(
                title: 'Tenant Information',
                icon: Icons.person,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow('Name', rental.name),
                    _buildInfoRow('Email', rental.email),
                    _buildInfoRow('Mobile', rental.mobileNo),
                    _buildInfoRow('Occupation', rental.occupation),
                    _buildInfoRow(
                      'Date of Joining',
                      dateFormat.format(DateTime.parse(rental.dateOfJoining)),
                    ),
                    if (rental.endDate != null && rental.endDate!.isNotEmpty)
                      _buildInfoRow(
                        'End Date',
                        dateFormat.format(DateTime.parse(rental.endDate!)),
                      ),
                    if (rental.rentAmount != null && rental.rentAmount!.isNotEmpty)
                      _buildInfoRow('Rent Amount', '₹${rental.rentAmount}'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Property Info Card
              _buildSectionCard(
                title: 'Property Information',
                icon: Icons.home,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow('Wing', rental.wingName),
                    _buildInfoRow('Floor', rental.floor),
                    _buildInfoRow('Flat No', rental.flatNo),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Occupancy Info Card
              _buildSectionCard(
                title: 'Occupancy Details',
                icon: Icons.people,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow('Total Persons', rental.totalPersons),
                    _buildInfoRow('Children', rental.childrens),
                    _buildInfoRow('Senior Citizens', rental.seniorCitizens),
                  ],
                ),
              ),
              const SizedBox(height: 80), // Add space at bottom for delete button
            ],
          ),
        ),
        // Delete button at the bottom
        Positioned(
          bottom: 20,
          left: 16,
          right: 16,
          child: SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _showDeleteConfirmation,
              icon: const Icon(Icons.delete, color: Colors.white),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              label: const Text(
                'Delete Rental',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget content,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class AddRentalPage extends StatefulWidget {
  const AddRentalPage({super.key});

  @override
  State<AddRentalPage> createState() => _AddRentalPageState();
}

class _AddRentalPageState extends State<AddRentalPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String _errorMessage = '';
  List<Map<String, dynamic>> _occupations = [];
  List<Map<String, dynamic>> _wings = [];

  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _rentAmountController = TextEditingController();
  String? _selectedOccupation;
  String? _selectedWing;
  final _floorController = TextEditingController();
  final _totalPersonsController = TextEditingController();
  final _childrenController = TextEditingController();
  final _seniorCitizensController = TextEditingController();
  
  DateTime? _dateOfJoining;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _rentAmountController.dispose();
    _floorController.dispose();
    _totalPersonsController.dispose();
    _childrenController.dispose();
    _seniorCitizensController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Load occupations
      final occupationsResponse = await ApiService().fetchOccupations();

      // Ensure unique occupation names
      final Set<String> uniqueOccupations = {};
      final List<Map<String, dynamic>> uniqueOccupationsList = [];

      for (var occupation in occupationsResponse) {
        final name = occupation['occupation_name']?.toString() ?? '';
        if (name.isNotEmpty && !uniqueOccupations.contains(name)) {
          uniqueOccupations.add(name);
          uniqueOccupationsList.add(occupation);
        }
      }

      setState(() {
        _occupations = uniqueOccupationsList;
        if (_occupations.isNotEmpty) {
          _selectedOccupation = _occupations[0]['occupation_name'].toString();
        }
      });

      // Load wings
      final wingsResponse = await ApiService().getWings();

      // Ensure unique wing names
      final Set<String> uniqueWings = {};
      final List<Map<String, dynamic>> uniqueWingsList = [];

      for (var wing in wingsResponse) {
        final wingName = wing['wing_name']?.toString() ?? '';
        if (wingName.isNotEmpty && !uniqueWings.contains(wingName)) {
          uniqueWings.add(wingName);
          uniqueWingsList.add(wing);
        }
      }

      setState(() {
        _wings = uniqueWingsList;
        if (_wings.isNotEmpty) {
          _selectedWing = _wings[0]['wing_name'].toString();
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context, bool isJoiningDate) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    
    if (pickedDate != null) {
      setState(() {
        if (isJoiningDate) {
          _dateOfJoining = pickedDate;
        } else {
          _endDate = pickedDate;
        }
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_dateOfJoining == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select date of joining'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await ApiService().addRental(
        name: _nameController.text,
        mobileNo: _mobileController.text,
        email: _emailController.text,
        occupation: _selectedOccupation ?? '',
        wingName: _selectedWing ?? '',
        floor: _floorController.text,
        flatNo: UserCredentials().flatNo ?? '',
        totalPersons:
            _totalPersonsController.text.isEmpty
                ? '0'
                : _totalPersonsController.text,
        childrens:
            _childrenController.text.isEmpty ? '0' : _childrenController.text,
        seniorCitizens:
            _seniorCitizensController.text.isEmpty
                ? '0'
                : _seniorCitizensController.text,
        infraCode: UserCredentials().infra_code ?? '',
        dateOfJoining: DateFormat('yyyy-MM-dd').format(_dateOfJoining!),
        endDate: _endDate != null ? DateFormat('yyyy-MM-dd').format(_endDate!) : '',
        rentAmount: _rentAmountController.text,
      );

      if (response['status'] == 'success') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Rental added successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } else {
        setState(() {
          _errorMessage = response['message'] ?? 'Failed to add rental';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Add Rental'),
      drawer: const CustomDrawer(),
      body:
          _isLoading && _wings.isEmpty && _occupations.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_errorMessage.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red[300]!),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, color: Colors.red[700]),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorMessage,
                                  style: TextStyle(color: Colors.red[700]),
                                ),
                              ),
                            ],
                          ),
                        ),
                      _buildSectionTitle('Tenant Information'),
                      _buildTextFormField(
                        controller: _nameController,
                        label: 'Full Name',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter tenant name';
                          }
                          return null;
                        },
                        isRequired: true,
                      ),
                      _buildTextFormField(
                        controller: _mobileController,
                        label: 'Mobile Number',
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter mobile number';
                          }
                          return null;
                        },
                        isRequired: true,
                      ),
                      _buildTextFormField(
                        controller: _emailController,
                        label: 'Email Address',
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter email address';
                          }
                          if (!value.contains('@') || !value.contains('.')) {
                            return 'Please enter a valid email';
                          }
                          return null;
                        },
                        isRequired: true,
                      ),
                      _buildTextFormField(
                        controller: _rentAmountController,
                        label: 'Rent Amount',
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            if (double.tryParse(value) == null) {
                              return 'Please enter a valid number';
                            }
                          }
                          return null;
                        },
                        isRequired: false,
                      ),
                      _buildDropdownField(
                        label: 'Occupation',
                        value: _selectedOccupation,
                        items:
                            _occupations.map((occupation) {
                              final occupationName =
                                  occupation['occupation_name'].toString();
                              return DropdownMenuItem<String>(
                                value: occupationName,
                                child: Text(occupationName),
                              );
                            }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedOccupation = value;
                            });
                          }
                        },
                        isRequired: true,
                      ),
                      
                      // Date of Joining field
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Date of Joining *',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () => _selectDate(context, true),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _dateOfJoining == null
                                          ? 'Select Date'
                                          : DateFormat('dd MMM yyyy').format(_dateOfJoining!),
                                      style: TextStyle(
                                        color: _dateOfJoining == null ? Colors.grey : Colors.black,
                                      ),
                                    ),
                                    const Icon(Icons.calendar_today),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // End Date field
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'End Date',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () => _selectDate(context, false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _endDate == null
                                          ? 'Select Date'
                                          : DateFormat('dd MMM yyyy').format(_endDate!),
                                      style: TextStyle(
                                        color: _endDate == null ? Colors.grey : Colors.black,
                                      ),
                                    ),
                                    const Icon(Icons.calendar_today),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      _buildSectionTitle('Property Details (Optional)'),
                      _buildDropdownField(
                        label: 'Wing',
                        value: _selectedWing,
                        items:
                            _wings.map((wing) {
                              final wingName = wing['wing_name'].toString();
                              return DropdownMenuItem<String>(
                                value: wingName,
                                child: Text(wingName),
                              );
                            }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedWing = value;
                            });
                          }
                        },
                        isRequired: false,
                      ),
                      _buildTextFormField(
                        controller: _floorController,
                        label: 'Floor',
                        keyboardType: TextInputType.number,
                        validator: null,
                        isRequired: false,
                      ),
                      const SizedBox(height: 16),
                      _buildSectionTitle('Occupancy Details (Optional)'),
                      _buildTextFormField(
                        controller: _totalPersonsController,
                        label: 'Total Persons',
                        keyboardType: TextInputType.number,
                        validator: null,
                        isRequired: false,
                      ),
                      _buildTextFormField(
                        controller: _childrenController,
                        label: 'Children',
                        keyboardType: TextInputType.number,
                        validator: null,
                        isRequired: false,
                      ),
                      _buildTextFormField(
                        controller: _seniorCitizensController,
                        label: 'Senior Citizens',
                        keyboardType: TextInputType.number,
                        validator: null,
                        isRequired: false,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submitForm,
                          child:
                              _isLoading
                                  ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                  : const Text(
                                    'Add Rental',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const Divider(),
        ],
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool isRequired = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: isRequired ? '$label *' : label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        validator: validator,
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required void Function(String?) onChanged,
    bool isRequired = false,
  }) {
    // If items is empty, create a "loading" item instead
    final List<DropdownMenuItem<String>> dropdownItems =
        items.isEmpty
            ? [
              const DropdownMenuItem<String>(
                value: '',
                child: Text('Loading...'),
              ),
            ]
            : items;

    // Ensure value is valid - must be null or match one of the items
    final bool valueIsValid =
        value == null || dropdownItems.any((item) => item.value == value);

    final String? displayValue = valueIsValid ? value : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<String>(
        value: displayValue,
        decoration: InputDecoration(
          labelText: isRequired ? '$label *' : label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: dropdownItems,
        onChanged: items.isEmpty ? null : onChanged,
        validator:
            isRequired
                ? (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select $label';
                  }
                  return null;
                }
                : null,
        isExpanded: true,
      ),
    );
  }
}
