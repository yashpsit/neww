import 'package:flutter/material.dart';
import 'package:neww/pages/residents_page.dart';
import '../services/api_service.dart';
import '../widgets/custom_app_bar.dart';
import '../user_credentials.dart';
import '../widgets/custom_drawer.dart';

class ResidentProfilePage extends StatefulWidget {
  final Map<String, dynamic> resident;

  const ResidentProfilePage({super.key, required this.resident});

  @override
  State<ResidentProfilePage> createState() => _ResidentProfilePageState();
}

class _ResidentProfilePageState extends State<ResidentProfilePage> {
  bool _isUpdatingAdminStatus = false;
  bool _isUpdatingStatus = false;
  bool _isLoadingStatus = false;
  bool _isUpdatingWingAdminStatus = false;

  Future<void> _fetchResidentStatus() async {
    if (_isLoadingStatus) return;

    setState(() => _isLoadingStatus = true);

    try {
      final status = await ApiService().getResidentStatus(
        widget.resident['user_id'].toString(),
        widget.resident['infra_code'],
      );

      if (mounted) {
        setState(() {
          widget.resident['is_active'] = status;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error fetching status: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingStatus = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    
    // Ensure wing_admin field is initialized with default 'no' if not present
    if (!widget.resident.containsKey('wing_admin')) {
      widget.resident['wing_admin'] = 'no';
    }
    
    _fetchResidentStatus();
  }

  void _showAddMaintenanceForm(BuildContext context) {
    final dateController = TextEditingController();
    final durationController = TextEditingController();
    final typeController = TextEditingController();
    final amountController = TextEditingController();
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              width:
                  MediaQuery.of(context).size.width *
                  (isSmallScreen ? 0.9 : 0.5),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.payment,
                        color: Theme.of(context).primaryColor,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Add Maintenance',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: dateController,
                    readOnly: true,
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (date != null) {
                        dateController.text =
                            "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Date',
                      suffixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: durationController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Duration (Months)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: typeController,
                    decoration: InputDecoration(
                      labelText: 'Type',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Amount',
                      prefixText: '₹ ',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Cancel'),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed:
                            () => _submitMaintenance(
                              context,
                              dateController.text,
                              durationController.text,
                              typeController.text,
                              amountController.text,
                            ),
                        child: Text('Submit'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }

void _navigateToPage(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  Future<void> _submitMaintenance(
    BuildContext context,
    String date,
    String duration,
    String type,
    String amount,
  ) async {
    try {
      if (date.isEmpty || duration.isEmpty || type.isEmpty || amount.isEmpty) {
        throw Exception('Please fill all fields');
      }

      await ApiService().addResidentMaintenance(
        date: date,
        duration: duration,
        type: type,
        amount: amount,
        name: widget.resident['name'],
        flatNo: widget.resident['flat_no'],
        userId: widget.resident['user_id'],
        infraCode: widget.resident['infra_code'],
      );

      Navigator.pop(context); // Close the dialog
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Maintenance added successfully')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  Future<void> _toggleAdminStatus() async {
    setState(() => _isUpdatingAdminStatus = true);

    try {
      final success = await ApiService().updateResidentAdminStatus(
        widget.resident['user_id'],
        widget.resident['infra_code'],
      );

      if (mounted) {
        if (success) {
          setState(() {
            widget.resident['role'] = widget.resident['role'] == 1 ? 0 : 1;
          });
          
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Admin status ${widget.resident['role'] == 1 ? 'granted' : 'revoked'} successfully',
              ),
              backgroundColor: Colors.green,
              
            ),
          );

          // Navigate to residents page
          _navigateToPage(context, const ResidentsPage());
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to update admin status'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingAdminStatus = false);
      }
    }
  }

  Future<void> _toggleResidentStatus() async {
    setState(() => _isUpdatingStatus = true);

    try {
      await ApiService().updateResidentStatus(
        widget.resident['user_id'].toString(),
        widget.resident['infra_code'],
        widget.resident['is_active'] == 'no',
      );

      if (mounted) {
        setState(() {
          widget.resident['is_active'] = 
            widget.resident['is_active'] == 'yes' ? 'no' : 'yes';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Resident ${widget.resident['is_active'] == 'yes' ? 'activated' : 'deactivated'} successfully'
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
      }
    }
  }

  Future<void> _toggleWingAdminStatus() async {
    setState(() => _isUpdatingWingAdminStatus = true);

    try {
      final success = await ApiService().updateResidentWingAdminStatus(
        widget.resident['user_id'],
        widget.resident['infra_code'],
      );

      if (mounted) {
        if (success) {
          setState(() {
            widget.resident['wing_admin'] = widget.resident['wing_admin'] == 'yes' ? 'no' : 'yes';
          });
          
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Wing admin status ${widget.resident['wing_admin'] == 'yes' ? 'granted' : 'revoked'} successfully',
              ),
              backgroundColor: Colors.green,
            ),
          );

          // Navigate to residents page
          _navigateToPage(context, const ResidentsPage());
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to update wing admin status'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingWingAdminStatus = false);
      }
    }
  }

  Widget _buildAdminToggle() {
    final currentUserIsAdmin = UserCredentials().role == '1';

    if (!currentUserIsAdmin) return const SizedBox.shrink();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: const [
                Icon(
                  Icons.admin_panel_settings,
                  color: Colors.white,
                  size: 24,
                ),
                SizedBox(width: 12),
                Text(
                  'Admin Controls',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildControlItem(
                  icon: Icons.verified_user_outlined,
                  title: 'Admin Status',
                  subtitle: widget.resident['role'] == 1 
                      ? 'User has admin privileges' 
                      : 'User has regular access',
                  isLoading: _isUpdatingAdminStatus,
                  value: widget.resident['role'] == 1,
                  activeColor: Colors.green,
                  onChanged: (value) {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(
                          '${widget.resident['role'] == 1 ? 'Revoke' : 'Grant'} Admin Access',
                        ),
                        content: Text(
                          'Are you sure you want to ${widget.resident['role'] == 1 ? 'revoke' : 'grant'} '
                          'admin access for ${widget.resident['name']}?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _toggleAdminStatus();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.resident['role'] == 1
                                  ? Colors.red
                                  : Theme.of(context).primaryColor,
                            ),
                            child: Text(
                              widget.resident['role'] == 1 ? 'Revoke' : 'Grant',
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const Divider(height: 32),
                _buildControlItem(
                  icon: Icons.location_city,
                  title: 'Wing Admin Status',
                  subtitle: widget.resident['wing_admin'] == 'yes'
                      ? 'User has wing admin privileges' 
                      : 'User has no wing admin access',
                  isLoading: _isUpdatingWingAdminStatus,
                  value: widget.resident['wing_admin'] == 'yes',
                  activeColor: Colors.green,
                  onChanged: (value) {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(
                          '${widget.resident['wing_admin'] == 'yes' ? 'Revoke' : 'Grant'} Wing Admin Access',
                        ),
                        content: Text(
                          'Are you sure you want to ${widget.resident['wing_admin'] == 'yes' ? 'revoke' : 'grant'} '
                          'wing admin access for ${widget.resident['name']}?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _toggleWingAdminStatus();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.resident['wing_admin'] == 'yes'
                                  ? Colors.red
                                  : Colors.green,
                            ),
                            child: Text(
                              widget.resident['wing_admin'] == 'yes' ? 'Revoke' : 'Grant',
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const Divider(height: 32),
                _buildControlItem(
                  icon: Icons.toggle_on_outlined,
                  title: 'Account Status',
                  subtitle: widget.resident['is_active'] == 'yes'
                      ? 'Account is active'
                      : 'Account is deactivated',
                  isLoading: _isLoadingStatus || _isUpdatingStatus,
                  value: widget.resident['is_active'] == 'yes',
                  activeColor: Colors.green,
                  onChanged: (value) {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(
                          '${widget.resident['is_active'] == 'yes' ? 'Deactivate' : 'Activate'} Account'
                        ),
                        content: Text(
                          'Are you sure you want to ${widget.resident['is_active'] == 'yes' ? 'deactivate' : 'activate'} '
                          '${widget.resident['name']}\'s account?'
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _toggleResidentStatus();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.resident['is_active'] == 'yes'
                                  ? Colors.red
                                  : Colors.green,
                            ),
                            child: Text(
                              widget.resident['is_active'] == 'yes' 
                                ? 'Deactivate' 
                                : 'Activate'
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const Divider(height: 32),
                _buildDeleteControl(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isLoading,
    required bool value,
    required Function(bool) onChanged,
    Color? activeColor,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).primaryColor,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Switch(
                value: value,
                activeColor: activeColor ?? Theme.of(context).primaryColor,
                activeTrackColor: 
                  (activeColor ?? Theme.of(context).primaryColor).withOpacity(0.4),
                inactiveThumbColor: Colors.grey,
                inactiveTrackColor: Colors.grey.withOpacity(0.4),
                onChanged: onChanged,
              ),
      ],
    );
  }

  Widget _buildDeleteControl() {
    return InkWell(
      onTap: _confirmDelete,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.delete_forever,
                color: Colors.red,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Delete Account',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.red,
                    ),
                  ),
                  Text(
                    'Permanently delete this resident\'s account and data',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Resident'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to delete ${widget.resident['name']}?'),
            const SizedBox(height: 12),
            const Text(
              'This will permanently delete:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...['• Resident profile', '• User account', '• Associated data']
                .map((text) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(text),
                    ))
                // ignore: unnecessary_to_list_in_spreads
                .toList(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        // Show loading dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(child: CircularProgressIndicator()),
        );

        await ApiService().deleteResident(
          widget.resident['user_id'].toString(),
          widget.resident['infra_code'],
        );

        // Hide loading dialog
        Navigator.pop(context);

        // Show success message and navigate back
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const ResidentsPage()),
            (route) => false,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Resident deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        // Hide loading dialog if visible
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting resident: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = UserCredentials().role == '1'; // Check admin status
    
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Resident Profile',
        showBackButton: true,
      ),
      drawer: const CustomDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context, isAdmin),
            if (UserCredentials().role == '1') ...[
              Padding(
                padding: EdgeInsets.all(isAdmin ? 24 : 16),
                child: _buildAdminToggle(),
              ),
            ],
            _buildProfileDetails(context, isAdmin),
          ],
        ),
      ),
      // Add FAB only for admin users
      floatingActionButton: isAdmin ? FloatingActionButton.extended(
        onPressed: () => _showAddMaintenanceForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Maintenance'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ) : null,
    );
  }

  Widget _buildHeader(BuildContext context, bool isSmallScreen) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,  
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            CircleAvatar(
              radius: isSmallScreen ? 50 : 60,
              backgroundColor: Colors.white,
              child: Text(
                widget.resident['name'][0].toUpperCase(),
                style: TextStyle(
                  fontSize: isSmallScreen ? 36 : 44,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.resident['name'],
              style: TextStyle(
                fontSize: isSmallScreen ? 24 : 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 12 : 16,
                vertical: isSmallScreen ? 6 : 8,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Flat ${widget.resident['flat_no']}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isSmallScreen ? 14 : 16,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileDetails(BuildContext context, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
      child: Column(
        children: [
          _buildSection(context, 'Contact Information', Icons.contact_phone, [
            _buildDetailTile(
              context,
              'Mobile Number',
              widget.resident['mobile_no'],
              Icons.phone,
            ),
            _buildDetailTile(context, 'Email', widget.resident['email'], Icons.email),
          ]),
          const SizedBox(height: 20),
          _buildSection(context, 'Personal Information', Icons.person_outline, [
            _buildDetailTile(
              context,
              'Occupation',
              widget.resident['occupation'],
              Icons.work,
            ),
          ]),
          const SizedBox(height: 20),
          _buildSection(context, 'Family Details', Icons.family_restroom, [
            _buildDetailTile(
              context,
              'Total Family Members',
              widget.resident['total_persons'].toString(),
              Icons.groups,
            ),
            _buildDetailTile(
              context,
              'Children',
              widget.resident['childrens'].toString(),
              Icons.child_care,
            ),
            _buildDetailTile(
              context,
              'Senior Citizens',
              widget.resident['senior_citizens'].toString(),
              Icons.elderly,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).primaryColor, size: 24),
                const SizedBox(width: 12),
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
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailTile(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Theme.of(context).primaryColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
