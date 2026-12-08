import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:ez_expense/widgets/layout/content_column.dart';
import 'package:flutter/material.dart';

class ViewExpensePage extends StatefulWidget {
  const ViewExpensePage({super.key});

  @override
  State<ViewExpensePage> createState() => _ViewExpensePageState();
}

class _ViewExpensePageState extends State<ViewExpensePage> {
  bool _isFiltering = false;
  final List<String> _selectedExpenseIds = [];

  void _onExpensePressed(String expenseId) {
    if (_selectedExpenseIds.contains(expenseId)) {
      _selectedExpenseIds.remove(expenseId);
    } else {
      _selectedExpenseIds.add(expenseId);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Your Expenses")),
      body: Padding(
        padding: const EdgeInsetsGeometry.symmetric(
          horizontal: KPagePaddings.horizontalMargin,
          vertical: KPagePaddings.columnSpacing,
        ),
        child: ContentColumn(
          children: [_ActionCard(isFiltering: false, expensesSelected: false)],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.isFiltering,
    required this.expensesSelected,
  });

  final bool isFiltering;
  final bool expensesSelected;

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder textFieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(width: 1.5, color: KColors.grayLight),
    );

    return WhiteCard(
      child: Column(
        spacing: KPagePaddings.columnGroupedSpacing,
        children: [
          Row(
            // crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KPagePaddings.columnGroupedSpacing,
            children: [
              Flexible(
                child: TextField(
                  style: KTextStyles.regular16.copyWith(
                    color: KColors.grayLightText,
                  ),
                  decoration: InputDecoration(
                    enabledBorder: textFieldBorder,
                    focusedBorder: textFieldBorder,
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: KColors.grayLightText,
                    ),
                    labelText: "Search",
                    labelStyle: KTextStyles.regular16.copyWith(
                      color: KColors.grayLightText,
                    ),
                  ),
                ),
              ),
              IntrinsicHeight(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: IconButton.outlined(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        width: 1.5,
                        color: isFiltering
                            ? KColors.greenPrimary2
                            : KColors.grayLight,
                      ),
                    ),
                    icon: Icon(
                      Icons.filter_alt_rounded,
                      size: KTextStyles.regular28.fontSize,
                    ),
                    color: isFiltering
                        ? KColors.greenPrimary2
                        : KColors.grayLightText,
                  ),
                ),
              ),
            ],
          ),
          IntrinsicHeight(
            child: Row(
              spacing: KPagePaddings.columnGroupedSpacing,
              children: [
                Expanded(
                  child: _ActionCardButton(
                    iconData: Icons.delete_forever_rounded,
                    onPressed: () {},
                    expensesSelected: expensesSelected,
                  ),
                ),
                VerticalDivider(
                  width: 4,
                  thickness: 2,
                  indent: KPagePaddings.columnGroupedSpacing,
                  endIndent: KPagePaddings.columnGroupedSpacing,
                  color: KColors.grayLight,
                ),
                Expanded(
                  child: _ActionCardButton(
                    iconData: Icons.edit_rounded,
                    onPressed: () {},
                    expensesSelected: expensesSelected,
                  ),
                ),
                VerticalDivider(
                  width: 4,
                  thickness: 2,
                  indent: KPagePaddings.columnGroupedSpacing,
                  endIndent: KPagePaddings.columnGroupedSpacing,
                  color: KColors.grayLight,
                ),
                Expanded(
                  child: _ActionCardButton(
                    iconData: Icons.deselect_rounded,
                    onPressed: () {},
                    expensesSelected: expensesSelected,
                  ),
                ),
              ],
            ),
          ),
          Text(
            "Tap an expense below to select it",
            style: KTextStyles.regular16.copyWith(color: KColors.grayLightText),
          ),
        ],
      ),
    );
  }
}

class _ActionCardButton extends StatelessWidget {
  const _ActionCardButton({
    required this.iconData,
    required this.onPressed,
    required this.expensesSelected,
  });

  final IconData iconData;
  final VoidCallback onPressed;
  final bool expensesSelected;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      onPressed: expensesSelected ? onPressed : null,
      style: FilledButton.styleFrom(
        backgroundColor: KColors.greenPrimary2,
        disabledBackgroundColor: KColors.grayLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(8),
        ),
      ),
      icon: Icon(iconData),
      color: KColors.whiteText,
      disabledColor: KColors.grayLightText,
    );
  }
}
