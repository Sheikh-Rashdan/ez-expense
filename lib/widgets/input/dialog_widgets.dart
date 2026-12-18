import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:material_ui/material_ui.dart';

class ContentDialog extends StatelessWidget {
  const ContentDialog({
    super.key,
    required this.titleText,
    required this.titleIcon,
    required this.content,
    this.actions,
  });

  final String titleText;
  final IconData titleIcon;
  final Widget content;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      constraints: BoxConstraints(
        minWidth: MediaQuery.of(context).size.width * 0.8,
      ),
      backgroundColor: context.kColors.card,
      title: Row(
        spacing: KPagePaddings.columnGroupedSpacing,
        children: [
          Icon(titleIcon, color: context.kColors.grayText, fill: 1),
          Text(
            titleText,
            style: KTextStyles.medium22.copyWith(
              color: context.kColors.grayText,
            ),
          ),
        ],
      ),
      content: content,
      actions: actions,
      actionsAlignment: MainAxisAlignment.center,
    );
  }
}

class ConfirmationDialog extends StatelessWidget {
  const ConfirmationDialog({
    super.key,
    required this.contentText,
    this.onCancel,
    this.onConfirm,
  });

  final String contentText;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      constraints: BoxConstraints(
        minWidth: MediaQuery.of(context).size.width * 0.8,
      ),
      backgroundColor: context.kColors.card,
      title: Row(
        spacing: KPagePaddings.columnGroupedSpacing,
        children: [
          Icon(Icons.warning_rounded, color: context.kColors.grayText),
          Text(
            "Confirm Action",
            style: KTextStyles.medium22.copyWith(
              color: context.kColors.grayText,
            ),
          ),
        ],
      ),
      content: Text(
        contentText,
        style: KTextStyles.regular16.copyWith(color: context.kColors.grayText),
      ),
      actions: [
        FilledButton.icon(
          onPressed: () {
            onCancel?.call();
            Navigator.of(context).pop();
          },
          style: FilledButton.styleFrom(backgroundColor: KColors.greenPrimary2),
          icon: Icon(Icons.cancel_rounded, color: KColors.whiteText),
          label: Text(
            "Cancel",
            style: KTextStyles.regular16.copyWith(color: KColors.whiteText),
          ),
        ),
        FilledButton.icon(
          onPressed: () {
            onConfirm?.call();
            Navigator.of(context).pop();
          },
          style: FilledButton.styleFrom(backgroundColor: KColors.greenPrimary2),
          icon: Icon(Icons.check_circle_rounded, color: KColors.whiteText),
          label: Text(
            "Confirm",
            style: KTextStyles.regular16.copyWith(color: KColors.whiteText),
          ),
        ),
      ],
      actionsAlignment: MainAxisAlignment.center,
    );
  }
}

class DialogActionButton extends StatelessWidget {
  const DialogActionButton({
    super.key,
    required this.text,
    required this.iconData,
    required this.onPressed,
  });

  final String text;
  final IconData iconData;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () {
        onPressed?.call();
        Navigator.of(context).pop();
      },
      style: FilledButton.styleFrom(backgroundColor: KColors.greenPrimary2),
      icon: Icon(iconData, color: KColors.whiteText),
      label: Text(
        text,
        style: KTextStyles.regular16.copyWith(color: KColors.whiteText),
      ),
    );
  }
}
