import 'package:flutter/material.dart';
// ignore: unused_import
import '../user_credentials.dart';
// ignore: unused_import
import '../services/api_service.dart';
import '../services/session_manager.dart';

class RentalDashboard extends StatefulWidget {
  final Map<String, dynamic> rentalDetails;

  const RentalDashboard({super.key, required this.rentalDetails});

  @override
  State<RentalDashboard> createState() => _RentalDashboardState();
}

class _RentalDashboardState extends State<RentalDashboard> {
  // ignore: prefer_final_fields
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rental Dashboard'),
        backgroundColor: const Color(0xFF2D3250),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () async {
                          // Clear stored credentials/tokens before logout
                          await SessionManager.clearSession();
                          if (context.mounted) {
                            Navigator.of(context).pushNamedAndRemoveUntil(
                              '/login',
                              (route) => false,
                            );
                          }
                        },
                        child: const Text(
                          'Logout',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWelcomeCard(),
                    const SizedBox(height: 24),
                    _buildRentalDetailsCard(),
                    const SizedBox(height: 24),
                    _buildPaymentHistoryCard(),
                  ],
                ),
              ),
    );
  }

  Widget _buildWelcomeCard() {
    final userName = widget.rentalDetails['name'] ?? 'Tenant';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [Color(0xFF2D3250), Color(0xFF7077A1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back, $userName',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your rental dashboard is ready',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRentalDetailsCard() {
    final details = widget.rentalDetails;
    final propertyName = details['name']?.toString() ?? 'N/A';
    final startDate = details['date_of_joining']?.toString() ?? 'N/A';
    final endDate = details['end_date']?.toString() ?? 'N/A';
    final rent = details['rent_amount']?.toString() ?? 'N/A';
    final mail = details['email']?.toString() ?? 'N/A';
    final unitNumber = details['mobile_no']?.toString() ?? 'N/A';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rental Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3250),
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Tenant Name', propertyName),
            _buildDetailRow('Phone Number', unitNumber),
            _buildDetailRow('Email', mail),
            _buildDetailRow('Rent Amount', '₹$rent'),
            _buildDetailRow('Start Date', startDate),
            _buildDetailRow('End Date', endDate),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentHistoryCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment History',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3250),
              ),
            ),
            const SizedBox(height: 16),
            // This would ideally be populated from an API call
            // For now, we'll show a placeholder
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No payment records found',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: valueColor ?? const Color(0xFF2D3250),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
