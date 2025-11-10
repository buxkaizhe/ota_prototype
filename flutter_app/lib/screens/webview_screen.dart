import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';
import '../services/native_bridge.dart';
import '../widgets/scanner_overlay.dart';
import '../main.dart';

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen>
    with WidgetsBindingObserver {
  WebViewController? _controller;
  late final NativeBridge _nativeBridge;
  bool _isLoading = true;
  String? _error;
  HttpServer? _httpServer;
  int? _serverPort;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeWebView();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _httpServer?.close(force: true);
    _httpServer = null;
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed && mounted) {
      // App came back from background
      debugPrint('App resumed - checking server state');
      _checkAndRestartServerIfNeeded();
    } else if (state == AppLifecycleState.paused) {
      // App going to background
      debugPrint('App paused');
    }
  }

  Future<void> _checkAndRestartServerIfNeeded() async {
    if (!mounted) return;

    if (_httpServer == null && _isInitialized) {
      // Server was closed, restart it
      debugPrint('Server was closed, restarting...');
      setState(() {
        _error = null;
        _isLoading = true;
      });
      await _initializeWebView();
    }
  }

  Future<String> _startLocalServer() async {
    try {
      // Close existing server if any
      await _httpServer?.close(force: true);
      _httpServer = null;

      // Get the directory with web assets
      final directory = await getApplicationDocumentsDirectory();
      final webUIPath = '${directory.path}/webui';
      final webUIDir = Directory(webUIPath);

      String assetsPath;
      bool useDownloadedAssets = await webUIDir.exists();

      if (useDownloadedAssets) {
        assetsPath = webUIPath;
        debugPrint('Using downloaded assets from: $assetsPath');
      } else {
        // Will serve from bundled assets
        assetsPath = '';
        debugPrint('Using bundled assets');
      }

      // Start HTTP server on a random available port
      _httpServer = await HttpServer.bind('127.0.0.1', 0);
      _serverPort = _httpServer!.port;

      debugPrint('Local asset server started on http://127.0.0.1:$_serverPort');

      // Handle requests
      _httpServer!.listen(
        (HttpRequest request) async {
          final path =
              request.uri.path == '/' ? '/index.html' : request.uri.path;

          try {
            File? file;

            if (useDownloadedAssets) {
              // Serve from downloaded assets
              file = File('$assetsPath$path');
              if (await file.exists()) {
                final bytes = await file.readAsBytes();
                final contentType = _getContentType(path);
                request.response
                  ..statusCode = HttpStatus.ok
                  ..headers.contentType = ContentType.parse(contentType)
                  ..add(bytes);
                await request.response.close();
                return;
              }
            }

            // Try to serve from bundled assets
            try {
              final assetPath = 'assets/webui$path';
              final data = await rootBundle.load(assetPath);
              final bytes = data.buffer.asUint8List();
              final contentType = _getContentType(path);
              request.response
                ..statusCode = HttpStatus.ok
                ..headers.contentType = ContentType.parse(contentType)
                ..add(bytes);
              await request.response.close();
              return;
            } catch (e) {
              debugPrint('Asset not found: $path - $e');
            }

            // File not found
            request.response
              ..statusCode = HttpStatus.notFound
              ..write('Not found: $path');
            await request.response.close();
          } catch (e) {
            debugPrint('Error serving $path: $e');
            request.response
              ..statusCode = HttpStatus.internalServerError
              ..write('Error: $e');
            await request.response.close();
          }
        },
        onError: (error) {
          debugPrint('HTTP Server error: $error');
        },
        cancelOnError: false,
      );

      return 'http://127.0.0.1:$_serverPort/';
    } catch (e) {
      debugPrint('Error starting local server: $e');
      rethrow;
    }
  }

  String _getContentType(String path) {
    if (path.endsWith('.html')) return 'text/html; charset=utf-8';
    if (path.endsWith('.js')) return 'application/javascript; charset=utf-8';
    if (path.endsWith('.css')) return 'text/css; charset=utf-8';
    if (path.endsWith('.json')) return 'application/json; charset=utf-8';
    if (path.endsWith('.png')) return 'image/png';
    if (path.endsWith('.jpg') || path.endsWith('.jpeg')) return 'image/jpeg';
    if (path.endsWith('.svg')) return 'image/svg+xml';
    return 'application/octet-stream';
  }

  Future<void> _initializeWebView() async {
    try {
      debugPrint('Initializing WebView...');

      // Start local HTTP server
      final baseUrl = await _startLocalServer();
      debugPrint('Loading from: $baseUrl');

      if (!mounted) {
        debugPrint('Widget not mounted, aborting initialization');
        return;
      }

      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(const Color(0xFFFFFFFF))
        ..setNavigationDelegate(
          NavigationDelegate(
            onProgress: (int progress) {
              debugPrint('WebView loading progress: $progress%');
            },
            onPageStarted: (String url) {
              if (mounted) {
                setState(() {
                  _isLoading = true;
                });
              }
            },
            onPageFinished: (String url) {
              if (mounted) {
                setState(() {
                  _isLoading = false;
                });
              }
              debugPrint('WebView finished loading: $url');
            },
            onWebResourceError: (WebResourceError error) {
              debugPrint('WebView error: ${error.description}');
              if (mounted) {
                setState(() {
                  _error = error.description;
                  _isLoading = false;
                });
              }
            },
          ),
        );

      // Initialize native bridge
      _nativeBridge = NativeBridge(
        controller: _controller!,
        context: context,
        onScanRequested: _showScanner,
        onUpdateRequested: _handleUpdateRequest,
      );

      // Add JavaScript channel
      _controller!.addJavaScriptChannel(
        'NativeBridgeChannel',
        onMessageReceived: (JavaScriptMessage message) {
          _nativeBridge.handleMessage(message.message);
        },
      );

      // Load from local server
      await _controller!.loadRequest(Uri.parse(baseUrl));

      if (mounted) {
        _isInitialized = true;
        setState(() {});
      }

      debugPrint('WebView initialization completed successfully');
    } catch (e, stackTrace) {
      debugPrint('WebView initialization error: $e');
      debugPrint('Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          _error = 'Failed to initialize WebView: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _showScanner() async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (context) => const ScannerOverlay(),
        fullscreenDialog: true,
      ),
    );

    if (code != null && mounted && _controller != null) {
      // Send scan result back to JavaScript
      _controller!.runJavaScript(
        "window.onFlutterScanResult('${code.replaceAll("'", "\\'")}');",
      );
    }
  }

  Future<void> _reloadWebView() async {
    setState(() {
      _error = null;
    });
    await _initializeWebView();
  }

  Future<void> _handleUpdateRequest() async {
    debugPrint('Update requested - checking for updates...');

    // Show a brief message
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Checking for updates...'),
          duration: Duration(seconds: 2),
        ),
      );
    }

    // Close the HTTP server
    await _httpServer?.close();

    // Navigate back to splash screen to trigger OTA check
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const SplashScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('WebView Error'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 80,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _reloadWebView,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_controller == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Initializing WebView...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            WebViewWidget(controller: _controller!),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
}
