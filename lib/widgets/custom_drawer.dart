import 'package:flutter/material.dart';
import 'package:neww/pages/about_resigo_page.dart';
import 'package:neww/pages/agencies_page.dart';
import 'package:neww/pages/app_issue_report_page.dart';
import 'package:neww/pages/help_and_faq_page.dart';
import 'package:neww/pages/rentals_page.dart';
import 'package:neww/pages/society_expenses_page.dart';
import 'package:neww/pages/wing_account_page.dart';
import '../pages/maintenance_page.dart';
import '../pages/events_page.dart';
import '../pages/notices_page.dart';
import '../pages/complaints_page.dart';
import '../pages/profile.dart';
import '../pages/home_page.dart';
import '../main.dart';
import '../pages/visitors_page.dart';
import '../user_credentials.dart';
import '../pages/residents_page.dart';
import '../pages/society_maintenance_page.dart';
import '../pages/society_profile_page.dart';
import '../services/session_manager.dart';
import '../pages/add_property_page.dart';
import '../pages/property_listing_page.dart';
import '../pages/wings_page.dart';
import '../pages/workers_page.dart';
import '../services/api_service.dart';
// import '../pages/services/services_page.dart';
// import '../pages/services/services_intro_page.dart';
// import '../pages/services/services_dashboard_page.dart';
import '../pages/goyam/services_dashboard_page.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  void _handlePropertyListingNavigation(BuildContext context) async {
    try {
      final result = await ApiService().checkExistingListing();
      
      if (!context.mounted) return;

      if (result['has_listing']) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Existing Listing Found'),
            content: const Text(
              'You already have an active property listing. Would you like to view your existing listing?'
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  _navigateToPage(context, const AdminPropertyListingsPage());
                },
                child: const Text('View Listing'),
              ),
            ],
          ),
        );
      } else {
        _navigateToPage(context, const AddPropertyPage());
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 600;

    return SizedBox(
      width: screenWidth * (isSmallScreen ? 0.85 : 0.3),
      child: Drawer(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context).primaryColor,
                Theme.of(context).primaryColor.withOpacity(0.8),
              ],
            ),
          ),
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                  child: Column(
                    children: [
                      _buildPersonalMenuSection(context),
                      if (UserCredentials().role == '1') ...[
                        _buildSocietySection(context),
                      ],
                      const Divider(color: Colors.white24, height: 32),
                      _buildSettingsSection(context),
                    ],
                  ),
                ),
              ),
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final padding = MediaQuery.of(context).padding;
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Container(
      padding: EdgeInsets.only(
        top: padding.top + screenHeight * 0.02,
        bottom: screenHeight * 0.03,
      ),
      decoration: BoxDecoration(color: Colors.transparent),
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.only(bottom: screenHeight * 0.02),
            width: isSmallScreen ? 70 : 80,
            height: isSmallScreen ? 70 : 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              color: Colors.white24,
            ),
            child: Icon(
              Icons.person_outline,
              size: isSmallScreen ? 35 : 40,
              color: Colors.white,
            ),
          ),
          Text(
            UserCredentials().name ?? '',
            style: TextStyle(
              color: Colors.white,
              fontSize: isSmallScreen ? 18 : 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: screenHeight * 0.005),
          Text(
            UserCredentials().email ?? '',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: isSmallScreen ? 12 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 1, color: Colors.white24)),
        ],
      ),
    );
  }

  Widget _buildPersonalMenuSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('PERSONAL'),
        _buildDrawerItem(
          context: context,
          icon: Icons.dashboard_outlined,
          title: 'Dashboard',
          onTap: () => _navigateToPage(context, const HomePage()),
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.build_outlined,
          title: 'Maintenance',
          onTap: () => _navigateToPage(context, const MaintenancePage()),
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.event_outlined,
          title: 'Events',
          onTap: () => _navigateToPage(context, const EventsPage()),
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.announcement_outlined,
          title: 'Notices',
          onTap: () => _navigateToPage(context, const NoticesPage()),
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.report_outlined,
          title: 'Complaints',
          onTap: () => _navigateToPage(context, const ComplaintsPage()),
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.house_outlined,
          title: 'Rentals',
          onTap: () => _navigateToPage(context, const RentalsPage()),
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.apartment_outlined,
          title: 'Profile',
          onTap: () => _navigateToPage(context, const ResidencePage()),
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.people_outline,
          title: 'Visitors',
          onTap: () => _navigateToPage(context, VisitorsPage()),
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.people,
          title: 'Residents',
          onTap: () => _navigateToPage(context, const ResidentsPage()),
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.wallet,
          title: 'Wing Account',
          onTap: () => _navigateToPage(context, const WingAccountPage()),
        ),
         _buildDrawerItem(
          context: context,
          icon: Icons.apartment,
          title: 'Society Profile',
          onTap: () => _navigateToPage(context, const SocietyProfilePage()),
        ),
         _buildDrawerItem(
          context: context,
          icon: Icons.engineering,
          title: 'Workers',
          onTap: () => _navigateToPage(context, const WorkersPage()),
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.home,
          title: 'List Property',
          onTap: () {
            Navigator.pop(context); // Close drawer
            _handlePropertyListingNavigation(context);
          },
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.business_center_outlined,
          title: 'Services',
          onTap: () => _navigateToPage(context, const ServicesDashboardPage()),
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.admin_panel_settings,
          title: 'Property Listings',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AdminPropertyListingsPage(),
              ),
            );
          },
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.business_outlined,
          title: 'Agencies',
          onTap: () => _navigateToPage(context, const AgenciesPage()),
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.help_outline,
          title: 'Help & FAQs',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const HelpAndFAQPage(),
              ),
            );
          },
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.bug_report_outlined,
          title: 'Report App Issue',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AppIssueReportPage(),
              ),
            );
          },
        ),
      
      ],
    );
  }

  Widget _buildSocietySection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('SOCIETY'),
        
        _buildDrawerItem(
          context: context,
          icon: Icons.engineering,
          title: 'Society Maintenance',
          onTap: () => _navigateToPage(context, const SocietyMaintenancePage()),
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.engineering,
          title: 'Society Expenses',
          onTap: () => _navigateToPage(context, const SocietyExpensesPage()),
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.apartment,
          title: 'Wings',
          onTap: () => _navigateToPage(context, const WingsPage()),
        ),
       
      ],
    );
  }

  Widget _buildSettingsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDrawerItem(
          context: context,
          icon: Icons.info_outline,
          title: 'About ResiGo',
          onTap: () => _navigateToPage(context, const AboutResiGoPage()),
          
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.logout_outlined,
          title: 'Logout',
          onTap: () => _logout(context),
        ),
      ],
    );
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: screenHeight * 0.005,
      ),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        visualDensity:
            isSmallScreen ? VisualDensity.compact : VisualDensity.standard,
        leading: Icon(icon, color: Colors.white, size: isSmallScreen ? 22 : 24),
        title: Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: isSmallScreen ? 14 : 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: onTap,
        tileColor: Colors.transparent,
        hoverColor: Colors.white.withOpacity(0.1),
        selectedTileColor: Colors.white.withOpacity(0.1),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: screenHeight * 0.02,
        horizontal: 16,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isSmallScreen ? 6 : 8),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.apartment,
              color: Colors.white,
              size: isSmallScreen ? 20 : 24,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'ResiGo v1.0',
            style: TextStyle(
              color: Colors.white70,
              fontSize: isSmallScreen ? 12 : 14,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToPage(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  Future<void> _logout(BuildContext context) async {
    await SessionManager.clearSession();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }
}
