import 'package:flutter/material.dart';

class HelpAndFAQPage extends StatelessWidget {
  const HelpAndFAQPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & FAQs'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            Container(
              color: Theme.of(context).primaryColor,
              child: TabBar(
                tabs: const [
                  Tab(text: 'Help Guide'),
                  Tab(text: 'FAQs'),
                ],
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _HelpGuideSection(isTablet: isTablet),
                  _FAQSection(isTablet: isTablet),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpGuideSection extends StatelessWidget {
  final bool isTablet;

  const _HelpGuideSection({required this.isTablet});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(isTablet ? 24.0 : 16.0),
      children: [
        _buildFeatureCard(
          context,
          title: 'Dashboard Overview',
          icon: Icons.dashboard,
          content: '''
• View quick statistics about visitors, events, notices, and residents
• Check floor neighbors and their contact information
• Access important announcements and notices
• Monitor worker attendance status
''',
        ),
        _buildFeatureCard(
          context,
          title: 'Managing Visitors',
          icon: Icons.people,
          content: '''
• Pre-approve visitors by adding them to the expected visitors list
• View visitor history and current status
• Receive notifications when visitors arrive
• Manage recurring visitors like household help
''',
        ),
        _buildFeatureCard(
          context,
          title: 'Events & Notices',
          icon: Icons.event,
          content: '''
• Stay updated with society events and meetings
• Access all society notices and announcements
• Filter notices by priority and date
• Download attachments from notices
''',
        ),
        _buildFeatureCard(
          context,
          title: 'Profile Management',
          icon: Icons.person,
          content: '''
• Update personal information and contact details
• Manage family member profiles
• Change password and security settings
• Update emergency contact information
''',
        ),
      ],
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String content,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).primaryColor,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 18 : 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              content,
              style: TextStyle(
                fontSize: isTablet ? 16 : 14,
                height: 1.5,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FAQSection extends StatelessWidget {
  final bool isTablet;

  const _FAQSection({required this.isTablet});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(isTablet ? 24.0 : 16.0),
      children: [
        _buildFAQCard(
          context,
          question: 'How do I add a new visitor?',
          answer: '''
1. Go to the Visitors section
2. Tap on the "+" button
3. Fill in visitor details including name, phone, and purpose
4. Set the expected date and time
5. Save the visitor information
''',
        ),
        _buildFAQCard(
          context,
          question: 'How can I view society notices?',
          answer: '''
• Access notices from the dashboard by tapping on the Notices card
• View all notices in chronological order
• High priority notices are marked with red tags
• You can download attachments by tapping on them
''',
        ),
        _buildFAQCard(
          context,
          question: 'How do I update my profile information?',
          answer: '''
1. Go to Profile section from the menu
2. Tap on Edit Profile
3. Update the necessary information
4. Save changes
''',
        ),
        _buildFAQCard(
          context,
          question: 'How can I contact my neighbors?',
          answer: '''
• View neighbors from the Floor Neighbors section on dashboard
• Tap on any flat to view resident details
• Contact information is available for occupied flats
• Use the provided phone numbers to reach out
''',
        ),
        _buildFAQCard(
          context,
          question: 'What should I do if I forget my password?',
          answer: '''
1. Tap on "Forgot Password" on the login screen
2. Enter your registered email address
3. Follow the password reset instructions sent to your email
4. Create a new password and login
''',
        ),
        _buildFAQCard(
          context,
          question: 'How do I report an issue?',
          answer: '''
1. Go to the Help section
2. Select "Report an Issue"
3. Choose the category of the issue
4. Describe the problem and add any relevant attachments
5. Submit the report
''',
        ),
      ],
    );
  }

  Widget _buildFAQCard(
    BuildContext context, {
    required String question,
    required String answer,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ExpansionTile(
        title: Text(
          question,
          style: TextStyle(
            fontSize: isTablet ? 16 : 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: TextStyle(
                fontSize: isTablet ? 14 : 13,
                height: 1.5,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }
}