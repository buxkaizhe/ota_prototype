import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class NativeBridge {
  final WebViewController controller;
  final BuildContext context;
  final Function onScanRequested;

  NativeBridge({
    required this.controller,
    required this.context,
    required this.onScanRequested,
  });

  /// Handle messages from JavaScript
  void handleMessage(String message) {
    try {
      final payload = jsonDecode(message) as Map<String, dynamic>;
      final type = payload['type'] as String?;

      debugPrint('Native bridge received: $type');

      switch (type) {
        case 'scanner':
          _handleScanner(payload);
          break;
        case 'showDialog':
          _handleShowDialog(payload);
          break;
        case 'getDeviceInfo':
          _handleGetDeviceInfo();
          break;
        default:
          debugPrint('Unknown message type: $type');
      }
    } catch (e) {
      debugPrint('Error handling native bridge message: $e');
    }
  }

  void _handleScanner(Map<String, dynamic> payload) {
    final action = payload['action'] as String?;

    if (action == 'open') {
      onScanRequested();
    }
  }

  void _handleShowDialog(Map<String, dynamic> payload) {
    final message = payload['message'] as String? ?? 'No message';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Message from WebView'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _handleGetDeviceInfo() {
    final deviceInfo = {
      'platform': Platform.operatingSystem,
      'version': Platform.operatingSystemVersion,
      'locale': Platform.localeName,
    };

    controller.runJavaScript(
      "window.onFlutterMessage(${jsonEncode({
            'type': 'result',
            'data': deviceInfo
          })});",
    );
  }

  /// Send a message to JavaScript
  void sendToJS(String type, dynamic data) {
    final message = jsonEncode({
      'type': type,
      'data': data,
    });

    controller.runJavaScript(
      "window.onFlutterMessage($message);",
    );
  }
}
