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
    this.contentPadding,
    this.actions,
    this.actionsPadding,
  });

  final String titleText;
  final IconData titleIcon;
  final Widget content;
  final EdgeInsets? contentPadding;
  final List<Widget>? actions;
  final EdgeInsets? actionsPadding;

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
          Flexible(
            child: Text(
              titleText,
              style: KTextStyles.medium22.copyWith(
                color: context.kColors.grayText,
              ),
            ),
          ),
        ],
      ),
      content: content,
      contentPadding: contentPadding,
      actions: actions,
      actionsPadding: actionsPadding,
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
    return ContentDialog(
      titleText: "Confirm Action",
      titleIcon: Icons.warning_rounded,
      content: Text(
        contentText,
        style: KTextStyles.regular16.copyWith(color: context.kColors.grayText),
      ),
      actions: [
        DialogActionButton(
          text: "Cancel",
          iconData: Icons.cancel_rounded,
          onPressed: onCancel,
        ),
        DialogActionButton(
          text: "Confirm",
          iconData: Icons.check_circle_rounded,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}

class DialogActionButton extends StatelessWidget {
  const DialogActionButton({
    super.key,
    required this.text,
    required this.iconData,
    this.onPressed,
    this.disabled = false,
  });

  final String text;
  final IconData iconData;
  final VoidCallback? onPressed;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: disabled
          ? null
          : () {
              Navigator.of(context).pop();
              onPressed?.call();
            },
      style: FilledButton.styleFrom(backgroundColor: KColors.greenPrimary2),
      icon: Icon(
        iconData,
        color: disabled ? context.kColors.grayText : KColors.whiteText,
      ),
      label: Text(
        text,
        style: KTextStyles.regular16.copyWith(
          color: disabled ? context.kColors.grayText : KColors.whiteText,
        ),
      ),
    );
  }
}
