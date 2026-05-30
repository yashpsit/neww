import 'package:flutter/material.dart';
import 'package:neww/pages/add_frequent_visitor_page.dart';
import '../services/api_service.dart';
import '../user_credentials.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_drawer.dart';

class VisitorsPage extends StatefulWidget {
  const VisitorsPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _VisitorsPageState createState() => _VisitorsPageState();
}

class _VisitorsPageState extends State<VisitorsPage> {
  List<Map<String, dynamic>> _frequentVisitors = [];
  List<Map<String, dynamic>> _walkInVisitors = [];

  @override
  void initState() {
    super.initState();
    _fetchVisitors();
  }

  Future<void> _fetchVisitors() async {
    try {
      final flatNo = UserCredentials().flatNo!;
      final visitorsData = await ApiService().getVisitors(flatNo);
      
      setState(() {
        // Separate visitors based on category
        _frequentVisitors = visitorsData
            .where((v) => v['category'] == 'warm')
            .map((v) => v as Map<String, dynamic>)
            .toList();
        _walkInVisitors = visitorsData
            .where((v) => v['category'] == 'walk-in')
            .map((v) => v as Map<String, dynamic>)
            .toList();
      });
    } catch (e) {
      print('Error fetching visitors: $e');
    }
  }

  void _showVisitorDetails(Map<String, dynamic> visitor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder: (context, scrollController) {
              return Container(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    // Visitor Details
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        children: [
                          // Header with avatar
                          Center(
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).primaryColor.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.person,
                                size: 40,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ),
                          SizedBox(height: 20),
                          // Visitor name
                          Center(
                            child: Text(
                              visitor['name'],
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(height: 30),
                          // Details Card
                          Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  _buildDetailRow(
                                    icon: Icons.info_outline,
                                    label: 'Purpose',
                                    value: visitor['visit_purpose'],
                                  ),
                                  _buildDivider(),
                                  _buildDetailRow(
                                    icon: Icons.calendar_today,
                                    label: 'Date',
                                    value: visitor['date'],
                                  ),
                                  _buildDivider(),
                                  _buildDetailRow(
                                    icon: Icons.access_time,
                                    label: 'Time',
                                    value: visitor['time'],
                                  ),
                                  _buildDivider(),
                                  _buildDetailRow(
                                    icon: Icons.home,
                                    label: 'Flat No',
                                    value: visitor['flat_no'],
                                  ),
                                  _buildDivider(),
                                  _buildDetailRow(
                                    icon: Icons.phone,
                                    label: 'Phone',
                                    value:
                                        visitor['phone_no'] ?? 'Not provided',
                                  ),
                                  if (visitor['vehicle_no'] != null) ...[
                                    _buildDivider(),
                                    _buildDetailRow(
                                      icon: Icons.directions_car,
                                      label: 'Vehicle Number',
                                      value: visitor['vehicle_no'],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).primaryColor),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, thickness: 0.5);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Visitors', showBackButton: true),
      drawer: const CustomDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddFrequentVisitorPage(),
            ),
          ).then((_) => _fetchVisitors()); // Refresh after adding new visitor
        },
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        label: const Text('Add Frequent Visitor'),
        icon: const Icon(Icons.person_add, color: Colors.white),
      
      ),
      body: _frequentVisitors.isEmpty && _walkInVisitors.isEmpty
          ? _buildEmptyState()
          : ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // Frequent Visitors Section
                if (_frequentVisitors.isNotEmpty) ...[
                  _buildSectionHeader('Frequent Visitors', Icons.star_outline),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _frequentVisitors.length,
                    itemBuilder: (context, index) => _buildVisitorCard(
                      _frequentVisitors[index],
                      isFrequent: true,
                    ),
                  ),
                ],

                // Walk-in Visitors Section
                if (_walkInVisitors.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _buildSectionHeader('Visitors', Icons.person_outline),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _walkInVisitors.length,
                    itemBuilder: (context, index) => _buildVisitorCard(
                      _walkInVisitors[index],
                      isFrequent: false,
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No visitors yet',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).primaryColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitorCard(Map<String, dynamic> visitor, {required bool isFrequent}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isFrequent 
              ? Theme.of(context).primaryColor.withOpacity(0.2)
              : Colors.grey.withOpacity(0.2),
        ),
      ),
      child: InkWell(
        onTap: () => _showVisitorDetails(visitor),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: isFrequent
                      ? Theme.of(context).primaryColor.withOpacity(0.1)
                      : Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(12),
                child: Icon(
                  isFrequent ? Icons.star : Icons.person,
                  size: 24,
                  color: isFrequent
                      ? Theme.of(context).primaryColor
                      : Colors.grey[600],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visitor['name'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${visitor['date']} • ${visitor['time']}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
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
      ),
    );
  }
}
