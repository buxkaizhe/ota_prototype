import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/webview_screen.dart';
import 'services/ota_service.dart';

void main() {
  // Catch any errors during initialization
  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();

    // Set error handler
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      debugPrint('Flutter Error: ${details.exception}');
    };

    // Initialize WebView platform
    // This is automatically handled by webview_flutter for iOS/Android

    // Set preferred orientations
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    runApp(const MyApp());
  }, (error, stack) {
    debugPrint('Uncaught error: $error');
    debugPrint('Stack trace: $stack');
  });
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
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _checkForUpdates();
  }

  Future<void> _checkForUpdates() async {
    if (!mounted) return;

    setState(() {
      _status = 'Checking for updates...';
      _hasError = false;
    });

    try {
      final hasUpdate = await _otaService.checkForUpdates().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          debugPrint('OTA check timed out');
          return false;
        },
      );

      if (!mounted) return;

      if (hasUpdate) {
        setState(() {
          _status = 'Downloading updates...';
        });

        await _otaService.downloadUpdate((progress) {
          if (mounted) {
            setState(() {
              _status = 'Downloading: ${(progress * 100).toInt()}%';
            });
          }
        }).timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            debugPrint('Download timed out');
            throw TimeoutException('Download timeout');
          },
        );

        if (!mounted) return;

        setState(() {
          _status = 'Update complete!';
        });
      } else {
        setState(() {
          _status = 'App is up to date';
        });
      }
    } catch (e) {
      debugPrint('OTA Error: $e');
      if (!mounted) return;

      setState(() {
        _status = 'Update check failed (will use existing version)';
        _hasError = true;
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

  void _skipToApp() {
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                _status,
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
            if (_hasError) ...[
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _skipToApp,
                child: const Text('Continue to App'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
