import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:neww/widgets/receipt_viewer.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_drawer.dart';
import '../services/api_service.dart';
import '../user_credentials.dart';

class SocietyMaintenancePage extends StatefulWidget {
  const SocietyMaintenancePage({super.key});

  @override
  State<SocietyMaintenancePage> createState() => _SocietyMaintenancePageState();
}

class _SocietyMaintenancePageState extends State<SocietyMaintenancePage> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _maintenanceList = [];
  Map<String, dynamic> _stats = {
    'total_maintenance': 0.0,
    'total_expenses': 0.0,
    'available_balance': 0.0,
  };

  String _getStatusText(String status) {
    switch (status) {
      case '2':
        return 'ACCEPTED';
      case '3':
        return 'DECLINED';
      case '0':
        return 'DELETED';
      default:
        return 'PENDING';
    }
  }

  Future<void> _updateMaintenanceStatus(
    String transactionId,
    String status,
  ) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(child: CircularProgressIndicator()),
      );

      await ApiService().updateMaintenanceStatus(transactionId, status);

      // Close loading indicator
      Navigator.pop(context);

      // Refresh the list
      await _fetchMaintenanceData();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == '4'
                ? 'Record deleted successfully'
                : 'Status updated successfully',
          ),
          backgroundColor: status == '4' ? Colors.red : Colors.green,
        ),
      );
    } catch (e) {
      // Close loading indicator if open
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchStats();
    _fetchMaintenanceData();
  }

  Future<void> _fetchStats() async {
    try {
      final stats = await ApiService().getSocietyStats(
        UserCredentials().infra_code ?? '',
      );
      setState(() {
        _stats = stats;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error fetching stats: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _fetchMaintenanceData() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final infraCode = UserCredentials().infra_code;
      if (infraCode == null) {
        throw Exception('User credentials not found');
      }

      final maintenanceData = await ApiService().getSocietyMaintenanceData(infraCode);
      
      setState(() {
        _maintenanceList = List<Map<String, dynamic>>.from(maintenanceData['maintenances'] ?? []);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  Widget _buildStatsCards() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Financial Overview',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Maintenance',
                  NumberFormat.currency(
                    symbol: '₹',
                    locale: 'en_IN',
                    decimalDigits: 0,
                  ).format(_stats['total_maintenance'] ?? 0),
                  Icons.payments_outlined,
                ),
              ),
              Container(
                height: 40,
                width: 1,
                color: Colors.white.withOpacity(0.2),
                margin: const EdgeInsets.symmetric(horizontal: 8),
              ),
              Expanded(
                child: _buildStatCard(
                  'Total Expenses',
                  NumberFormat.currency(
                    symbol: '₹',
                    locale: 'en_IN',
                    decimalDigits: 0,
                  ).format(_stats['total_expenses'] ?? 0),
                  Icons.account_balance_wallet_outlined,
                ),
              ),
              Container(
                height: 40,
                width: 1,
                color: Colors.white.withOpacity(0.2),
                margin: const EdgeInsets.symmetric(horizontal: 8),
              ),
              Expanded(
                child: _buildStatCard(
                  'Balance',
                  NumberFormat.currency(
                    symbol: '₹',
                    locale: 'en_IN',
                    decimalDigits: 0,
                  ).format(_stats['available_balance'] ?? 0),
                  Icons.savings_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String amount, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white.withOpacity(0.9),
          size: 20,
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: const CustomAppBar(title: 'Maintenance'),
      drawer: const CustomDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: DefaultTabController(
                length: 3,
                child: Column(
                  children: [
                    _buildStatsCards(),
                    const SizedBox(height: 16),
                    TabBar(
                      tabs: [
                        Tab(text: 'PENDING'),
                        Tab(text: 'ACCEPTED'),
                        Tab(text: 'DECLINED'),
                      ],
                      labelColor: Theme.of(context).primaryColor,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: Theme.of(context).primaryColor,
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).size.height - 300,
                      child: TabBarView(
                        children: [
                          _buildMaintenanceListByStatus('1'),
                          _buildMaintenanceListByStatus('2'),
                          _buildMaintenanceListByStatus('3'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildMaintenanceListByStatus(String status) {
    final filteredList = _maintenanceList
        .where((maintenance) => maintenance['status'].toString() == status)
        .toList();

    print('Status: $status, Filtered Count: ${filteredList.length}'); // Debug log
    print('Filtered List: $filteredList'); // Debug log

    return filteredList.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  status == '1'
                      ? Icons.pending_actions
                      : status == '2'
                          ? Icons.check_circle_outline
                          : Icons.cancel_outlined,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No ${_getStatusText(status).toLowerCase()} records',
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
              ],
            ),
          )
        : RefreshIndicator(
            onRefresh: () async {
              await _fetchMaintenanceData();
              await _fetchStats();
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                final maintenance = filteredList[index];
                return _buildMaintenanceCard(
                  maintenance,
                  MediaQuery.of(context).size.width < 600,
                );
              },
            ),
          );
  }

  Widget _buildMaintenanceCard(
    Map<String, dynamic> maintenance,
    bool isSmallScreen,
  ) {
    return Card(
      margin: EdgeInsets.only(bottom: isSmallScreen ? 16 : 20),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        tilePadding: EdgeInsets.all(isSmallScreen ? 16 : 20),
        childrenPadding: EdgeInsets.all(isSmallScreen ? 16 : 20),
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
          child: Text(
            maintenance['name'][0].toUpperCase(),
            style: TextStyle(
              color: Theme.of(context).primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          maintenance['name'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Flat ${maintenance['flat_no']} • ₹${maintenance['amount']}',
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing:
            maintenance['status'].toString() == '1'
                ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildActionButton(
                      '',
                      Icons.close,
                      Colors.red,
                      () => _updateMaintenanceStatus(
                        maintenance['transaction_id'],
                        '3',
                      ),
                      isSmallScreen,
                      iconOnly: true,
                    ),
                    const SizedBox(width: 8),
                    _buildActionButton(
                      '',
                      Icons.check,
                      Colors.green,
                      () => _updateMaintenanceStatus(
                        maintenance['transaction_id'],
                        '2',
                      ),
                      isSmallScreen,
                      iconOnly: true,
                    ),
                  ],
                )
                : null,
        children: [
          const Divider(),
          _buildDetailRow('Transaction ID', maintenance['transaction_id']),
          _buildDetailRow('Date', maintenance['date']),
          _buildDetailRow('Duration', '${maintenance['duration']} Months'),
          
          if (maintenance['receipt_image'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _viewReceipt(
                        maintenance['receipt_image'],
                        maintenance['transaction_id'],
                      ),
                      icon: const Icon(Icons.receipt_outlined),
                      label: const Text('View Receipt'),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (maintenance['status'].toString() != '1')
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildActionButton(
                  '',
                  Icons.delete,
                  Colors.grey[700]!,
                  () => _showDeleteConfirmation(maintenance['transaction_id']),
                  isSmallScreen,
                  iconOnly: true,
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
    bool isSmallScreen, {
    bool iconOnly = false,
  }) {
    if (iconOnly) {
      return IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: color, size: isSmallScreen ? 20 : 24),
        style: IconButton.styleFrom(
          backgroundColor: color.withOpacity(0.1),
          padding: EdgeInsets.all(isSmallScreen ? 8 : 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: color.withOpacity(0.3)),
          ),
        ),
      );
    }

    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: color, size: isSmallScreen ? 16 : 18),
      label: Text(label, style: TextStyle(fontSize: isSmallScreen ? 13 : 14)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.1),
        foregroundColor: color,
        padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 12 : 16,
          vertical: isSmallScreen ? 8 : 10,
        ),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color.withOpacity(0.3)),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(String transactionsId) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
                SizedBox(width: 12),
                Text('Delete Record'),
              ],
            ),
            content: Text(
              'Are you sure you want to delete this maintenance record? This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close the dialog
                  _updateMaintenanceStatus(
                    transactionsId.toString(),
                    '4',
                  ); // Update status to deleted
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text('Delete'),
              ),
            ],
          ),
    );
  }

  void _viewReceipt(String receiptUrl, String transactionId) {
    if (receiptUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Receipt not available'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Ensure the URL is properly formatted
    final String fullUrl = !receiptUrl.startsWith('http') 
        ? '${ApiService.baseUrl}/$receiptUrl'
        : receiptUrl;

    try {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ReceiptViewer(
            imageUrl: fullUrl,
            transactionId: transactionId,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error viewing receipt: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
