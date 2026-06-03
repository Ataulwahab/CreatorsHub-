import 'package:flutter/services.dart';

class ClipboardService {
  static Future<void> copyToClipboard(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (e) {
      print('Error copying to clipboard: $e');
    }
  }

  static Future<String?> pasteFromClipboard() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      return data?.text;
    } catch (e) {
      print('Error pasting from clipboard: $e');
    }
    return null;
  }
}