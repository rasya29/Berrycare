import 'package:flutter/material.dart';
import 'pages/splash_screen.dart';
import 'services/tflite_service.dart';
import 'services/connectivity_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services in background (tidak perlu await di sini karena splash screen akan handle loading)
  _initializeServices();

  runApp(const BerryCareApp());
}

Future<void> _initializeServices() async {
  try {
    // Initialize TFLite service
    await TFLiteService().loadModel();

    // Initialize connectivity service
    await ConnectivityService().initialize();

    print("✅ All services initialized");
  } catch (e) {
    print("❌ Service initialization error: $e");
  }
}

class BerryCareApp extends StatelessWidget {
  const BerryCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BerryCare',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF8AA75A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8AA75A),
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const SplashScreen(), // Tetap menggunakan splash screen
    );
  }
}
