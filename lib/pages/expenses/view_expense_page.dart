import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/pages/expenses/input_expense_page.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_filter_provider.dart';
import 'package:ez_expense/providers/expense_provider.dart';
import 'package:ez_expense/utilities/currency.dart';
import 'package:ez_expense/utilities/expense_month_year.dart';
import 'package:ez_expense/utilities/time.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:ez_expense/widgets/display/default_animated_snackbar.dart';
import 'package:ez_expense/widgets/display/default_hero_here.dart';
import 'package:ez_expense/widgets/input/category_dropdown_button.dart';
import 'package:ez_expense/widgets/input/date_picker_builder.dart';
import 'package:ez_expense/widgets/input/date_picker_button.dart';
import 'package:ez_expense/widgets/input/neutral_text_field.dart';
import 'package:ez_expense/widgets/input/translucent_outlined_button.dart';
import 'package:ez_expense/widgets/layout/content_column.dart';
import 'package:ez_expense/widgets/layout/fade_shader_mask.dart';
import 'package:ez_expense/widgets/layout/horizontal_list_view.dart';
import 'package:ez_expense/widgets/layout/vertical_list_view.dart';
import 'package:ez_expense/widgets/input/dialog_widgets.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

class ViewExpensePage extends StatefulWidget {
  const ViewExpensePage({super.key});

  @override
  State<ViewExpensePage> createState() => _ViewExpensePageState();
}

class _ViewExpensePageState extends State<ViewExpensePage> {
  bool _compactView = false;
  final Map<String, GlobalKey> _expenseMonthHeaderKeys = {};

  final ScrollController _expenseViewColumnScrollController =
      ScrollController();

  @override
  void dispose() {
    _expenseViewColumnScrollController.dispose();
    super.dispose();
  }

  void _onExpensePressed(String expenseId) {
    context.read<ExpenseFilterProvider>().toggleSelectExpense(expenseId);
  }

  void _onExpenseFilterPressed() {
    showModalBottomSheet(
      context: context,
      builder: (context) => _FilterBottomSheet(),
    );
  }

  void _onExpenseDeletePressed() {
    showDialog(
      context: context,
      builder: (context) => ConfirmationDialog(
        contentText: "Delete selected expenses?",
        onConfirm: () {
          final ExpenseProvider expenseProvider = context
              .read<ExpenseProvider>();
          final ExpenseFilterProvider expenseFilterProvider = context
              .read<ExpenseFilterProvider>();

          final bool multiple =
              expenseFilterProvider.selectedExpenseIdList.length != 1;

          expenseProvider.deleteExpensesById(
            expenseFilterProvider.selectedExpenseIdList,
          );

          _onExpenseDeselectPressed();

          DefaultAnimatedSnackbar(
            text: "Expense${multiple ? "s" : ""} Deleted",
            iconData: Symbols.delete_rounded,
            backgroundColor: KColors.redPrimary2,
          ).show(context);
        },
      ),
    );
  }

