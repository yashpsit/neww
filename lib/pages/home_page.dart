
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:neww/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'dart:math';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_drawer.dart';
import '../user_credentials.dart';
import '../services/api_service.dart';
import '../services/services_api.dart';
import 'goyam/services_dashboard_page.dart'; 
import '../widgets/workers_attendance_status.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static void initialize() {
    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    _notificationsPlugin.initialize(initializationSettings);
  }

  static void display(RemoteMessage message) async {
    try {
      final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      final notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          'channel_id',
          'channel_name',
          importance: Importance.max,
          priority: Priority.high,
        ),
      );

      await _notificationsPlugin.show(
        id,
        message.notification?.title,
        message.notification?.body,
        notificationDetails,
      );
    } catch (e) {
      print('Error displaying notification: $e');
    }
  }
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic> _dashboardCounts = {
    'visitors': '0',
    'events': '0',
    'notices': '0',
    'residents': '0',
  };

  @override
  void initState() {
    super.initState();
    _initializeData();
    
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('📩 Foreground message received');
    print('Title: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
    
    // Show a local notification
    LocalNotificationService.display(message);
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print('🔁 Message clicked!');
    // Navigate to relevant screen if needed
  });
  }

  

  Future<void> _initializeData() async {
    try {
      await _fetchResidentDetails();
      await _fetchDashboardData();
    } catch (e) {
      print('Initialization Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to initialize data: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

 




  Future<void> _fetchDashboardData() async {
    try {
      // Debug print to check if infra_code is available
      print('Current infra_code: ${UserCredentials().infra_code}');

      if (UserCredentials().infra_code == null) {
        throw Exception(
          'infra_code is not available. Please ensure resident details are loaded first.',
        );
      }

      final dashboardData = await ApiService().getDashboardCounts();
      if (mounted) {
        setState(() {
          _dashboardCounts = dashboardData;
        });
      }
    } catch (e) {
      print('Dashboard Data Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load dashboard data: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _fetchResidentDetails() async {
    try {
      final response = await ApiService().getResidentDetails();
      
      // Check if response contains status
      
        if (response['status'].toString() == '0') {
          // User is disabled, clear preferences and navigate to login
          final prefs = await SharedPreferences.getInstance();
          await prefs.clear(); // Clear all stored preferences
          
          if (!mounted) return;

          // Show a message and navigate to login
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Your account has been disabled. Please contact admin.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 5),
            ),
          );

          // Navigate to login page and clear all routes
           Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
          );
      }
      // ApiService().saveFcmToken();
      // Debug print to verify resident details were set
      print('Resident Details after fetch: ${UserCredentials().toString()}');
    } catch (e) {
      print('Resident Details Error: $e');
      rethrow; // Rethrow to be caught by _initializeData
    }
  }

  void _showNoticesDialog(BuildContext context) async {
    try {
      print('Fetching notices...'); // Debug print
      final notices = await ApiService().getNoticesdash();
      print('Notices fetched: $notices'); // Debug print

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => NoticesDialog(notices: notices),
        );
      }
    } catch (e) {
      print('Error showing notices: $e'); // Debug print
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading notices: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Access the stored email and password

    // Use email and password as needed

    // Get screen size
    final screenSize = MediaQuery.of(context).size;
    final bool isTablet = screenSize.width > 600;
    final bool isDesktop = screenSize.width > 1200;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'ResiGo',
        showBackButton: false,
        leading: Builder(
          builder:
              (context) => IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.menu,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
        ),
      ),
      drawer: const CustomDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context),
            const WorkersAttendanceStatus(),
            Padding(
              padding: EdgeInsets.all(isTablet ? 24.0 : 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildQuickStats(
                    context,
                    isTablet: isTablet,
                    isDesktop: isDesktop,
                  ),
                  SizedBox(height: isTablet ? 30 : 20),
                  _buildServicesSection(context, isTablet: isTablet),
                  SizedBox(height: isTablet ? 30 : 20),
                  _buildFloorNeighbors(context, isTablet: isTablet),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    final role = UserCredentials().role;
    final isAdmin = role == '1'; // Check if user is admin

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 32 : 24),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAdmin
                  ? 'Welcome Admin,'
                  : 'Welcome back,', // Modified welcome message
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: isTablet ? 18 : 16,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              UserCredentials().name ?? 'User',
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 32 : 28,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 16),
            _buildDateCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildDateCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth > 600;
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 20 : 16,
            vertical: isTablet ? 14 : 12,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.calendar_today,
                color: Colors.white,
                size: isTablet ? 24 : 20,
              ),
              SizedBox(width: isTablet ? 12 : 8),
              Text(
                DateFormat('EEEE, d MMMM').format(DateTime.now()),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 18 : 16,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickStats(
    BuildContext context, {
    required bool isTablet,
    required bool isDesktop,
  }) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isDesktop ? 4 : (isTablet ? 3 : 2),
      mainAxisSpacing: isTablet ? 24 : 16,
      crossAxisSpacing: isTablet ? 24 : 16,
      childAspectRatio: isTablet ? 1.5 : 1.3,
      children: [
        _buildStatCard(
          context,
          icon: Icons.people,
          title: 'Visitors',
          value: _dashboardCounts['visitors'] ?? '0',
          color: Colors.orange,
        ),
        _buildStatCard(
          context,
          icon: Icons.event,
          title: 'Events',
          value: _dashboardCounts['events'] ?? '0',
          color: Colors.blue,
          onTap: () {
            // Handle events tap
          },
        ),
        _buildStatCard(
          context,
          icon: Icons.announcement,
          title: 'Notices',
          value: _dashboardCounts['notices'] ?? '0',
          color: Colors.green,
          onTap: () => _showNoticesDialog(context),
        ),
        _buildStatCard(
          context,
          icon: Icons.people,
          title: 'Residents',
          value: _dashboardCounts['residents'] ?? '0',
          color: Colors.purple,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    VoidCallback? onTap,
  }) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(isTablet ? 20.0 : 16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isTablet ? 24 : 20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
          border: Border.all(color: color.withOpacity(0.1), width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(isTablet ? 10 : 8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
                border: Border.all(color: color.withOpacity(0.2), width: 1),
              ),
              child: Icon(icon, color: color, size: isTablet ? 24 : 20),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: isTablet ? 28 : 22,
                    fontWeight: FontWeight.w800,
                    color: color.withOpacity(0.9),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: isTablet ? 14 : 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesSection(BuildContext context, {required bool isTablet}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Available Services',
              style: TextStyle(
                fontSize: isTablet ? 24 : 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ServicesDashboardPage(),
                ),
              );
            },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'View All',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: Theme.of(context).primaryColor,
                  ),
                ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        FutureBuilder<List<Service>>(
          future: ServicesApiService().getServices(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return _buildErrorState(snapshot.error.toString());
            }

            final services = snapshot.data ?? [];

            if (services.isEmpty) {
              return _buildEmptyServicesState();
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isTablet ? 4 : 2,
                childAspectRatio: 1.2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: services.length,
              itemBuilder: (context, index) {
                final service = services[index];
                return _buildServiceCard(context, service);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyServicesState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey[200]!,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey[300]!,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.home_repair_service_outlined,
              size: 48,
              color: Theme.of(context).primaryColor.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No Services Available',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'We\'ll add new services soon.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.red[100]!,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline,
              size: 32,
              color: Colors.red[400],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.red[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: TextStyle(
              fontSize: 14,
              color: Colors.red[700],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () {
              // Trigger a refresh of the services
              setState(() {});
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red[700],
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, Service service) {
    return GestureDetector(
      onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ServicesDashboardPage(),
        ),
      );
    },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).primaryColor.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getServiceIcon(service.serviceName),
                color: Theme.of(context).primaryColor,
                size: 28,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              service.serviceName,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                service.description,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getServiceIcon(String serviceName) {
    switch (serviceName) {
      case 'Plumbing':
        return Icons.water_damage;
      case 'Laundry':
        return Icons.local_laundry_service;
      case 'Electrical':
        return Icons.electric_bolt;
      case 'House Cleaning':
        return Icons.cleaning_services;
      case 'Carpentry':
        return Icons.carpenter;
      case 'Painting':
        return Icons.format_paint;
      case 'HVAC':
        return Icons.ac_unit;
      case 'Landscaping':
        return Icons.grass;
      case 'Security':
        return Icons.security;
      case 'Pest Control':
        return Icons.pest_control;
      case 'Moving':
        return Icons.local_shipping;
      case 'Renovation':
        return Icons.home_repair_service;
      case 'Appliance Repair':
        return Icons.settings_suggest;
      case 'Roofing':
        return Icons.roofing;
      case 'Interior Design':
        return Icons.design_services;
      case 'Solar Installation':
        return Icons.solar_power;
      case 'Smart Home':
        return Icons.smart_toy;
      default:
        return Icons.miscellaneous_services;
    }
  }

  Widget _buildFloorNeighbors(BuildContext context, {required bool isTablet}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Your Floor Neighbors',
              style: TextStyle(
                fontSize: isTablet ? 24 : 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.apartment,
                    size: 16,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Floor ${UserCredentials().flatNo?.substring(0, 1) ?? ""}',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: isTablet ? 24 : 16),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: ApiService().getFloorNeighbors(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error loading neighbors: ${snapshot.error}',
                  style: TextStyle(color: Colors.red[400]),
                ),
              );
            }

            final neighbors = snapshot.data ?? [];

            if (neighbors.isEmpty) {
              return _buildEmptyFloorState();
            }

            return _buildFloorLayout(context, neighbors, isTablet);
          },
        ),
      ],
    );
  }

  Widget _buildEmptyFloorState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.apartment_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No neighbors found on your floor',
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

  bool isLeftSide(String flatNo) {
    // Example logic: Flats with even numbers are on the left side
    final flatNumber = int.tryParse(flatNo) ?? 0;
    return flatNumber % 2 == 0;
  }

  Widget _buildFloorLayout(
    BuildContext context,
    List<Map<String, dynamic>> neighbors,
    bool isTablet,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 1200;
    final padding = isDesktop ? 32.0 : (isTablet ? 24.0 : 16.0);

    neighbors.sort((a, b) => (a['flat_no'] ?? '').toString().compareTo((b['flat_no'] ?? '').toString()));

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          // Floor Building Visualization
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                // Floor Title with Elevator
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.elevator_outlined,
                        color: Theme.of(context).primaryColor,
                        size: isDesktop ? 28 : (isTablet ? 24 : 20),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Floor ${UserCredentials().floor?.substring(0, 1) ?? ""}',
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: isDesktop ? 18 : (isTablet ? 16 : 14),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Flats Grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isDesktop ? 4 : (isTablet ? 3 : 2),
                    childAspectRatio: 1.2,
                    crossAxisSpacing: isDesktop ? 24 : (isTablet ? 20 : 16),
                    mainAxisSpacing: isDesktop ? 24 : (isTablet ? 20 : 16),
                  ),
                  itemCount: neighbors.length,
                  itemBuilder: (context, index) {
                    final neighbor = neighbors[index];
                    final isCurrentUser = 
                        neighbor['flat_no'].toString() == UserCredentials().flatNo;
                    return _buildFlatCardNew(
                      context,
                      neighbor,
                      isCurrentUser,
                      isTablet,
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Legend
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Wrap(
              spacing: 16,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _buildLegendItem(
                  context,
                  icon: Icons.home_rounded,
                  color: Theme.of(context).primaryColor,
                  label: 'Your Flat',
                ),
                _buildLegendItem(
                  context,
                  icon: Icons.check_circle_outline,
                  color: Colors.green,
                  label: 'Occupied',
                ),
                _buildLegendItem(
                  context,
                  icon: Icons.radio_button_unchecked,
                  color: Colors.grey[400]!,
                  label: 'Vacant',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlatCardNew(
    BuildContext context,
    Map<String, dynamic> flat,
    bool isCurrentUser,
    bool isTablet,
  ) {
    final Color flatColor = isCurrentUser
        ? Theme.of(context).primaryColor
        : (flat['is_occupied'] == true ? Colors.green : Colors.grey[400]!);

    return GestureDetector(
      onTap: () => _showFlatDetails(context, flat),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: flatColor.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: flatColor.withOpacity(0.1),
              blurRadius: 8,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Status Indicator
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: flatColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCurrentUser ? Icons.home_rounded : 
                  (flat['is_occupied'] == true ? Icons.check_circle_outline : Icons.radio_button_unchecked),
                  size: 16,
                  color: flatColor,
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: flatColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Flat ${flat['flat_no']}',
                      style: TextStyle(
                        color: flatColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (flat['name'] != null) ...[
                     const SizedBox(height: 8),
                    Text(
                      
                      'Mobile : ${flat['mobile'].toString()}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      flat['name'].toString(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showFlatDetails(BuildContext context, Map<String, dynamic> flat) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                child: Text(
                  flat['name']?.substring(0, 1).toUpperCase() ?? '?',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                flat['name'] ?? 'Unknown',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Flat ${flat['flat_no']}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Mobile: ${flat['mobile']}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// New NoticesDialog widget
class NoticesDialog extends StatelessWidget {
  final List<Map<String, dynamic>> notices;

  const NoticesDialog({super.key, required this.notices});

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: BoxConstraints(
          maxWidth: isTablet ? 600 : 400,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Notices',
                  style: TextStyle(
                    fontSize: isTablet ? 28 : 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.close,
                      color: Theme.of(context).primaryColor,
                      size: 20,
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child:
                  notices.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                        itemCount: notices.length,
                        itemBuilder: (context, index) {
                          final notice = notices[index];
                          return _buildNoticeCard(context, notice, isTablet);
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No notices available',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoticeCard(
    BuildContext context,
    Map<String, dynamic> notice,
    bool isTablet,
  ) {
    final DateTime? createdAt =
        notice['apply_date'] != null
            ? DateTime.tryParse(notice['apply_date'])
            : null;
    final formattedDate =
        createdAt != null
            ? DateFormat('MMM d, yyyy').format(createdAt)
            : 'Date not available';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey[100]!, width: 1),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    formattedDate,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (notice['priority'] == 'high')
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'High Priority',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              notice['subject'] ?? 'Untitled Notice',
              style: TextStyle(
                fontSize: isTablet ? 18 : 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const SizedBox(height: 12),
                Text(
                  notice['description'] ?? 'No description available',
                  style: TextStyle(
                    fontSize: isTablet ? 16 : 14,
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
                if (notice['attachments'] != null) ...[
                  const SizedBox(height: 16),
                  _buildAttachments(notice['attachments']),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachments(List<dynamic> attachments) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Attachments',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              attachments.map((attachment) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.attach_file,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        attachment['name'] ?? 'File',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }
}
