import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_provider.dart';
import 'package:ez_expense/utilities/currency.dart';
import 'package:ez_expense/utilities/expense_month_year.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:ez_expense/widgets/layout/vertical_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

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

  void _onExpenseDeletePressed(BuildContext context) {
    context.read<ExpenseProvider>().deleteExpensesById(_selectedExpenseIds);
    setState(() {
      _selectedExpenseIds.clear();
    });
  }

  void _onExpenseDeselectPressed() {
    setState(() {
      _selectedExpenseIds.clear();
    });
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
        child: SingleChildScrollView(
          clipBehavior: Clip.none,
          physics: BouncingScrollPhysics(),
          child: Column(
            children: [
              _ActionCard(
                isFiltering: _isFiltering,
                expensesSelected: _selectedExpenseIds.isNotEmpty,
                onExpenseDeletePressed: _onExpenseDeletePressed,
                onExpenseDeselectPressed: _onExpenseDeselectPressed,
              ),
              _ExpenseViewColumn(
                onExpensePressed: _onExpensePressed,
                selectedExpenseIds: _selectedExpenseIds,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpenseViewColumn extends StatelessWidget {
  const _ExpenseViewColumn({
    required this.onExpensePressed,
    required this.selectedExpenseIds,
  });

  final ValueChanged<String> onExpensePressed;
  final List<String> selectedExpenseIds;

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, expenseProvider, child) {
        final Map<String, List<Expense>> expenseGroups = expenseProvider
            .getFilteredMonthwiseExpenses();

        return VerticalListView(
          height: MediaQuery.of(context).size.height * 0.64,
          itemCount: expenseGroups.length,
          itemBuilder: (context, index) {
            final MapEntry<String, List<Expense>> expenseGroupEntry =
                expenseGroups.entries.elementAt(index);
            final String expenseGroupKey = expenseGroupEntry.key;
            final List<Expense> expenseGroupValue = expenseGroupEntry.value;

            final double maxMonthHeight = 250;

            return WhiteCard(
              padding: EdgeInsets.only(top: 10, left: 10, right: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ExpenseMonthHeader(
                    expenseGroupKey: expenseGroupKey,
                    expenseGroupValue: expenseGroupValue,
                  ),
                  _ExpenseCard(
                    maxMonthHeight: maxMonthHeight,
                    expenseGroupValue: expenseGroupValue,
                    selectedExpenseIds: selectedExpenseIds,
                    onExpensePressed: onExpensePressed,
                  ),
                ],
              ),
            );
          },
          separatorBuilder: (context, index) =>
              SizedBox(height: KPagePaddings.columnSpacing),
        );
      },
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  const _ExpenseCard({
    required this.maxMonthHeight,
    required this.expenseGroupValue,
    required this.selectedExpenseIds,
    required this.onExpensePressed,
  });

  final double maxMonthHeight;
  final List<Expense> expenseGroupValue;
  final List<String> selectedExpenseIds;
  final ValueChanged<String> onExpensePressed;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        colors: [
          Colors.transparent,
          Colors.black,
          Colors.black,
          Colors.transparent,
        ],
        stops: [0, 0.1, 0.9, 1],
        begin: AlignmentGeometry.topCenter,
        end: AlignmentGeometry.bottomCenter,
      ).createShader(bounds),
      child: VerticalListView(
        height: maxMonthHeight,
        shrinkWrap: true,
        itemCount: expenseGroupValue.length,
        separatorBuilder: (context, index) =>
            SizedBox(height: KPagePaddings.columnGroupedSpacing),
        itemBuilder: (context, index) {
          final Expense expense = expenseGroupValue[index];
          final Category? category = context
              .read<ExpenseProvider>()
              .getExpenseCategoryId(expense, context.read<CategoryProvider>());

          final String categoryName = category?.name ?? KCategory.defaultName;

          final Color categoryColor = category == null
              ? KCategory.defaultColor
              : KCategory.colors[category.colorIndex];
          final IconData categoryIcon = category == null
              ? KCategory.defaultIcon
              : KCategory.icons[category.iconIndex];

          final selected = selectedExpenseIds.contains(expense.id);

          return GestureDetector(
            onTap: () => onExpensePressed(expense.id),
            child: AnimatedContainer(
              duration: 100.ms,
              curve: Curves.easeOut,
              margin: EdgeInsets.symmetric(horizontal: 10),
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(
                    width: selected ? 10 : 5,
                    color: categoryColor,
                  ),
                ),
                borderRadius: BorderRadius.circular(6),
                color: categoryColor.withValues(alpha: 0.25),
              ),
              child: Row(
                spacing: KPagePaddings.columnGroupedSpacing,
                children: [
                  Icon(
                    categoryIcon,
                    color: categoryColor,
                    size: KTextStyles.regular28.fontSize,
                  ),
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "$categoryName${expense.merchant != null ? " • ${expense.merchant}" : ""}",
                          style: KTextStyles.regular16.copyWith(
                            color: KColors.grayLightText,
                          ),
                        ),
                        if (expense.description != null)
                          Text(
                            expense.description!,
                            style: KTextStyles.regular12.copyWith(
                              color: KColors.grayLightText,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Flexible(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          formatCurrency(expense.amount),
                          style: KTextStyles.medium16.copyWith(
                            color: KColors.grayLightText,
                          ),
                          textAlign: TextAlign.end,
                        ),
                        Text(
                          expense.createdAtDDMMYY,
                          style: KTextStyles.regular12.copyWith(
                            color: KColors.grayLightText,
                          ),
                          textAlign: TextAlign.end,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ExpenseMonthHeader extends StatelessWidget {
  const _ExpenseMonthHeader({
    required this.expenseGroupKey,
    required this.expenseGroupValue,
  });

  final String expenseGroupKey;
  final List<Expense> expenseGroupValue;

  @override
  Widget build(BuildContext context) {
    final double expenseGroupSum = context
        .read<ExpenseProvider>()
        .getExpenseGroupSum(expenseGroupValue);

    return Container(
      margin: EdgeInsets.only(bottom: 4),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: KColors.purpleSecondary2,
        boxShadow: [
          BoxShadow(color: KColors.purpleSecondary3, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            getLabelFromExpenseGroupKey(expenseGroupKey),
            style: KTextStyles.medium22,
          ),
          Text(formatCurrency(expenseGroupSum), style: KTextStyles.medium22),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.isFiltering,
    required this.expensesSelected,
    required this.onExpenseDeletePressed,
    required this.onExpenseDeselectPressed,
  });

  final bool isFiltering;
  final bool expensesSelected;

  final Function(BuildContext) onExpenseDeletePressed;
  final VoidCallback onExpenseDeselectPressed;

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
                    onPressed: () => onExpenseDeletePressed(context),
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
                    onPressed: onExpenseDeselectPressed,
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
