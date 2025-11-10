import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OTAService {
  static const String _versionKey = 'webui_version';
  static const String _updateUrlBase =
      'https://20757db8d7e9.ngrok-free.app'; // Android emulator localhost

  // For iOS simulator use: http://localhost:3000
  // For physical devices use your computer's IP: http://192.168.x.x:3000

  String get updateUrlBase {
    // if (Platform.isIOS) {
    //   return 'http://192.168.0.53:3000';
    // }
    return _updateUrlBase;
  }

  /// Check if there's a newer version available
  Future<bool> checkForUpdates() async {
    try {
      final response = await http
          .get(
            Uri.parse('$updateUrlBase/version.json'),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final remoteVersion = jsonDecode(response.body);
        final currentVersion = await _getCurrentVersion();

        debugPrint('Current version: $currentVersion');
        debugPrint('Remote version: ${remoteVersion['version']}');

        return remoteVersion['version'] != currentVersion;
      }
    } catch (e) {
      debugPrint('Error checking for updates: $e');
    }

    return false;
  }

  /// Download and install the update
  Future<void> downloadUpdate([Function(double)? onProgress]) async {
    try {
      // Get version info
      final versionResponse = await http.get(
        Uri.parse('$updateUrlBase/version.json'),
      );

      if (versionResponse.statusCode != 200) {
        throw Exception('Failed to fetch version info');
      }

      final versionData = jsonDecode(versionResponse.body);
      final version = versionData['version'];
      final files = List<String>.from(versionData['files']);

      // Get local directory
      final directory = await getApplicationDocumentsDirectory();
      final webUIPath = '${directory.path}/webui';
      final tempPath = '${directory.path}/webui_temp';

      // Create temp directory
      final tempDir = Directory(tempPath);
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
      await tempDir.create(recursive: true);

      // Download all files
      for (var i = 0; i < files.length; i++) {
        final file = files[i];
        final response = await http.get(
          Uri.parse('$updateUrlBase/$file'),
        );

        if (response.statusCode == 200) {
          final filePath = '$tempPath/$file';
          final localFile = File(filePath);

          // Create parent directories if needed
          await localFile.parent.create(recursive: true);
          await localFile.writeAsBytes(response.bodyBytes);

          debugPrint('Downloaded: $file');

          // Report progress
          onProgress?.call((i + 1) / files.length);
        } else {
          throw Exception('Failed to download $file');
        }
      }

      // Atomic swap: delete old, rename temp to webui
      final webUIDir = Directory(webUIPath);
      if (await webUIDir.exists()) {
        await webUIDir.delete(recursive: true);
      }
      await tempDir.rename(webUIPath);

      // Save new version
      await _saveCurrentVersion(version);

      debugPrint('Update completed successfully to version $version');
    } catch (e) {
      debugPrint('Error downloading update: $e');

      // Clean up temp directory on error
      final directory = await getApplicationDocumentsDirectory();
      final tempDir = Directory('${directory.path}/webui_temp');
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }

      rethrow;
    }
  }

  Future<String?> _getCurrentVersion() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_versionKey);
  }

  Future<void> _saveCurrentVersion(String version) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_versionKey, version);
  }

  /// Get the local WebUI path
  Future<String> getWebUIPath() async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/webui';
  }
}
