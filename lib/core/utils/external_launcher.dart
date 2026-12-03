import 'package:flutter/services.dart';

/// Launches external URLs/emails via native channel when available, falling back to clipboard copy.
abstract final class ExternalLauncher {
  static const MethodChannel _channel = MethodChannel(
    'com.example.my_first_app/launcher',
  );

  /// Attempts to open [uri] natively; returns true if opened, false if copied to clipboard instead.
  static Future<bool> openOrCopy(
    String uri, {
    String? copyValue,
  }) async {
    try {
      final launched = await _channel.invokeMethod<bool>('openUrl', {
        'url': uri,
      });
      if (launched == true) return true;
    } on MissingPluginException {
      // Fallback to clipboard copy on platforms/tests without native launcher channel.
    } catch (_) {
      // Fallback safely on any launch error.
    }

    await Clipboard.setData(ClipboardData(text: copyValue ?? uri));
    return false;
  }
}
