import 'package:flutter/material.dart';
import 'package:neww/user_credentials.dart';
import 'models/service_request.dart';
import 'models/user_info.dart';
// ignore: unused_import
import '../../services/services_api.dart';
import 'subservicepage.dart';
import 'history_page.dart';
import 'requests_history.dart';

class ServicesDashboardPage extends StatefulWidget {
  const ServicesDashboardPage({super.key});

  @override
  State<ServicesDashboardPage> createState() => _ServicesDashboardPageState();
}

class _ServicesDashboardPageState extends State<ServicesDashboardPage> {
  final _servicesApi = ServicesApiService();
  List<Service> _services = [];
  bool _isLoading = true;
  String _error = '';
  User? _currentUser;
  List<ServiceRequest> _userRequests = [];
  bool _isLoadingRequests = false;

  @override
  void initState() {
    super.initState();
    // _loadUserData();
    _loadServices();
    _loadUserRequests();
  }

  Future<void> _loadServices() async {
    try {
      setState(() => _isLoading = true);
      final services = await _servicesApi.getServices();
      setState(() {
        _services = services;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  // Future<void> _loadUserData() async {
  //   try {
  //     // Get userId from shared preferences or secure storage
  //     final prefs = await SharedPreferences.getInstance();
  //     final userId = prefs.getString('id');
      
  //     if (userId != null) {
  //       final user = await _servicesApi.getUserDetails(userId);
  //       setState(() {
  //         _currentUser = user;
  //       });
  //     } else {
  //       // Redirect to login if no userId is found
  //       Navigator.pushReplacement(
  //         context,
  //         MaterialPageRoute(builder: (context) => const LoginPage()),
  //       );
  //     }
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Error loading user data: $e')),
  //     );
  //   }
  // }

  Future<void> _loadUserRequests() async {
    try {
      setState(() => _isLoadingRequests = true);

      final userId = UserCredentials().user_id;
      
      if (userId != null) {
        final requests = await _servicesApi.getUserRequests(userId);
        setState(() {
          _userRequests = requests;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading requests: $e')),
      );
    } finally {
      setState(() => _isLoadingRequests = false);
    }
  }

  

  IconData _getServiceIcon(String serviceName) {
    final Map<String, IconData> iconMap = {
      'Laundry': Icons.local_laundry_service,
      'Plumbing': Icons.water_damage,
      'Electrical': Icons.electric_bolt,
      'Carpentry': Icons.carpenter,
      'House Cleaning': Icons.cleaning_services,
      'Painting': Icons.format_paint,
      'HVAC': Icons.ac_unit,
      'Landscaping': Icons.grass,
      'Security': Icons.security,
      'Pest Control': Icons.pest_control,
      'Moving': Icons.local_shipping,
      'Renovation': Icons.home_repair_service,
      'Appliance Repair': Icons.settings_suggest,
      'Roofing': Icons.roofing,
      'Interior Design': Icons.design_services,
      'Smart Home': Icons.smart_toy,
      'Solar Installation': Icons.solar_power,
    };

    return iconMap[serviceName] ?? Icons.handyman;
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: CustomScrollView(
        slivers: [
          _buildAppBar(isTablet),
          _buildSearchBar(isTablet),
          _buildPopularServices(isTablet),
          _buildQuickActions(isTablet),
          _buildRecentRequests(isTablet),
        ],
      ),
    );
  }

  Widget _buildAppBar(bool isTablet) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(isTablet ? 24 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  Text(
                    'Welcome, ${UserCredentials().name}!',
                    style: TextStyle(
                      fontSize: isTablet ? 28 : 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  if (_currentUser != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _currentUser!.email,
                      style: TextStyle(
                        fontSize: isTablet ? 14 : 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    'What service can we help you with today?',
                    style: TextStyle(
                      fontSize: isTablet ? 16 : 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
     
    );
  }

  Widget _buildSearchBar(bool isTablet) {
    return SliverToBoxAdapter(
      child: Container(
        margin: EdgeInsets.all(isTablet ? 24 : 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Search services...',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(bool isTablet) {
    final actions = [
      {'icon': Icons.history, 'label': 'History'},
      {'icon': Icons.star_outline, 'label': 'Favorites'},
      {'icon': Icons.support_agent, 'label': 'Support'},
    ];

    return SliverToBoxAdapter(
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: isTablet ? 24 : 16,
          vertical: 8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: isTablet ? 20 : 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: isTablet ? 100 : 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: actions.length,
                itemBuilder: (context, index) {
                  return Container(
                    width: isTablet ? 100 : 80,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: InkWell(
                      onTap: () {
                        if (actions[index]['label'] == 'History') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HistoryPage(),
                            ),
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            actions[index]['icon'] as IconData,
                            size: isTablet ? 24 : 20,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            actions[index]['label'] as String,
                            style: TextStyle(
                              fontSize: isTablet ? 12 : 10,
                              color: Colors.black87,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentRequests(bool isTablet) {
    return SliverToBoxAdapter(
      child: Container(
        margin: EdgeInsets.all(isTablet ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Service Requests',
                  style: TextStyle(
                    fontSize: isTablet ? 20 : 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Row(
                  children: [
                    // Add refresh button
                    IconButton(
                      icon: _isLoadingRequests 
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh),
                      onPressed: _isLoadingRequests ? null : _loadUserRequests,
                      tooltip: 'Refresh requests',
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RequestsHistory(),
                          ),
                        );
                      },
                      child: const Text('View All'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_isLoadingRequests)
              const Center(child: CircularProgressIndicator())
            else if (_userRequests.isEmpty)
              Center(
                child: Text(
                  'No service requests found',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _userRequests.length > 3 ? 3 : _userRequests.length,
                itemBuilder: (context, index) {
                  final request = _userRequests[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _getStatusIcon(request.status),
                          color: _getStatusColor(request.status),
                        ),
                      ),
                      title: Text(request.subServiceName),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.serviceName,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          Text(
                            '${request.serviceDate} at ${request.serviceTime}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                      trailing: _buildStatusChip(request.status),
                      onTap: () => _showRequestActions(request),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.pending_outlined;
      case 'accepted':
        return Icons.check_circle_outline;
      case 'completed':
        return Icons.done_all;
      case 'cancelled':
        return Icons.cancel_outlined;
      default:
        return Icons.history;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: _getStatusColor(status),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPopularServices(bool isTablet) {
    if (_isLoading) {
      return const SliverToBoxAdapter(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error.isNotEmpty) {
      return SliverToBoxAdapter(
        child: Center(
          child: Text('Error: $_error'),
        ),
      );
    }

    return SliverToBoxAdapter(
      child: Container(
        margin: EdgeInsets.all(isTablet ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Available Services',
              style: TextStyle(
                fontSize: isTablet ? 20 : 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isTablet ? 4 : 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemCount: _services.length,
              itemBuilder: (context, index) {
                final service = _services[index];
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SubServicesPage(service: service),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _getServiceIcon(service.serviceName),
                            color: Theme.of(context).primaryColor,
                            size: isTablet ? 32 : 24,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            service.serviceName,
                            style: TextStyle(
                              fontSize: isTablet ? 14 : 12,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showRequestActions(ServiceRequest request) {
    if (request.status.toLowerCase() != 'pending') return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Service Request Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.cancel_outlined, color: Colors.red),
              title: const Text('Cancel Request'),
              subtitle: const Text('Cancel this service request'),
              onTap: () {
                Navigator.pop(context);
                _showCancelConfirmation(request);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCancelConfirmation(ServiceRequest request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Request'),
        content: const Text('Are you sure you want to cancel this service request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await _cancelRequest(request);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelRequest(ServiceRequest request) async {
    try {
      setState(() => _isLoadingRequests = true);
      
      final result = await _servicesApi.cancelServiceRequest(request.requestId.toString());
      
      if (result) {
        // Refresh the requests list
        await _loadUserRequests();
        
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Service request cancelled successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception('Failed to cancel request');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error cancelling request: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoadingRequests = false);
      }
    }
  }
}