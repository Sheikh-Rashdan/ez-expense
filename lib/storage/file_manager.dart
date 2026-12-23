import 'dart:convert';
import 'dart:typed_data';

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

  static Future<Map<String, dynamic>?> loadJsonFile({
    required String title,
  }) async {
    final PlatformFile? file = await FilePicker.pickFile(
      dialogTitle: title,
      allowedExtensions: ["json"],
      type: FileType.custom,
    );

    if (file == null || file.extension != "json") return null;
    return jsonDecode(utf8.decode(await file.readAsBytes()));
  }

  static Future<Uri?> saveExcelFile({
    required String title,
    required String name,
    required List<int> bytes,
  }) async {
    return await FilePicker.saveFile(
      dialogTitle: title,
      fileName: name,
      bytes: Uint8List.fromList(bytes),
    );
  }

  static Future<Iterable<String>> loadImagePaths({
    String title = "Select Images",
  }) async {
    final List<PlatformFile> files = await FilePicker.pickFiles(
      dialogTitle: title,
      type: FileType.media,
    );

    return files.map((file) => file.path).cast<String>();
  }
}
