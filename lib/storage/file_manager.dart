import 'dart:convert';

import 'package:file_picker/file_picker.dart';

class FileManager {
  static Future<Uri?> saveJsonFile({
    required String title,
    required String name,
    required Map<String, dynamic> json,
  }) async {
    return await FilePicker.saveFile(
      dialogTitle: title,
      fileName: name,
      bytes: utf8.encode(jsonEncode(json)),
    );
  }
}
