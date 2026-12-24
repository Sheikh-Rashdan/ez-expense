import 'dart:convert';

import 'package:ez_expense/constants/k_information.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

Future<Uri?> checkForUpdate() async {
  try {
    final Uri url = Uri.parse(KInformation.githubLatestReleaseUrl);

    final response = await http.get(url);

    if (response.statusCode != 200) return null;

    final responseJson = json.decode(response.body);
    final String? latestVersion = responseJson["tag_name"];

    final String currentVersion =
        "v.${(await PackageInfo.fromPlatform()).version}";

    if (currentVersion != latestVersion) {
      final assets = responseJson["assets"];
      for (final asset in assets) {
        if ((asset["name"] as String).endsWith(".apk")) {
          return Uri.parse(asset["browser_download_url"]);
        }
      }
    }
  } catch (e) {
    if (kDebugMode) debugPrint("Failed to check for update: $e");
  }
  return null;
}
