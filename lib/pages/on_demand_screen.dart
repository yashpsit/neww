import 'package:flutter/material.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart' as carousel;
import 'package:neww/main.dart';

class OnDemandScreen extends StatefulWidget {
  const OnDemandScreen({super.key});

  @override
  State<OnDemandScreen> createState() => _OnDemandScreenState();
}

class _OnDemandScreenState extends State<OnDemandScreen> {
  final carouselController = carousel.CarouselController();
  int _currentIndex = 0;

  final List<Map<String, dynamic>> _features = [
    {
      'icon': Icons.home_work_rounded,
      'title': 'Smart Property Management',
      'description': 'Manage your residential community efficiently with our advanced tools',
      'color': const Color(0xFF2196F3),
    },
    {
      'icon': Icons.people_alt_rounded,
      'title': 'Connected Community',
      'description': 'Stay connected with your neighbors and build a stronger community',
      'color': const Color(0xFF4CAF50),
    },
    {
      'icon': Icons.notifications_active_rounded,
      'title': 'Real-time Updates',
      'description': 'Get instant notifications about important community announcements',
      'color': const Color(0xFFF44336),
    },
    {
      'icon': Icons.security_rounded,
      'title': 'Secure Access',
      'description': 'Enhanced security features to protect your community data',
      'color': const Color(0xFF9C27B0),
    },
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Pattern
          Positioned(
            top: -size.height * 0.2,
            right: -size.width * 0.3,
            child: Container(
              width: size.width * 0.8,
              height: size.width * 0.8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _features[_currentIndex]['color'].withOpacity(0.05),
              ),
            ),
          ),
          Positioned(
            bottom: -size.height * 0.1,
            left: -size.width * 0.3,
            child: Container(
              width: size.width * 0.6,
              height: size.width * 0.6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _features[_currentIndex]['color'].withOpacity(0.05),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 40),
                
                // Logo and Brand
                Hero(
                    tag: 'app_logo',
                    child: Container(
                    padding: const EdgeInsets.all(16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        'assets/images/resigo.jpg', // Make sure to add your logo file and update pubspec.yaml
                        width: 90,
                        height: 90,
                      ),
                    ),
                    ),
                  
                ),
              
                const SizedBox(height: 8),
                const Text(
                  'Smart Living Solutions',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                    letterSpacing: 0.5,
                  ),
                ),

                const Spacer(),

                // Feature Cards
                SizedBox(
                  height: size.height * 0.4,
                  child: PageView.builder(
                    controller: PageController(viewportFraction: 0.85),
                    onPageChanged: (index) => setState(() => _currentIndex = index),
                    itemCount: _features.length,
                    itemBuilder: (context, index) => _buildFeatureCard(
                      _features[index],
                      index == _currentIndex,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Page Indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _features.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: _currentIndex == index ? 24 : 8,
                      decoration: BoxDecoration(
                        color: _currentIndex == index
                            ? _features[_currentIndex]['color']
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),

                const Spacer(),

                // Get Started Button
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _features[_currentIndex]['color'],
                          Color.lerp(
                            _features[_currentIndex]['color'],
                            Colors.white,
                            0.2,
                          )!,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: _features[_currentIndex]['color'].withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _navigateToLogin(context),
                        borderRadius: BorderRadius.circular(28),
                        child: const Center(
                          child: Text(
                            'Get Started',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToLogin(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  Widget _buildFeatureCard(Map<String, dynamic> feature, bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: feature['color'].withOpacity(isActive ? 0.2 : 0.1),
            blurRadius: isActive ? 20 : 10,
            offset: Offset(0, isActive ? 10 : 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              left: BorderSide(
                color: feature['color'],
                width: 4,
              ),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                feature['icon'] as IconData,
                size: 64,
                color: feature['color'],
              ),
              const SizedBox(height: 24),
              Text(
                feature['title'] as String,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: feature['color'],
                  letterSpacing: 0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                feature['description'] as String,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}