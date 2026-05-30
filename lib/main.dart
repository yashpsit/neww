import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'dart:async';
import 'user_credentials.dart';
import 'services/api_service.dart';
import 'services/session_manager.dart';
import 'pages/splash_screen.dart';
import 'pages/on_demand_screen.dart';
import 'pages/registration_page.dart';
import 'services/connectivity_service.dart';
import 'widgets/no_internet_widget.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';



final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  LocalNotificationService.initialize();
  
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  final InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  const AndroidNotificationChannel loginChannel = AndroidNotificationChannel(
    'login_channel',
    'Login Notifications',
    description: 'This channel is used for login notifications.',
    importance: Importance.high,
  );

  const AndroidNotificationChannel complainChannel = AndroidNotificationChannel(
  'complain_channel', // id
  'Complain Notifications', // title
  description: 'This channel is used for complain notifications.',
  importance: Importance.high,
);

const AndroidNotificationChannel noticeChannel = AndroidNotificationChannel(
  'notice_channel', // id
  'Notice Notifications', // title
  description: 'This channel is used for notice notifications.',
  importance: Importance.high,
);

const AndroidNotificationChannel eventChannel = AndroidNotificationChannel(
  'event_channel', // id
  'Event Notifications', // title
  description: 'This channel is used for Event notifications.',
  importance: Importance.high,
);

