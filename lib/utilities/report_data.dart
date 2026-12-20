import 'dart:ui';

import 'package:ez_expense/storage/database_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<Map<String, dynamic>> getBugReportData(Size mediaQuerySize) async {
  final PackageInfo packageInfo = await PackageInfo.fromPlatform();
  return {
    "App Version": "v.${packageInfo.version}",
    "databaseVersion": DatabaseManager.databaseVersion,
    "screenDimensions": {
      "width": mediaQuerySize.width,
      "height": mediaQuerySize.height,
    },
  };
}
