import 'package:flutter/services.dart';

class ShareService {
  ShareService._();

  static const MethodChannel _channel =
      MethodChannel('com.asmakfarah.asmak_farah/native');

  /// Shares plain text using the native Android ACTION_SEND chooser.
  /// Returns `true` if the share sheet opened successfully, otherwise `false`.
  static Future<bool> shareText(
    String text, {
    String subject = 'أسماك فرح',
  }) async {
    try {
      final ok = await _channel.invokeMethod<bool>(
        'shareText',
        {'text': text, 'subject': subject},
      );
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
