import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:neww/main.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_drawer.dart';
import '../services/api_service.dart';
import '../user_credentials.dart';

class ComplaintsPage extends StatefulWidget {
  const ComplaintsPage({super.key});

  @override
  State<ComplaintsPage> createState() => _ComplaintsPageState();
}

class _ComplaintsPageState extends State<ComplaintsPage> {
  List<Map<String, dynamic>> _complaints = [];
  bool _isLoading = true;
  final _descriptionController = TextEditingController();
  String? _selectedCategory;
  bool _isAdmin = false;
  final _formKey = GlobalKey<FormState>();
  final int _maxDescriptionLength = 500;

  @override
  void initState() {
    super.initState();
    _fetchComplaints();
    _checkAdminStatus();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _fetchComplaints() async {
    try {
      final complaints = await ApiService().getComplaints();
      setState(() {
        _complaints = complaints;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  Future<void> _checkAdminStatus() async {
    final isAdmin = UserCredentials().role == '1';
    setState(() {
      _isAdmin = isAdmin;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4, // Number of tabs
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Complaints',
          showBackButton: false,
          bottom: TabBar(
            isScrollable: false,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: [
              Tab(
                icon: const Icon(Icons.all_inbox),
                text: 'All (${_complaints.length})',
              ),
              Tab(
                icon: const Icon(Icons.pending_actions),
                text: ' (${_complaints.where((c) => c['status'] == 1).length})',
              ),
              Tab(
                icon: const Icon(Icons.check_circle_outline),
                text: ' (${_complaints.where((c) => c['status'] == 2).length})',
              ),
              Tab(
                icon: const Icon(Icons.cancel_outlined),
                text: ' (${_complaints.where((c) => c['status'] == 3).length})',
              ),
            ],
          ),
        ),
        drawer: const CustomDrawer(),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _buildComplaintsTab(null),
                  _buildComplaintsTab('1'),
                  _buildComplaintsTab('2'),
                  _buildComplaintsTab('3'),
                ],
              ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showNewComplaintForm,
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('New Complaint'),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildComplaintsTab(String? status) {
    final filteredComplaints = _complaints.where((complaint) {
      if (status == null) return true;
      return complaint['status'].toString() == status;
    }).toList();

    if (filteredComplaints.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getEmptyStateIcon(status),
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _getEmptyStateMessage(status),
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredComplaints.length,
      itemBuilder: (context, index) => _buildComplaintCard(filteredComplaints[index]),
    );
  }

  IconData _getEmptyStateIcon(String? status) {
    switch (status) {
      case '1':
        return Icons.pending_actions;
      case '2':
        return Icons.check_circle_outline;
      case '3':
        return Icons.cancel_outlined;
      default:
        return Icons.inbox_rounded;
    }
  }

  String _getEmptyStateMessage(String? status) {
    switch (status) {
      case '1':
        return 'No pending complaints';
      case '2':
        return 'No resolved complaints';
      case '3':
        return 'No rejected complaints';
      default:
        return 'No complaints found';
    }
  }

  Widget _buildComplaintCard(Map<String, dynamic> complaint) {
    final status = complaint['status'].toString();
    final statusColor = _getStatusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 0,
      child: InkWell(
        onTap: () => _showComplaintDetails(complaint),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[200]!),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(_getStatusIcon(status), color: statusColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          complaint['category'] ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          _formatDate(complaint['date_time']?.toString() ?? ''),
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusChip(status),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                complaint['description'] ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.grey[700],
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _getStatusText(status),
        style: TextStyle(
          color: _getStatusColor(status),
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case '1':
        return Icons.pending_actions;
      case '2':
        return Icons.check_circle_outline;
      case '3':
        return Icons.cancel_outlined;
      default:
        return Icons.error_outline;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case '1':
        return 'Pending';
      case '2':
        return 'Resolve';
      case '3':
        return 'Rejected';
      default:
        return 'Unknown';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case '1':
        return Colors.blueGrey; // Pending - Orange
      case '2':
        return Colors.green; // Open - Blue
      case '3':
        return Colors.red; // Closed - Green
      default:
        return Colors.grey; // Unknown - Grey
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  void _showComplaintDetails(Map<String, dynamic> complaint) {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Complaint Details',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _detailRow('Category', complaint['category'] ?? ''),
                          const Divider(),
                          _detailRow(
                            'Description',
                            complaint['description'] ?? '',
                          ),
                          const Divider(),
                          _detailRow(
                            'Status',
                            _getStatusText(
                              complaint['status']?.toString() ?? '1',
                            ),
                          ),
                          const Divider(),
                          _detailRow(
                            'Date',
                            _formatDate(
                              complaint['date_time']?.toString() ?? '',
                            ),
                          ),
                          const Divider(),
                          _detailRow('Name', complaint['name'] ?? ''),
                          const Divider(),
                          _detailRow(
                            'Flat No',
                            complaint['flat_no']?.toString() ?? '',
                          ),
                        ],
                      ),
                    ),
                    if (_isAdmin) ...[
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceEvenly,
                        children: [
                          if (complaint['status'].toString() != '2') ...[
                            SizedBox(
                              width:
                                  MediaQuery.of(context).size.width < 400
                                      ? double.infinity
                                      : null,
                              child: ElevatedButton.icon(
                                onPressed:
                                    () => _updateComplaintStatus(
                                      complaint['complain_id'].toString(),
                                      '2',
                                    ),
                                icon: const Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'Resolve Complaint',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                          if (complaint['status'].toString() != '1') ...[
                            SizedBox(
                              width:
                                  MediaQuery.of(context).size.width < 400
                                      ? double.infinity
                                      : null,
                              child: ElevatedButton.icon(
                                onPressed:
                                    () => _updateComplaintStatus(
                                      complaint['complain_id'].toString(),
                                      '1',
                                    ),
                                icon: const Icon(
                                  Icons.pause_rounded,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'Mark Pending',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                          if (complaint['status'].toString() != '3') ...[
                            SizedBox(
                              width:
                                  MediaQuery.of(context).size.width < 400
                                      ? double.infinity
                                      : null,
                              child: ElevatedButton.icon(
                                onPressed:
                                    () => _updateComplaintStatus(
                                      complaint['complain_id'].toString(),
                                      '3',
                                    ),
                                icon: const Icon(
                                  Icons.check_circle_outline_rounded,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'Reject Complaint',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  void _showNewComplaintForm() {
    _descriptionController.clear();
    _selectedCategory = null;
    final now = DateTime.now();
    final formattedDateTime =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'New Complaint',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      enabled: false,
                      controller: TextEditingController(text: formattedDateTime),
                      decoration: InputDecoration(
                        labelText: 'Date & Time',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                        prefixIcon: const Icon(Icons.access_time_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Category*',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        prefixIcon: const Icon(Icons.category_rounded),
                        helperText: 'Select the complaint category',
                      ),
                      value: _selectedCategory,
                      items: const [
                        DropdownMenuItem(
                          value: 'Maintenance',
                          child: Text('Maintenance'),
                        ),
                        DropdownMenuItem(
                          value: 'Security',
                          child: Text('Security'),
                        ),
                        DropdownMenuItem(
                          value: 'Cleanliness',
                          child: Text('Cleanliness'),
                        ),
                        DropdownMenuItem(value: 'Noise', child: Text('Noise')),
                        DropdownMenuItem(value: 'Others', child: Text('Others')),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a category';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        setState(() => _selectedCategory = value);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Description*',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        prefixIcon: const Icon(Icons.description_rounded),
                        helperText: 'Provide detailed information about your complaint',
                        counterText: '${_descriptionController.text.length}/$_maxDescriptionLength',
                      ),
                      maxLines: 5,
                      maxLength: _maxDescriptionLength,
                      textCapitalization: TextCapitalization.sentences,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a description';
                        }
                        if (value.length < 10) {
                          return 'Description must be at least 10 characters long';
                        }
                        if (value.length > _maxDescriptionLength) {
                          return 'Description cannot exceed $_maxDescriptionLength characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState?.validate() ?? false) {
                              _submitComplaint();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Submit',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Future<void> _submitComplaint() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    try {
      await ApiService().addComplaint(
        category: _selectedCategory!,
        description: _descriptionController.text.trim(),
      );

      await flutterLocalNotificationsPlugin.show(
        1,
        'Complain Added',
        'Your complaint has been successfully submitted.',
        NotificationDetails(
          android: AndroidNotificationDetails(
            'complain_channel',
            'Complain Notifications',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
      );
      Navigator.pop(context);
      _fetchComplaints();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complaint submitted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _updateComplaintStatus(
    String complaintId,
    String newStatus,
  ) async {
    try {
      await ApiService().updateComplaintStatus(complaintId, newStatus);
      Navigator.pop(context); // Close the complaint details dialog
      await _fetchComplaints();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complaint status updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }


}
