import 'dart:convert';
import 'dart:io';

import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_information.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/providers/settings_provider.dart';
import 'package:ez_expense/storage/database_manager.dart';
import 'package:ez_expense/storage/file_manager.dart';
import 'package:ez_expense/utilities/report_data.dart';
import 'package:ez_expense/utilities/update_helper.dart';
import 'package:ez_expense/widgets/container/labelled_white_card.dart';
import 'package:ez_expense/widgets/dialogs/update_progress_dialog.dart';
import 'package:ez_expense/widgets/input/dialog_widgets.dart';
import 'package:ez_expense/widgets/input/neutral_text_field.dart';
import 'package:ez_expense/widgets/layout/vertical_list_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' show join;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:restart_app/restart_app.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, this.openMonthlyGoalDialog = false});

  final bool openMonthlyGoalDialog;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _monthlyGoalController = TextEditingController();
  int? get _monthlyGoalAmount =>
      int.tryParse(_monthlyGoalController.text.trim());
  late final FocusNode _monthlyGoalFocusNode;

  final TextEditingController _bugReportController = TextEditingController();
  final List<String> _bugReportScreenshotPaths = [];
  bool _bugReportShareData = false;

  bool _checkingForUpdate = false;

  @override
  void initState() {
    super.initState();

    _monthlyGoalFocusNode = FocusNode();

    if (widget.openMonthlyGoalDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showMonthlyGoalDialog();
        _monthlyGoalFocusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _monthlyGoalController.dispose();
    _bugReportController.dispose();
    _monthlyGoalFocusNode.dispose();
    super.dispose();
  }

  void _clearMonthlyGoal() {
    context.read<SettingsProvider>().setMonthlyGoal(null);
  }

  void _setMonthlyGoal() {
    context.read<SettingsProvider>().setMonthlyGoal(_monthlyGoalAmount);
  }

  void _showMonthlyGoalDialog() {
    final SettingsProvider settingsProvider = context.read<SettingsProvider>();
    _monthlyGoalController.text = settingsProvider.monthlyGoalSet
        ? settingsProvider.monthlyGoal.toString()
        : "";

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => ContentDialog(
          titleText: "Monthly Budget",
          titleIcon: Symbols.flag_2_rounded,
          content: NeutralTextField(
            labelText: "Enter Value",
            controller: _monthlyGoalController,
            focusNode: _monthlyGoalFocusNode,
            prefixIconData: Symbols.currency_rupee_rounded,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*')),
            ],
            onChanged: (value) => setModalState(() {}),
          ),
          contentPadding: EdgeInsets.all(16),
          actions: [
            DialogActionButton(
              text: "Clear",
              iconData: Icons.cancel_rounded,
              onPressed: _clearMonthlyGoal,
              disabled: !settingsProvider.monthlyGoalSet,
            ),
            DialogActionButton(
              text: "Set",
              iconData: Icons.check_circle_outline_rounded,
              onPressed: _setMonthlyGoal,
              disabled: _monthlyGoalAmount == null,
            ),
          ],
        ),
      ),
    );
  }

  void _loadBackup() async {
    final Map<String, dynamic>? backupJson = await FileManager.loadJsonFile(
      title: "Load Backup",
    );

    final DatabaseImportResult result = await DatabaseManager.importJson(
      backupJson,
    );

    if (!mounted) return;

    final String titleText;
    final IconData titleIcon;
    final String contentText;

    if (result == DatabaseImportResult.success) {
      titleText = "Backup Loaded";
      titleIcon = Icons.check_circle_rounded;
    } else {
      titleText = "Failed to Import Data";
      titleIcon = Icons.report_rounded;
    }

    switch (result) {
      case DatabaseImportResult.success:
        contentText = "The app will restart to complete the backup process.";
        break;
      case DatabaseImportResult.fileNotPicked:
        contentText = "No backup file was selected.";
        break;
      case DatabaseImportResult.incompatibleVersion:
        contentText =
            "The selected backup file is incompatible with the current database version.";
        break;
      case DatabaseImportResult.corruptedData:
        contentText =
            "The selected backup file appears to be corrupted or contains invalid data.";
        break;
    }

    await showDialog(
      context: context,
      builder: (context) => ContentDialog(
        titleText: titleText,
        titleIcon: titleIcon,
        content: Text(
          contentText,
          style: KTextStyles.regular16.copyWith(
            color: context.kColors.grayText,
          ),
        ),
        actions: [
          DialogActionButton(text: "Okay", iconData: Icons.thumb_up_rounded),
        ],
      ),
    );

    if (result == DatabaseImportResult.success) {
      Restart.restartApp();
    }
  }

  void _saveBackup() async {
    final Map<String, dynamic> backupJson = await DatabaseManager.exportJson();

    final Uri? uri = await FileManager.saveJsonFile(
      title: "Save Backup",
      name:
          "EzExpense_Backup_${DateFormat("dd-MM-yy_HH-mm-ss").format(DateTime.now())}.json",
      json: backupJson,
    );

    if (!mounted) return;

    final bool success = uri != null;

    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        titleText: success ? "Backup Saved" : "Failed to Export Data",
        titleIcon: success ? Icons.check_circle_rounded : Icons.report_rounded,
        content: Column(
          spacing: KPagePaddings.columnGroupedSpacing,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              success ? "File saved to:" : "Please try again.",
              style: KTextStyles.regular16.copyWith(
                color: context.kColors.grayText,
              ),
            ),
            if (success)
              Text(
                uri.path,
                style: KTextStyles.bold12.copyWith(
                  color: context.kColors.grayText,
                ),
              ),
          ],
        ),
        actions: [
          DialogActionButton(text: "Okay", iconData: Icons.thumb_up_rounded),
        ],
      ),
    );
  }

  void _showBackupDataDialog() {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        titleText: "Backup Data",
        titleIcon: Symbols.file_export_rounded,
        content: Column(
          spacing: KPagePaddings.columnGroupedSpacing,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Save and Load data on your disk.",
              style: KTextStyles.regular16.copyWith(
                color: context.kColors.grayText,
              ),
            ),
            Text(
              "Warning: Importing a backup incorrectly may result in data loss. "
              "Do not load backup files unless you know what you're doing.",
              style: KTextStyles.bold12.copyWith(color: KColors.redPrimary2),
            ),
          ],
        ),
        actions: [
          DialogActionButton(
            text: "Import",
            iconData: Icons.download_rounded,
            onPressed: _loadBackup,
          ),
          DialogActionButton(
            text: "Export",
            iconData: Icons.upload_rounded,
            onPressed: _saveBackup,
          ),
        ],
      ),
    );
  }

  void _saveExcel() async {
    final List<int>? excelBytes = await DatabaseManager.exportExcel();

    Uri? uri;
    if (excelBytes != null && excelBytes.isNotEmpty) {
      uri = await FileManager.saveExcelFile(
        title: "Save Excel file",
        name:
            "EzExpense_${DateFormat("dd-MM-yy_HH-mm-ss").format(DateTime.now())}.xlsx",
        bytes: excelBytes,
      );
    }

    if (!mounted) return;

    final bool success =
        excelBytes != null && excelBytes.isNotEmpty && uri != null;
    final bool noExpenses = excelBytes != null && excelBytes.isEmpty;

    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        titleText: success ? "Excel File Saved" : "Failed to Export Data",
        titleIcon: success ? Icons.check_circle_rounded : Icons.report_rounded,
        content: Column(
          spacing: KPagePaddings.columnGroupedSpacing,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              success
                  ? "File saved to:"
                  : noExpenses
                  ? "No Expense data found. "
                  : "Please try again.",
              style: KTextStyles.regular16.copyWith(
                color: context.kColors.grayText,
              ),
            ),
            if (success)
              Text(
                uri!.path,
                style: KTextStyles.bold12.copyWith(
                  color: context.kColors.grayText,
                ),
              ),
          ],
        ),
        actions: [
          DialogActionButton(text: "Okay", iconData: Icons.thumb_up_rounded),
        ],
      ),
    );
  }

  void _showExcelDialog() {
    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        titleText: "Save as Excel",
        titleIcon: Symbols.table_convert_rounded,
        content: Text(
          "Save your expense data into an Excel file.",
          style: KTextStyles.regular16.copyWith(
            color: context.kColors.grayText,
          ),
        ),
        actions: [
          DialogActionButton(text: "Cancel", iconData: Icons.cancel_rounded),
          DialogActionButton(
            text: "Confirm",
            iconData: Icons.check_circle_rounded,
            onPressed: _saveExcel,
          ),
        ],
      ),
    );
  }

  void _eraseAllData() async {
    await DatabaseManager.resetDatabase();

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (context) => ContentDialog(
        titleText: "Cleared Data",
        titleIcon: Icons.check_circle_rounded,
        content: Text(
          "The app will restart to complete the process.",
          style: KTextStyles.regular16.copyWith(
            color: context.kColors.grayText,
          ),
        ),
        actions: [
          DialogActionButton(text: "Okay", iconData: Icons.thumb_up_rounded),
        ],
      ),
    );

    Restart.restartApp();
  }

  void _showEraseAllDataDialog() {
    showDialog(
      context: context,
      builder: (context) => ConfirmationDialog(
        contentText:
            "Are you sure you want to delete all your data? This action cannot be undone.",
        onConfirm: _eraseAllData,
      ),
    );
  }

  void _clearBugReportInformation() {
    _bugReportController.clear();
    _bugReportScreenshotPaths.clear();
    _bugReportShareData = false;
  }

  Future<void> _selectBugReportFiles() async {
    _bugReportScreenshotPaths.addAll(await FileManager.loadImagePaths());
  }

  void _onBugReportSubmitPressed() async {
    final EmailCapabilities capabilities =
        await FlutterEmailSender.getCapabilities();

    if (!capabilities.canSend) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => ContentDialog(
          titleText: "Error",
          titleIcon: Icons.cancel_rounded,
          content: Column(
            spacing: KPagePaddings.columnGroupedSpacing,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Failed to submit bug report.",
                style: KTextStyles.regular16.copyWith(
                  color: context.kColors.grayText,
                ),
              ),
              Text(
                "Try contacting the developer via email: ${KInformation.devEmailid}",
                style: KTextStyles.bold12.copyWith(
                  color: context.kColors.grayText,
                ),
              ),
            ],
          ),
          actions: [
            DialogActionButton(
              text: "Copy Email Id",
              iconData: Icons.copy_rounded,
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: KInformation.devEmailid),
                );
              },
            ),
          ],
        ),
      );
      return;
    }

    final String bugReportDataString = JsonEncoder.withIndent(
      "  ",
    ).convert(await getBugReportData());

    final List<String> bugReportAttachmentPaths = [
      ..._bugReportScreenshotPaths,
    ];

    if (_bugReportShareData) {
      final String backupFilePath = join(
        (await getTemporaryDirectory()).path,
        "user_personal_data.json",
      );
      bugReportAttachmentPaths.add(backupFilePath);

      final File backupFile = File(backupFilePath);
      await backupFile.writeAsBytes(
        utf8.encode(jsonEncode(await DatabaseManager.exportJson())),
      );
    }

    final Email email = Email(
      subject: "Bug Report For EzExpense",
      recipients: [KInformation.devEmailid],
      attachmentPaths: capabilities.supportsAttachments
          ? bugReportAttachmentPaths
          : null,
      body:
          """Report: ${_bugReportController.text.trim()}\n\n$bugReportDataString""",
    );

    try {
      await FlutterEmailSender.send(email);
    } catch (e) {
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) => ContentDialog(
          titleText: "Failure",
          titleIcon: Icons.error_rounded,
          content: Text(
            "Failed to send bug report!",
            style: KTextStyles.regular16.copyWith(
              color: context.kColors.grayText,
            ),
          ),
          actions: [
            DialogActionButton(text: "Okay", iconData: Icons.thumb_up_rounded),
          ],
        ),
      );
    }

    _clearBugReportInformation();
  }

  void _checkForUpdate() async {
    if (_checkingForUpdate) return;

    setState(() {
      _checkingForUpdate = true;
    });

    final (bool checked, String? downloadUrl) = await checkForUpdate();

    setState(() {
      _checkingForUpdate = false;
    });

    final String title;
    final IconData iconData;
    final String contentText;
    final String firstOptionText;
    final IconData firstOptionIconData;
    final String? secondOptionText;
    final IconData? secondOptionIconData;
    final VoidCallback? secondOptionFunction;

    if (!checked) {
      title = "Failure";
      iconData = Icons.cancel_rounded;
      contentText = "Failed to check for Updates.";
      firstOptionText = "Okay";
      firstOptionIconData = Icons.thumb_up_rounded;
      secondOptionText = null;
      secondOptionIconData = null;
      secondOptionFunction = null;
    } else if (downloadUrl == null) {
      title = "No Updates Available";
      iconData = Icons.check_circle_rounded;
      contentText = "You are using the latest version of EzExpense.";
      firstOptionText = "Okay";
      firstOptionIconData = Icons.thumb_up_rounded;
      secondOptionText = null;
      secondOptionIconData = null;
      secondOptionFunction = null;
    } else {
      title = "Updates Available";
      iconData = Icons.notifications_active_rounded;
      contentText = "Download latest version?";
      firstOptionText = "Cancel";
      firstOptionIconData = Icons.cancel_rounded;
      secondOptionText = "Confirm";
      secondOptionIconData = Icons.check_circle_rounded;
      secondOptionFunction = () =>
          showUpdateProgressDialog(context, downloadUrl);
    }

    showDialog(
      context: context,
      builder: (context) => ContentDialog(
        titleText: title,
        titleIcon: iconData,
        content: Text(
          contentText,
          style: KTextStyles.regular16.copyWith(
            color: context.kColors.grayText,
          ),
        ),
        actions: [
          DialogActionButton(
            text: firstOptionText,
            iconData: firstOptionIconData,
          ),
          if (secondOptionText != null)
            DialogActionButton(
              text: secondOptionText,
              iconData: secondOptionIconData!,
              onPressed: secondOptionFunction,
            ),
        ],
      ),
    );
  }

  void _showBugReportDialog() async {
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final bool filesSelected = _bugReportScreenshotPaths.isNotEmpty;

          return ContentDialog(
            titleText: "Report a Bug",
            titleIcon: Icons.bug_report_rounded,
            content: Column(
              spacing: KPagePaddings.columnGroupedSpacing,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NeutralTextField(
                  labelText: "Describe the bug",
                  controller: _bugReportController,
                  onChanged: (_) => setModalState(() {}),
                  maxLines: 4,
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(8),
                    ),
                    side: BorderSide(
                      width: 1.5,
                      color: filesSelected
                          ? KColors.greenPrimary2
                          : context.kColors.gray,
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: () async {
                    await _selectBugReportFiles();
                    setModalState(() {});
                  },
                  label: Text(
                    filesSelected
                        ? "${_bugReportScreenshotPaths.length} Files Selected"
                        : "Attach Screenshots",
                    style: KTextStyles.regular16.copyWith(
                      color: filesSelected
                          ? KColors.greenPrimary2
                          : context.kColors.grayText,
                    ),
                  ),
                  icon: Icon(
                    Symbols.add_photo_alternate_rounded,
                    color: filesSelected
                        ? KColors.greenPrimary2
                        : context.kColors.grayText,
                    size: KTextStyles.regular22.fontSize,
                    fill: 1,
                  ),
                ),
                Row(
                  spacing: KPagePaddings.columnGroupedSpacing,
                  children: [
                    Text(
                      "Share My Data",
                      style: KTextStyles.regular16.copyWith(
                        color: context.kColors.grayText,
                      ),
                    ),
                    Tooltip(
                      message:
                          "Optionally share your personal expense data to help debug the issue.",
                      textAlign: TextAlign.center,
                      triggerMode: TooltipTriggerMode.tap,
                      showDuration: 10.seconds,
                      preferBelow: false,
                      child: Icon(
                        Icons.info_rounded,
                        color: context.kColors.grayText,
                      ),
                    ),
                    Spacer(),
                    Switch(
                      value: _bugReportShareData,
                      onChanged: (value) {
                        setModalState(() {
                          _bugReportShareData = value;
                        });
                      },
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              DialogActionButton(
                text: "Cancel",
                iconData: Icons.cancel_rounded,
                onPressed: _clearBugReportInformation,
              ),
              DialogActionButton(
                text: "Submit",
                iconData: Icons.check_circle_rounded,
                onPressed: _onBugReportSubmitPressed,
                disabled: _bugReportController.text.trim().isEmpty,
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SettingsProvider settingsProvider = context.read<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text("Settings")),
      body: Column(
        children: [
          _checkingForUpdate
              ? LinearProgressIndicator(minHeight: 4)
              : SizedBox(height: 4),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(
              horizontal: KPagePaddings.horizontalMargin,
              vertical: KPagePaddings.columnSpacing,
            ),
            child: Column(
              spacing: KPagePaddings.columnSpacing,
              children: [
                _SettingsListView(
                  label: "Options",
                  items: [
                    _SettingsListViewItem(
                      label: "Monthly Budget",
                      iconData: Symbols.flag_2,
                      onTap: _showMonthlyGoalDialog,
                    ),
                    _SettingsListViewItem(
                      label: "Dark Mode",
                      iconData: Icons.dark_mode_rounded,
                      onTap: settingsProvider.toggleDarkMode,
                      actionWidget: (context) => Switch(
                        value: settingsProvider.isDarkMode,
                        onChanged: (_) => settingsProvider.toggleDarkMode(),
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
                _SettingsListView(
                  label: "Actions",
                  items: [
                    // TODO: implement after notification parsing
                    // _SettingsListViewItem(
                    //   label: "Configure Permissions",
                    //   iconData: Icons.security_rounded,
                    //   onTap: () {},
                    // ),
                    _SettingsListViewItem(
                      label: "Save as Excel",
                      iconData: Symbols.table_convert_rounded,
                      onTap: _showExcelDialog,
                    ),
                    _SettingsListViewItem(
                      label: "Backup Data",
                      iconData: Symbols.file_export_rounded,
                      onTap: _showBackupDataDialog,
                    ),
                    _SettingsListViewItem(
                      label: "Erase All Data",
                      iconData: Symbols.ink_eraser_rounded,
                      onTap: _showEraseAllDataDialog,
                      red: true,
                    ),
                  ],
                ),
                _SettingsListView(
                  label: "App",
                  items: [
                    _SettingsListViewItem(
                      label: "Report a Bug",
                      iconData: Icons.bug_report_rounded,
                      onTap: _showBugReportDialog,
                    ),
                    _SettingsListViewItem(
                      label: "Check for Updates",
                      iconData: Icons.manage_history_rounded,
                      onTap: _checkForUpdate,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsListViewItem {
  final String label;
  final IconData iconData;
  final VoidCallback onTap;
  final bool red;
  final WidgetBuilder? actionWidget;

  const _SettingsListViewItem({
    required this.label,
    required this.iconData,
    required this.onTap,
    this.red = false,
    this.actionWidget,
  });
}

class _SettingsListView extends StatelessWidget {
  const _SettingsListView({required this.label, required this.items});

  final String label;
  final List<_SettingsListViewItem> items;

  @override
  Widget build(BuildContext context) {
    return LabelledWhiteCard(
      labelString: label,
      padding: EdgeInsets.fromLTRB(10, 10, 10, 4),
      child: VerticalListView(
        height: MediaQuery.heightOf(context) / 3,
        shrinkWrap: true,
        itemCount: items.length,
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          final _SettingsListViewItem item = items[index];
          final Color textColor = item.red
              ? KColors.redPrimary2
              : context.kColors.grayText;

          return Padding(
            padding: EdgeInsetsGeometry.symmetric(vertical: 4),
            child: ClipRRect(
              borderRadius: BorderRadiusGeometry.circular(8),
              child: Material(
                color: context.kColors.card,
                shape: StadiumBorder(),
                child: InkWell(
                  onTap: item.onTap,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: item.actionWidget == null ? 4 : 0,
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: 4),
                        Icon(
                          item.iconData,
                          color: textColor,
                          size: KTextStyles.regular28.fontSize,
                          fill: 1,
                        ),
                        SizedBox(width: 8),
                        Text(
                          item.label,
                          style: KTextStyles.regular16.copyWith(
                            color: textColor,
                          ),
                        ),
                        Spacer(),
                        item.actionWidget == null
                            ? Icon(
                                Icons.keyboard_arrow_right_rounded,
                                color: textColor,
                                size: KTextStyles.regular28.fontSize,
                              )
                            : item.actionWidget!(context),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        separatorBuilder: (context, index) =>
            Divider(height: 2, thickness: 2, color: context.kColors.gray),
      ),
    );
  }
}
