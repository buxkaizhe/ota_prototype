import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'screens/webview_screen.dart';
import 'services/ota_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize WebView platform
  // This is automatically handled by webview_flutter for iOS/Android

  // Set preferred orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OTA WebView App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final OTAService _otaService = OTAService();
  String _status = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _checkForUpdates();
  }

  Future<void> _checkForUpdates() async {
    setState(() {
      _status = 'Checking for updates...';
    });

    try {
      final hasUpdate = await _otaService.checkForUpdates();

      if (hasUpdate) {
        setState(() {
          _status = 'Downloading updates...';
        });

        await _otaService.downloadUpdate((progress) {
          setState(() {
            _status = 'Downloading: ${(progress * 100).toInt()}%';
          });
        });

        setState(() {
          _status = 'Update complete!';
        });
      } else {
        setState(() {
          _status = 'App is up to date';
        });
      }
    } catch (e) {
      setState(() {
        _status = 'Update check failed: $e';
      });
    }

    // Wait a moment before navigating
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const WebViewScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_download,
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: 24),
            const Text(
              'OTA WebView App',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              _status,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