  void _onExpenseEditPressed() async {
    final bool editComplete =
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => InputExpensePage(
              editingExpenseIdList: context
                  .read<ExpenseFilterProvider>()
                  .selectedExpenseIdList,
            ),
          ),
        ) ??
        false;

    if (editComplete) {
      _onExpenseDeselectPressed();
    }
  }

  void _onExpenseSelectAllPressed() {
    context.read<ExpenseFilterProvider>().selectAllExpenses();
  }

  void _onExpenseDeselectPressed() {
    context.read<ExpenseFilterProvider>().clearSelectedExpenses();
  }

  void _onExpenseMonthHeaderPressed(String expenseGroupSum) async {
    _setCompactView(false);

    for (int i = 0; i < 10; i++) {
      await Future.delayed(100.ms);

      final BuildContext? context =
          _expenseMonthHeaderKeys[expenseGroupSum]?.currentContext;

      if (context == null || !context.mounted) return;
      Scrollable.ensureVisible(context, duration: 100.ms, alignment: 0.25);
    }
  }

  void _setCompactView(bool value) {
    setState(() {
      _compactView = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, expenseProvider, child) {
        final ExpenseFilterProvider expenseFilterProvider = context
            .watch<ExpenseFilterProvider>();
        final Map<String, List<Expense>> expenseGroups = expenseProvider
            .getFilteredMonthwiseExpenses(expenseFilterProvider);

        return Scaffold(
          appBar: AppBar(title: Text("Your Expenses")),
          body: GestureDetector(
            onScaleUpdate: (details) {
              if (details.scale > 1.1 || details.scale < 0.9) {
                _setCompactView(details.scale < 1);
              }
            },
            child: Padding(
              padding: const EdgeInsetsGeometry.symmetric(
                horizontal: KPagePaddings.horizontalMargin,
                vertical: KPagePaddings.columnSpacing,
              ),
              child: ContentColumn(
                spacing: 6,
                children: [
                  _ActionCard(
                    expenseGroups: expenseGroups,
                    onExpenseFilterPressed: _onExpenseFilterPressed,
                    onExpenseDeletePressed: _onExpenseDeletePressed,
                    onExpenseEditPressed: _onExpenseEditPressed,
                    onExpenseSelectAllPressed: _onExpenseSelectAllPressed,
                    onExpenseDeselectPressed: _onExpenseDeselectPressed,
                  ),
                  _ExpenseViewColumn(
                    controller: _expenseViewColumnScrollController,
                    onExpensePressed: _onExpensePressed,
                    expenseGroups: expenseGroups,
                    onExpenseMonthHeaderPressed: _onExpenseMonthHeaderPressed,
                    expenseMonthHeaderKeys: _expenseMonthHeaderKeys,
                    compact: _compactView,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FilterBottomSheet extends StatelessWidget {
  const _FilterBottomSheet();

  void _onFilterDatePressed(BuildContext context, bool isStart) async {
    final ExpenseFilterProvider expenseFilterProvider = context
        .read<ExpenseFilterProvider>();

    DateTime? selectedDateTime = await showDatePicker(
      context: context,
      firstDate: DateTime(0),
      lastDate: normalizeDateTime(DateTime.now()),
      barrierDismissible: false,
      initialDate:
          (isStart
              ? expenseFilterProvider.filterDateStart
              : expenseFilterProvider.filterDateEnd) ??
          DateTime.now(),
      builder: (context, child) => DatePickerBuilder(child: child!),
    );

    if (selectedDateTime != null) {
      selectedDateTime = normalizeDateTime(selectedDateTime);
    }

    if (isStart) {
      expenseFilterProvider.filterDateStart = selectedDateTime;
    } else {
      expenseFilterProvider.filterDateEnd = selectedDateTime;
    }
  }

  void _onFilterClearPressed(BuildContext context) {
    context.read<ExpenseFilterProvider>().clearAllFilters();
  }

  void _onFilterCategorySelect(BuildContext context, String? categoryId) {
    context.read<ExpenseFilterProvider>().addCategoryToFilter(categoryId);
  }

  void _onFilterCategoryChipPressed(BuildContext context, String? categoryId) {
    context.read<ExpenseFilterProvider>().removeCategoryFromFilter(categoryId);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseFilterProvider>(
      builder: (context, expenseFilterProvider, child) => BottomSheet(
        enableDrag: false,
        backgroundColor: context.kColors.card,
        onClosing: () {},
        builder: (context) {
          final Iterable<Category> dropdownFilterCategories =
              [...context.read<CategoryProvider>().historicCategoryList]
                ..removeWhere(
                  (category) => expenseFilterProvider.filterCategoryIdList
                      .contains(category.id),
                );
          final bool showNullOption = expenseFilterProvider.filterCategoryIdList
              .contains(null);

          return Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _FilterTitleText(title: "Filters", center: true),
                SizedBox(height: KPagePaddings.columnSpacing),
                _FilterTitleText(title: "Date"),
                Row(
                  spacing: KPagePaddings.columnGroupedSpacing,
                  children: [
                    Expanded(
                      child: DatePickerButton(
                        selectedDate: expenseFilterProvider.filterDateStart,
                        onPressed: () => _onFilterDatePressed(context, true),
                        compact: true,
                        missingDateText: "Start",
                      ),
                    ),
                    Expanded(
                      child: DatePickerButton(
                        selectedDate: expenseFilterProvider.filterDateEnd,
                        onPressed: () => _onFilterDatePressed(context, false),
                        compact: true,
                        missingDateText: "End",
                      ),
                    ),
                  ],
                ),
                SizedBox(height: KPagePaddings.columnSpacing),
                _FilterTitleText(title: "Amount"),
                SizedBox(height: KPagePaddings.columnGroupedSpacing),
                Row(
                  spacing: KPagePaddings.columnGroupedSpacing,
                  children: [
                    Expanded(child: _FilterAmountTextField(isStart: true)),
                    Expanded(child: _FilterAmountTextField(isStart: false)),
                  ],
                ),
                SizedBox(height: KPagePaddings.columnSpacing),
                _FilterTitleText(title: "Category"),
                CategoryDropdownButton(
                  categoryList: dropdownFilterCategories,
                  selectedCategoryId: null,
                  filtering: true,
                  showNullOption: !showNullOption,
                  onChanged: (categoryId) =>
                      _onFilterCategorySelect(context, categoryId),
                ),
                FadeShaderMask(
                  axis: Axis.horizontal,
                  ratio: 0.025,
                  child: HorizontalListView(
                    height: 40,
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    itemCount:
                        expenseFilterProvider.filterCategoryIdList.length,
                    itemBuilder: (context, index) {
                      final String? categoryId = expenseFilterProvider
                          .filterCategoryIdList
                          .elementAt(index);

                      final Category? category = categoryId == null
                          ? null
                          : context.read<CategoryProvider>().getCategoryById(
                              categoryId,
                            );

                      String categoryName = category?.name ?? "Uncategorized";
                      Color categoryColor =
                          category?.color ?? KCategory.defaultColor;

                      return Chip(
                        label: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 150),
                          child: Text(
                            categoryName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        labelStyle: KTextStyles.medium12.copyWith(
                          color: KColors.whiteText,
                        ),
                        labelPadding: EdgeInsets.symmetric(horizontal: 4),
                        deleteIcon: Icon(
                          Icons.close_rounded,
                          color: KColors.whiteText,
                          size: KTextStyles.regular16.fontSize,
                        ),
                        backgroundColor: categoryColor,
                        shape: StadiumBorder(),
                        side: BorderSide.none,
                        onDeleted: () =>
                            _onFilterCategoryChipPressed(context, categoryId),
                      );
                    },
                    separatorBuilder: (context, index) => SizedBox(width: 6),
                  ),
                ),
                Spacer(),
                TranslucentOutlinedButton(
                  label: Text("Clear", style: KTextStyles.regular22),
                  icon: Icon(
                    Icons.filter_alt_off_rounded,
                    size: KTextStyles.regular22.fontSize,
                  ),
                  color: KColors.pinkSecondary2,
                  onPressed: () => _onFilterClearPressed(context),
                ),
                SizedBox(height: KPagePaddings.columnGroupedSpacing),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FilterTitleText extends StatelessWidget {
  const _FilterTitleText({required this.title, this.center = false});

  final String title;
  final bool center;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: (center ? KTextStyles.regular22 : KTextStyles.regular16).copyWith(
        color: context.kColors.grayText,
      ),
      textAlign: center ? TextAlign.center : TextAlign.left,
    );
  }
}

class _FilterAmountTextField extends StatelessWidget {
  const _FilterAmountTextField({required this.isStart});

  final bool isStart;

  @override
  Widget build(BuildContext context) {
    final ExpenseFilterProvider expenseFilterProvider = context
        .read<ExpenseFilterProvider>();

    final OutlineInputBorder textFieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(width: 1.5, color: context.kColors.gray),
    );
    final OutlineInputBorder errorTextFieldBorder = textFieldBorder.copyWith(
      borderSide: BorderSide(width: 3, color: KColors.pinkSecondary2),
    );

    return TextField(
      controller: isStart
          ? expenseFilterProvider.filterAmountStartController
          : expenseFilterProvider.filterAmountEndController,
      onChanged: (value) => expenseFilterProvider.onAmountRangeUpdate(),
      textAlign: TextAlign.center,
      style: KTextStyles.medium16.copyWith(
        color: expenseFilterProvider.invalidAmountValues
            ? KColors.pinkSecondary3
            : context.kColors.grayText,
      ),
      decoration: InputDecoration(
        label: Center(child: Text("₹ ${isStart ? "Start" : "End"}")),
        labelStyle: KTextStyles.regular16.copyWith(
          color: context.kColors.grayText,
        ),
        errorText: expenseFilterProvider.invalidAmountValues
            ? "Invalid Range"
            : null,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        visualDensity: VisualDensity(vertical: VisualDensity.minimumDensity),
        enabledBorder: textFieldBorder,
        focusedBorder: textFieldBorder,
        errorBorder: errorTextFieldBorder,
        focusedErrorBorder: errorTextFieldBorder,
        errorStyle: KTextStyles.medium12.copyWith(
          color: KColors.pinkSecondary2,
        ),
      ),
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
    );
  }
}

class _ExpenseViewColumn extends StatelessWidget {
  const _ExpenseViewColumn({
    required this.controller,
    required this.onExpensePressed,
    required this.expenseGroups,
    required this.onExpenseMonthHeaderPressed,
    required this.expenseMonthHeaderKeys,
    required this.compact,
  });

  final ScrollController controller;
  final ValueChanged<String> onExpensePressed;
  final Map<String, List<Expense>> expenseGroups;
  final void Function(String) onExpenseMonthHeaderPressed;
  final Map<String, GlobalKey> expenseMonthHeaderKeys;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return FadeShaderMask(
      ratio: 0.025,
      child: ClippedHeroHereSwitcher(
        child: VerticalListView(
          height: MediaQuery.of(context).size.height * 0.64,
          controller: controller,
          itemCount: expenseGroups.length,
          itemBuilder: (context, index) {
            final MapEntry<String, List<Expense>> expenseGroupEntry =
                expenseGroups.entries.elementAt(index);
            final String expenseGroupKey = expenseGroupEntry.key;
            final List<Expense> expenseGroupValue = expenseGroupEntry.value;

            final double maxMonthHeight = 250;
            final GlobalKey headerKey = expenseMonthHeaderKeys.putIfAbsent(
              expenseGroupKey,
              () => GlobalObjectKey(Object()),
            );

            return compact
                ? _ExpenseMonthHeader(
                    expenseGroupKey: expenseGroupKey,
                    expenseGroupValue: expenseGroupValue,
                    onExpenseMonthHeaderPressed: onExpenseMonthHeaderPressed,
                    key: headerKey,
                    compact: true,
                  )
                : WhiteCard(
                    padding: EdgeInsets.only(top: 10, left: 10, right: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ExpenseMonthHeader(
                          expenseGroupKey: expenseGroupKey,
                          expenseGroupValue: expenseGroupValue,
                          key: headerKey,
                        ),

                        _ExpenseContainer(
                          maxMonthHeight: maxMonthHeight,
                          expenseGroupValue: expenseGroupValue,
                          onExpensePressed: onExpensePressed,
                        ),
                      ],
                    ),
                  );
          },
          separatorBuilder: (context, index) =>
              SizedBox(height: KPagePaddings.columnSpacing),
        ),
      ),
    );
  }
}

class _ExpenseContainer extends StatelessWidget {
  const _ExpenseContainer({
    required this.maxMonthHeight,
    required this.expenseGroupValue,
    required this.onExpensePressed,
  });

  final double maxMonthHeight;
  final List<Expense> expenseGroupValue;
  final ValueChanged<String> onExpensePressed;

  @override
  Widget build(BuildContext context) {
    return FadeShaderMask(
      child: Consumer<ExpenseFilterProvider>(
        builder: (context, expenseFilterProvider, child) => VerticalListView(
          height: maxMonthHeight,
          shrinkWrap: true,
          itemCount: expenseGroupValue.length,
          separatorBuilder: (context, index) =>
              SizedBox(height: KPagePaddings.columnGroupedSpacing),
          itemBuilder: (context, index) {
            final Expense expense = expenseGroupValue[index];
            final Category? category = context
                .read<ExpenseProvider>()
                .getExpenseCategory(expense);

            final String categoryName = category?.name ?? KCategory.defaultName;
            final Color categoryColor =
                category?.color ?? KCategory.defaultColor;
            final IconData categoryIconData =
                category?.iconData ?? KCategory.defaultIconData;

            final selected = expenseFilterProvider.isExpenseIdSelected(
              expense.id,
            );

            return _ExpenseCard(
              onExpensePressed: onExpensePressed,
              expense: expense,
              selected: selected,
              categoryColor: categoryColor,
              categoryIconData: categoryIconData,
              categoryName: categoryName,
            );
          },
        ),
      ),
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  const _ExpenseCard({
    required this.onExpensePressed,
    required this.expense,
    required this.selected,
    required this.categoryColor,
    required this.categoryIconData,
    required this.categoryName,
  });

  final ValueChanged<String> onExpensePressed;
  final Expense expense;
  final bool selected;
  final Color categoryColor;
  final IconData categoryIconData;
  final String categoryName;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onExpensePressed(expense.id),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(width: selected ? 6 : 5, color: categoryColor),
          ),
          borderRadius: BorderRadius.circular(6),
          color: categoryColor.withValues(alpha: 0.25),
        ),
        child: AnimatedContainer(
          duration: 150.ms,
          curve: Curves.easeOut,
          padding: EdgeInsets.only(
            top: selected ? 7.5 : 10,
            right: selected ? 4.5 : 10,
            bottom: selected ? 7.5 : 10,
            left: 10,
          ),
          decoration: BoxDecoration(
            border: selected
                ? Border.all(
                    width: 2.5,
                    color: categoryColor.withValues(alpha: 0.5),
                  )
                : null,
            borderRadius: BorderRadius.horizontal(right: Radius.circular(6)),
          ),
          child: Row(
            spacing: KPagePaddings.columnGroupedSpacing,
            children: [
              Icon(
                categoryIconData,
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
                        color: context.kColors.grayText,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (expense.description != null)
                      Text(
                        expense.description!,
                        style: KTextStyles.regular12.copyWith(
                          color: context.kColors.grayText,
                        ),
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      formatCurrency(expense.amount),
                      style: KTextStyles.medium16.copyWith(
                        color: context.kColors.grayText,
                      ),
                      textAlign: TextAlign.end,
                    ),
                    Text(
                      expense.createdAtDDMMYY,
                      style: KTextStyles.regular12.copyWith(
                        color: context.kColors.grayText,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpenseMonthHeader extends StatelessWidget {
  const _ExpenseMonthHeader({
    super.key,
    required this.expenseGroupKey,
    required this.expenseGroupValue,
    this.onExpenseMonthHeaderPressed,
    this.compact = false,
  });

  final String expenseGroupKey;
  final List<Expense> expenseGroupValue;
  final void Function(String)? onExpenseMonthHeaderPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double expenseGroupSum = context
        .read<ExpenseProvider>()
        .getExpenseListSum(expenseGroupValue);

    return Padding(
      padding: EdgeInsetsGeometry.only(
        left: compact ? 10 : 0,
        right: compact ? 10 : 0,
        bottom: compact ? 0 : 4,
      ),
      child: GestureDetector(
        onTap: () => onExpenseMonthHeaderPressed?.call(expenseGroupKey),
        child: SpringyHeroHere(
          key: ValueKey((expenseGroupKey, compact)),
          tag: expenseGroupKey,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: KColors.purpleSecondary2,
              boxShadow: [
                BoxShadow(
                  color: KColors.purpleSecondary3,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  getLabelFromExpenseGroupKey(expenseGroupKey),
                  style: KTextStyles.medium22,
                ),
                Text(
                  formatCurrency(expenseGroupSum),
                  style: KTextStyles.medium22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.expenseGroups,
    required this.onExpenseFilterPressed,
    required this.onExpenseDeletePressed,
    required this.onExpenseEditPressed,
    required this.onExpenseSelectAllPressed,
    required this.onExpenseDeselectPressed,
  });

  final Map<String, List<Expense>> expenseGroups;

  final VoidCallback onExpenseFilterPressed;
  final VoidCallback onExpenseDeletePressed;
  final VoidCallback onExpenseEditPressed;
  final VoidCallback onExpenseSelectAllPressed;
  final VoidCallback onExpenseDeselectPressed;

  @override
  Widget build(BuildContext context) {
    final ExpenseFilterProvider expenseFilterProvider = context
        .watch<ExpenseFilterProvider>();

    final Set<String> selectedExpenseIdList =
        expenseFilterProvider.selectedExpenseIdList;
    final bool expensesSelected = selectedExpenseIdList.isNotEmpty;
    final int filteredExpenseCount = expenseGroups.values
        .expand<Expense>((expenses) => expenses)
        .length;
    final bool allExpensesSelected =
        selectedExpenseIdList.length == filteredExpenseCount;

    final ExpenseProvider expenseProvider = context.read<ExpenseProvider>();

    final double selectedExpenseSum = expenseProvider.getExpenseListSum(
      selectedExpenseIdList.map<Expense>(
        (id) => expenseProvider.getExpenseById(id)!,
      ),
    );
    final double filteredExpenseSum = expenseProvider.getExpenseGroupSum(
      expenseGroups,
    );

    return WhiteCard(
      child: Column(
        spacing: KPagePaddings.columnGroupedSpacing,
        children: [
          Row(
            spacing: KPagePaddings.columnGroupedSpacing,
            children: [
              Flexible(
                child: NeutralTextField(
                  labelText: "Search",
                  prefixIconData: Icons.search_rounded,
                  controller: expenseFilterProvider.filterSearchController,
                ),
              ),
              IntrinsicHeight(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: IconButton.filled(
                    onPressed: onExpenseFilterPressed,
                    style: FilledButton.styleFrom(
                      backgroundColor: expenseFilterProvider.isFiltering
                          ? KColors.pinkSecondary2
                          : Colors.transparent,
                      side: BorderSide(
                        width: expenseFilterProvider.isFiltering ? 0 : 1.5,
                        color: context.kColors.gray,
                      ),
                    ),
                    icon: Icon(
                      Icons.filter_alt_rounded,
                      size: KTextStyles.regular28.fontSize,
                    ),
                    color: expenseFilterProvider.isFiltering
                        ? KColors.whiteText
                        : context.kColors.grayText,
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
                    iconData: Symbols.delete_rounded,
                    onPressed: onExpenseDeletePressed,
                    enabled: expensesSelected,
                    tooltipText: "Delete",
                  ),
                ),
                VerticalDivider(
                  width: 4,
                  thickness: 2,
                  indent: KPagePaddings.columnGroupedSpacing,
                  endIndent: KPagePaddings.columnGroupedSpacing,
                  color: context.kColors.gray,
                ),
                Expanded(
                  child: _ActionCardButton(
                    iconData: Icons.edit_rounded,
                    onPressed: onExpenseEditPressed,
                    enabled: expensesSelected,
                    tooltipText: "Edit",
                  ),
                ),
                VerticalDivider(
                  width: 4,
                  thickness: 2,
                  indent: KPagePaddings.columnGroupedSpacing,
                  endIndent: KPagePaddings.columnGroupedSpacing,
                  color: context.kColors.gray,
                ),
                Expanded(
                  child: _ActionCardButton(
                    iconData: Icons.select_all_rounded,
                    onPressed: onExpenseSelectAllPressed,
                    enabled: !allExpensesSelected,
                    tooltipText: "Select All",
                  ),
                ),
                VerticalDivider(
                  width: 4,
                  thickness: 2,
                  indent: KPagePaddings.columnGroupedSpacing,
                  endIndent: KPagePaddings.columnGroupedSpacing,
                  color: context.kColors.gray,
                ),
                Expanded(
                  child: _ActionCardButton(
                    iconData: Icons.deselect_rounded,
                    onPressed: onExpenseDeselectPressed,
                    enabled: expensesSelected,
                    tooltipText: "Deselect All",
                  ),
                ),
              ],
            ),
          ),
          IntrinsicHeight(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: KPagePaddings.columnGroupedSpacing,
              children: expenseGroups.isEmpty
                  ? [
                      Text(
                        !expenseProvider.expensesExist
                            ? "Create an expense to get started"
                            : "No expenses match your filters",
                        style: KTextStyles.regular16.copyWith(
                          color: context.kColors.grayText,
                        ),
                      ),
                    ]
                  : [
                      if (!expensesSelected &&
                          !expenseFilterProvider.isFiltering)
                        Text(
                          "Tap an expense below to select it",
                          style: KTextStyles.regular16.copyWith(
                            color: context.kColors.grayText,
                          ),
                        ),

                      if (expensesSelected)
                        Expanded(
                          child: Row(
                            spacing: KPagePaddings.columnGroupedSpacing,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  "Selected (${selectedExpenseIdList.length}): ",
                                  style: KTextStyles.regular16.copyWith(
                                    color: context.kColors.grayText,
                                  ),
                                ),
                              ),
                              Text(
                                formatCurrency(selectedExpenseSum),
                                style: KTextStyles.medium16.copyWith(
                                  color: context.kColors.grayText,
                                ),
                                maxLines: 1,
                                textAlign: TextAlign.right,
                              ),
                            ],
                          ),
                        ),
                      if (expensesSelected && expenseFilterProvider.isFiltering)
                        VerticalDivider(
                          width: 4,
                          thickness: 2,
                          color: context.kColors.gray,
                        ),
                      if (expenseFilterProvider.isFiltering)
                        Expanded(
                          child: Row(
                            spacing: KPagePaddings.columnGroupedSpacing,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  "Filtered ($filteredExpenseCount):",
                                  style: KTextStyles.regular16.copyWith(
                                    color: context.kColors.grayText,
                                  ),
                                ),
                              ),
                              Text(
                                formatCurrency(filteredExpenseSum),
                                style: KTextStyles.medium16.copyWith(
                                  color: context.kColors.grayText,
                                ),
                                maxLines: 1,
                                textAlign: TextAlign.right,
                              ),
                            ],
                          ),
                        ),
                    ],
            ),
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
    required this.enabled,
    required this.tooltipText,
  });

  final IconData iconData;
  final VoidCallback onPressed;
  final bool enabled;
  final String tooltipText;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltipText,
      triggerMode: enabled
          ? TooltipTriggerMode.longPress
          : TooltipTriggerMode.tap,
      child: IconButton.filled(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: KColors.greenPrimary2,
          disabledBackgroundColor: context.kColors.gray,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(8),
          ),
        ),
        icon: Icon(iconData, fill: 1),
        color: KColors.whiteText,
        disabledColor: context.kColors.grayText,
      ),
    );
  }
}
