import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/utilities/update_helper.dart';
import 'package:ez_expense/widgets/input/dialog_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ota_update/ota_update.dart';

class UpdateProgressDialog extends StatelessWidget {
  const UpdateProgressDialog({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: tryOtaUpdate(url),
      builder: (context, snapshot) => StreamBuilder(
        stream: snapshot.data,
        builder: (context, snapshot) {
          final OtaStatus? status = snapshot.data?.status;

          final bool isError = [
            OtaStatus.CHECKSUM_ERROR,
            OtaStatus.DOWNLOAD_ERROR,
            OtaStatus.INTERNAL_ERROR,
            OtaStatus.INSTALLATION_ERROR,
            OtaStatus.ALREADY_RUNNING_ERROR,
            OtaStatus.PERMISSION_NOT_GRANTED_ERROR,
          ].contains(status);

          final bool notComplete =
              status == null || OtaStatus.DOWNLOADING == status;

          int progress = int.tryParse(snapshot.data?.value ?? "0") ?? 0;

          return ContentDialog(
            titleText: 'Updating App',
            titleIcon: Icons.downloading_rounded,
            content: Column(
              spacing: KPagePaddings.columnGroupedSpacing,
              mainAxisSize: MainAxisSize.min,
              children: notComplete
                  ? [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Downloading...",
                            style: KTextStyles.regular16.copyWith(
                              color: context.kColors.grayText,
                            ),
                          ),
                          Text(
                            "$progress%",
                            style: KTextStyles.medium16.copyWith(
                              color: context.kColors.grayText,
                            ),
                          ),
                        ],
                      ),
                      LinearProgressIndicator(
                        value: progress / 100,
                        color: KColors.orangePrimary2,
                        backgroundColor: context.kColors.gray,
                        minHeight: 12,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ]
                  : [
                      Text(
                        isError ? "Update failed." : "Waiting...",
                        style: KTextStyles.regular16.copyWith(
                          color: context.kColors.grayText,
                        ),
                      ),
                    ],
            ),
            actions: [
              DialogActionButton(
                text: "Dismiss",
                iconData: Icons.cancel_rounded,
                disabled: notComplete,
              ),
              if (isError)
                DialogActionButton(
                  text: "Try Again",
                  iconData: Icons.replay_rounded,
                  onPressed: () => showUpdateProgressDialog(context, url),
                ),
            ],
          );
        },
      ),
    );
  }
}

void showUpdateProgressDialog(BuildContext context, String url) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => UpdateProgressDialog(url: url),
  );
}