const AndroidNotificationChannel maintenanceChannel = AndroidNotificationChannel(
  'maintenancet_channel', // id
  'Maintenance Notifications', // title
  description: 'This channel is used for maintenance notifications.',
  importance: Importance.high,
);

    await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(loginChannel);
    await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(complainChannel);
    await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(noticeChannel);
    await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(eventChannel);
    await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(maintenanceChannel);
   
   
   // Request notification permission
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  runApp(const MyApp());
}

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Handling a background message: ${message.notification?.title}");
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _connectivityService = ConnectivityService();
  late Future<bool> _initialConnectionCheck;
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  @override
  void initState() {
    super.initState();
    _connectivityService.initialize();
    _initialConnectionCheck = _connectivityService.checkConnection();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ResiGo',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [
        FirebaseAnalyticsObserver(analytics: _analytics),
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2D3250),
          primary: const Color(0xFF2D3250),
          secondary: const Color(0xFF7077A1),
        ),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2D3250), width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.red[300]!),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          labelStyle: const TextStyle(color: Color(0xFF424242)),
          hintStyle: TextStyle(color: Colors.grey[500]),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            backgroundColor: const Color(0xFF2D3250),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: FutureBuilder<bool>(
        future: _initialConnectionCheck,
        builder: (context, initialSnapshot) {
          if (initialSnapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return StreamBuilder<bool>(
            stream: _connectivityService.connectionStream,
            initialData: initialSnapshot.data,
            builder: (context, snapshot) {
              final hasConnection = snapshot.data ?? false;

              if (!hasConnection) {
                return Scaffold(
                  body: NoInternetWidget(
                    onRetry: () async {
                      final hasConnection =
                          await _connectivityService.checkConnection();
                      if (!hasConnection && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Still no internet connection'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                  ),
                );
              }

              return FutureBuilder<bool>(
                future: SessionManager.isLoggedIn(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final isLoggedIn = snapshot.data ?? false;

                  // Log screen view for initial screen
                  FirebaseAnalytics.instance.logEvent(name: 'screen_view', parameters: {
                    'firebase_screen': 'HomeScreen',
                    'firebase_screen_class': 'HomeScreen',
                  });
                  return isLoggedIn
                      ? const SplashScreen()
                      : const OnDemandScreen();
                },
              );
            },
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _connectivityService.dispose();
    super.dispose();
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  String _errorMessage = '';
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    final Map<String, dynamic> deviceData = {};

    try {
      if (Theme.of(context).platform == TargetPlatform.android) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceData.addAll({
          'device_type': 'android',
          'model': androidInfo.model,
          'brand': androidInfo.brand,
          'android_version': androidInfo.version.release,
          'device_id': androidInfo.id,
          'manufacturer': androidInfo.manufacturer,
        });
      } else if (Theme.of(context).platform == TargetPlatform.iOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceData.addAll({
          'device_type': 'ios',
          'model': iosInfo.model,
          'system_name': iosInfo.systemName,
          'system_version': iosInfo.systemVersion,
          'device_id': iosInfo.identifierForVendor,
        });
      }
    } catch (e) {
      print('Error getting device info: $e');
    }

    return deviceData;
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await ApiService().login(
        _emailController.text,
        _passwordController.text,
      );

      if (response['status'] == 'success') {
        // Get device info

        flutterLocalNotificationsPlugin.show(
          0,
          'Welcome!',
          'You have successfully logged in to ResiGo.',
          NotificationDetails(
            android: AndroidNotificationDetails(
            'login_channel',
            'Login Notifications',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            ),
          ),
        );
        final deviceInfo = await _getDeviceInfo();
        
        // Log login event with device info
        FirebaseAnalytics.instance.logEvent(
          name: 'user_login',
          parameters: {
            'user_id': response['user_id']?.toString() ?? '',
            'user_email': _emailController.text,
            'user_role': response['role']?.toString() ?? '',
            'login_time': DateTime.now().toIso8601String(),
            ...deviceInfo, // Add all device info
          },
        );

        // Save session
        await SessionManager.saveUserSession(
          userId: response['user_id']?.toString() ?? '',
          email: _emailController.text,
          role: response['role']?.toString() ?? '',
          infraCode: response['infra_code']?.toString() ?? '',
        );

        // Update UserCredentials
        UserCredentials().email = _emailController.text;
        UserCredentials().user_id = response['user_id']?.toString() ?? '';
        UserCredentials().role = response['role']?.toString() ?? '';
        UserCredentials().infra_code = response['infra_code']?.toString() ?? '';

        // Navigate to home page
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomePage()),
          );
        }
      } else {
        setState(() {
          _errorMessage = response['message']?.toString() ?? 'Login failed';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 600;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Stack(
        children: [
          // Background Pattern
          Positioned.fill(
            child: CustomPaint(painter: BackgroundPatternPainter()),
          ),

          // Main Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 0 : size.width * 0.15,
                  vertical: 20,
                ),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Stack(
                    children: [
                      // Bottom Card (Shadow)
                      Container(
                        width: 600,
                        constraints: BoxConstraints(
                          maxWidth: isSmallScreen ? double.infinity : 600,
                        ),
                        margin: const EdgeInsets.only(top: 40),
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(height: 60),
                              Text(
                                'Welcome back',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall?.copyWith(
                                  color: const Color(0xFF2D3250),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Sign in to continue to ResiGo',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 32),

                              // Email Field - Updated width
                              Container(
                                // constraints: BoxConstraints(
                                //   maxWidth: isSmallScreen ? double.infinity : double.infinity,
                                // ),
                                width: double.infinity,
                                constraints: BoxConstraints(
                                  maxWidth: isSmallScreen ? double.infinity : 400,
                                ),
                                child: TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: Icon(
                                      Icons.email_outlined,
                                      color: Colors.grey[600]
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your email';
                                    }
                                    if (!value.contains('@')) {
                                      return 'Please enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Password Field - Updated width
                              Container(
                                constraints: BoxConstraints(
                                  maxWidth: isSmallScreen ? double.infinity : 400,
                                ),
                                width: double.infinity,
                                child: TextFormField(
                                  controller: _passwordController,
                                  obscureText: !_isPasswordVisible,
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: Icon(
                                      Icons.lock_outline,
                                      color: Colors.grey[600],
                                    ),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _isPasswordVisible
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        color: Colors.grey[600],
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _isPasswordVisible =
                                              !_isPasswordVisible;
                                        });
                                      },
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your password';
                                    }
                                    if (value.length < 6) {
                                      return 'Password must be at least 6 characters';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 24),

                              // Error Message
                              if (_errorMessage.isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.red[50],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.error_outline_rounded,
                                        color: Colors.red[700],
                                        size: 20,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          _errorMessage,
                                          style: TextStyle(
                                            color: Colors.red[700],
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                              ],

                              // Login Button - Updated width
                              Container(
                                constraints: BoxConstraints(
                                  maxWidth: isSmallScreen ? double.infinity : 400,
                                ),
                                width: double.infinity,
                                height: 55,
                                margin: const EdgeInsets.only(top: 24),
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _login,
                                  child: _isLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          ),
                                        )
                                      : const Text(
                                          'Sign In',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 24),

                              // Sign Up Link
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "Don't have an account?",
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                  const SizedBox(height: 8), // Add spacing between text and button
                                  SizedBox(
                                    width: isSmallScreen ? double.infinity : 400,
                                    child: TextButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (context) => const RegistrationPage()),
                                        );
                                      },
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                      ),
                                      child: Text(
                                        'Create Account',
                                        style: TextStyle(
                                          color: Theme.of(context).primaryColor,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Top Circle with Logo
                      Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias, // Add this to clip the image to circle
                          child: Image.asset(
                            'assets/images/resigo.jpg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Background Pattern Painter
class BackgroundPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = const Color(0xFF2D3250).withOpacity(0.05)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;

    final spacing = size.width * 0.1;
    for (var i = 0; i < size.height; i += spacing.toInt()) {
      canvas.drawLine(
        Offset(0, i.toDouble()),
        Offset(size.width, i.toDouble() + spacing),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
