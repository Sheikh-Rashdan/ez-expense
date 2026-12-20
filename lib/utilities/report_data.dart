import 'dart:ui';

import 'package:ez_expense/storage/database_manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<Map<String, dynamic>> getBugReportData() async {
  final PackageInfo packageInfo = await PackageInfo.fromPlatform();
  final FlutterView view =
      WidgetsBinding.instance.platformDispatcher.views.first;
  final Size logicalSize = view.physicalSize / view.devicePixelRatio;

  return {
    "App Version": "v.${packageInfo.version}",
    "databaseVersion": DatabaseManager.databaseVersion,
    "screenDimensions": {
      "physicalWidth": view.physicalSize.width,
      "physicalHeight": view.physicalSize.height,
      "logicalWidth": logicalSize.width,
      "logicalHeight": logicalSize.height,
    },
  };
}
