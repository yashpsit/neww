import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final _connectivity = Connectivity();
  final _controller = StreamController<bool>.broadcast();
  Stream<bool> get connectionStream => _controller.stream;
  Timer? _timer;

  void initialize() {
    // Listen to connectivity changes
    _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
    
    // Set up periodic connection check
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      final result = await checkConnection();
      _controller.add(result);
    });
    
    // Do initial check
    checkConnection().then((result) => _controller.add(result));
  }

  Future<bool> checkConnection() async {
    try {
      final result = await _connectivity.checkConnectivity();
      if (result == ConnectivityResult.none) {
        return false;
      }
      
      // Additional check to verify actual internet connectivity
      // You could add a ping test here if needed
      return true;
    } catch (e) {
      return false;
    }
  }

  void _updateConnectionStatus(ConnectivityResult result) async {
    final hasConnection = result != ConnectivityResult.none;
    _controller.add(hasConnection);
  }

  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}