import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_provider.dart';
import 'package:ez_expense/utilities/currency.dart';
import 'package:ez_expense/utilities/time.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:ez_expense/widgets/input/date_picker_builder.dart';
import 'package:ez_expense/widgets/input/date_picker_button.dart';
import 'package:ez_expense/widgets/layout/content_column.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class GraphPage extends StatefulWidget {
  const GraphPage({super.key, this.viewMonth});

  final DateTime? viewMonth;

  @override
  State<GraphPage> createState() => _GraphPageState();
}

class _GraphPageState extends State<GraphPage> {
  late DateTime _filterDateStart;
  late DateTime _filterDateEnd;

  @override
  void initState() {
    super.initState();

    _initializeDateFilter();
  }

  void _initializeDateFilter() {
    final DateTime now = DateTime.now();

    if (widget.viewMonth != null &&
        !(widget.viewMonth!.year == now.year &&
            widget.viewMonth!.month == now.month)) {
      _filterDateStart = DateTime(
        widget.viewMonth!.year,
        widget.viewMonth!.month,
        1,
      );
      _filterDateEnd = DateTime(
        widget.viewMonth!.year,
        widget.viewMonth!.month + 1,
        0,
      );
    } else {
      _filterDateStart = DateTime(now.year, now.month);
      _filterDateEnd = normalizeDateTime(now);
    }
  }

  void _onFilterDatePressed(bool isStart) async {
    DateTime? selectedDateTime = await showDatePicker(
      context: context,
      firstDate: DateTime(0),
      lastDate: normalizeDateTime(DateTime.now()),
      barrierDismissible: false,
      initialDate: (isStart ? _filterDateStart : _filterDateEnd),
      builder: (context, child) => DatePickerBuilder(child: child!),
    );

    if (selectedDateTime == null) return;

    selectedDateTime = normalizeDateTime(selectedDateTime);

    if (isStart) {
      _filterDateStart = selectedDateTime;
    } else {
      _filterDateEnd = selectedDateTime;
    }

    if (_filterDateStart.isAfter(_filterDateEnd)) {
      final DateTime swapVariable = _filterDateStart;
      _filterDateStart = _filterDateEnd;
      _filterDateEnd = swapVariable;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Graphs")),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: KPagePaddings.horizontalMargin,
          vertical: KPagePaddings.columnSpacing,
        ),
        child: Consumer<ExpenseProvider>(
          builder: (context, expenseProvider, child) {
            final List<Expense> filteredExpenseList = expenseProvider
                .getExpenseWithinDateRange(_filterDateStart, _filterDateEnd);
            final double totalAmount = expenseProvider.getExpenseListSum(
              filteredExpenseList,
            );

            return ContentColumn(
              children: [
                _CategoryPieChart(
                  filteredExpenseList: filteredExpenseList,
                  total: totalAmount,
                  filterDateStart: _filterDateStart,
                  filterDateEnd: _filterDateEnd,
                  onFilterDatePressed: _onFilterDatePressed,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FilterDateCard extends StatelessWidget {
  const _FilterDateCard({
    required this.totalAmount,
    required this.filterDateStart,
    required this.filterDateEnd,
    required this.onFilterDatePressed,
  });

  final double totalAmount;
  final DateTime filterDateStart;
  final DateTime filterDateEnd;
  final void Function(bool) onFilterDatePressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: KColors.orangePrimary2,
        boxShadow: [
          BoxShadow(color: KColors.shadow, offset: Offset(0, 2), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          Text(
            "Total Expenses",
            style: KTextStyles.regular16.copyWith(color: KColors.whiteText),
          ),
          Text(
            formatCurrency(totalAmount),
            style: KTextStyles.medium28.copyWith(color: KColors.whiteText),
          ),
          Divider(
            thickness: 2,
            color: KColors.depth,
            indent: 90,
            endIndent: 90,
            radius: BorderRadius.circular(2),
          ),
          Row(
            spacing: KPagePaddings.columnGroupedSpacing,
            children: [
              Expanded(
                child: DatePickerButton(
                  selectedDate: filterDateStart,
                  onPressed: () => onFilterDatePressed(true),
                  missingDateText: "Start",
                  compact: true,
                  white: true,
                ),
              ),
              Expanded(
                child: DatePickerButton(
                  selectedDate: filterDateEnd,
                  onPressed: () => onFilterDatePressed(false),
                  missingDateText: "End",
                  compact: true,
                  white: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryPieChart extends StatefulWidget {
  const _CategoryPieChart({
    required this.filteredExpenseList,
    required this.total,
    required this.filterDateStart,
    required this.filterDateEnd,
    required this.onFilterDatePressed,
  });

  final List<Expense> filteredExpenseList;
  final double total;
  final DateTime filterDateStart;
  final DateTime filterDateEnd;
  final void Function(bool) onFilterDatePressed;

  static const double radius = 40;
  static const double borderWidth = 5;

  @override
  State<_CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<_CategoryPieChart> {
  String? _selectedCategoryId;
  final Map<String, (int, Category?, int)> _categoryDisplayMap = {};

  void _onPieChartPressed(FlTouchEvent event, PieTouchResponse? response) {
    final touchResponse = response?.touchedSection;
    if (event is! FlTapDownEvent) return;

    final String? title = touchResponse?.touchedSection?.title;

    if (title == null) return;

    setState(() {
      _selectedCategoryId = _selectedCategoryId != title ? title : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ExpenseProvider expenseProvider = context.read<ExpenseProvider>();
    final CategoryProvider categoryProvider = context.watch<CategoryProvider>();

    _categoryDisplayMap.clear();

    final List<PieChartSectionData> sections =
        [...categoryProvider.categoryList, null]
            .map(
              (category) => _CategoryPieChartSection(
                category,
                _selectedCategoryId,
                _categoryDisplayMap,
                widget.filteredExpenseList,
                widget.total,
                expenseProvider,
              ),
            )
            .toList();

    var (
      int? selectedCategoryPercentage,
      Category? selectedCategory,
      int? selectedCategoryValue,
    ) = _categoryDisplayMap[_selectedCategoryId] ?? (null, null, null);

    if (selectedCategoryValue == 0) {
      _selectedCategoryId = null;
      selectedCategory = null;
    }

    final String selectedCategoryName =
        selectedCategory?.name ?? "Uncategorized";
    final IconData selectedCategoryIcon =
        selectedCategory?.iconData ?? KCategory.defaultIconData;
    final Color selectedCategoryColor =
        selectedCategory?.color ?? KCategory.defaultColor;

    final HSLColor hslColor = HSLColor.fromColor(selectedCategoryColor);
    final Color selectedTextColor = hslColor
        .withLightness(
          hslColor.lightness -
              0.075 *
                  (Theme.of(context).brightness == Brightness.dark ? -1 : 1),
        )
        .toColor();

    final double dimensions = MediaQuery.widthOf(context) * 0.6;

    return WhiteCard(
      padding: EdgeInsets.fromLTRB(10, 20, 10, 10),
      child: Column(
        spacing: KPagePaddings.columnSpacing,
        children: [
          Text(
            "Category Breakdown",
            style: KTextStyles.regular22.copyWith(
              color: context.kColors.grayText,
            ),
          ),
          SizedBox.square(
            dimension: dimensions,
            child: Stack(
              children: [
                if (_selectedCategoryId != null)
                  Positioned.fill(
                    child: Center(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: "$selectedCategoryPercentage%",
                              style: KTextStyles.regular40,
                            ),
                            TextSpan(text: "\nof expenses"),
                          ],
                          style: KTextStyles.medium16.copyWith(
                            color: selectedTextColor,
                            height: 0.9,
                          ),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: PieChart(
                    PieChartData(
                      sections: sections,
                      pieTouchData: PieTouchData(
                        enabled: true,
                        touchCallback: _onPieChartPressed,
                      ),
                      startDegreeOffset: -90,
                      centerSpaceColor: selectedCategoryColor.withValues(
                        alpha: 0.15,
                      ),
                      sectionsSpace: 0,
                    ),
                  ),
                ),
                _PieChartBorder(
                  dimensions: dimensions,
                  empty: widget.total == 0,
                ),
                _PieChartBorder(
                  dimensions:
                      dimensions -
                      (_CategoryPieChart.radius -
                              _CategoryPieChart.borderWidth) *
                          2,
                  empty: widget.total == 0,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: _SelectedCategoryChip(
              show: _selectedCategoryId != null,
              total: widget.total,
              categoryIcon: selectedCategoryIcon,
              categoryName: selectedCategoryName,
              categoryColor: selectedCategoryColor,
              categoryValue: selectedCategoryValue ?? 0,
            ),
          ),
          _FilterDateCard(
            totalAmount: widget.total,
            filterDateStart: widget.filterDateStart,
            filterDateEnd: widget.filterDateEnd,
            onFilterDatePressed: widget.onFilterDatePressed,
          ),
        ],
      ),
    );
  }
}

class _SelectedCategoryChip extends StatelessWidget {
  const _SelectedCategoryChip({
    required this.show,
    required this.total,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    required this.categoryValue,
  });

  final bool show;
  final double total;
  final String categoryName;
  final IconData categoryIcon;
  final Color categoryColor;
  final int categoryValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      decoration: ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(width: 2, color: KColors.highlight),
        ),
        color: categoryColor,
        shadows: [
          BoxShadow(color: categoryColor, offset: Offset(0, 2)),
          BoxShadow(color: KColors.depth, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        spacing: KPagePaddings.columnGroupedSpacing,
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: show
            ? [
                Icon(categoryIcon, color: KColors.whiteText, size: 20),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.widthOf(context) * 0.4,
                  ),
                  child: Text(
                    categoryName,
                    style: KTextStyles.medium16.copyWith(
                      color: KColors.whiteText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: KPagePaddings.columnGroupedSpacing),
                Text(
                  formatCurrency(categoryValue),
                  style: KTextStyles.bold16.copyWith(color: KColors.whiteText),
                ),
              ]
            : [
                Text(
                  total == 0 ? "No Expenses" : "Tap a segment",
                  style: KTextStyles.medium16.copyWith(
                    color: KColors.whiteText,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
      ),
    );
  }
}

class _PieChartBorder extends StatelessWidget {
  const _PieChartBorder({required this.dimensions, required this.empty});

  final double dimensions;
  final bool empty;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: true,
      child: Center(
        child: Container(
          width: dimensions,
          height: dimensions,
          decoration: ShapeDecoration(
            shape: OvalBorder(
              side: BorderSide(
                width: _CategoryPieChart.borderWidth,
                color: empty ? context.kColors.gray : KColors.highlight,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryPieChartSection extends PieChartSectionData {
  _CategoryPieChartSection._({
    required double value,
    required bool selected,
    required String categoryId,
    required String categoryName,
    required Color categoryColor,
  }) : super(
         color: selected
             ? Color.lerp(categoryColor, Colors.white, 0.1)
             : categoryColor,
         showTitle: false,
         title: categoryId,
         radius: _CategoryPieChart.radius,
         value: value,
       );

  factory _CategoryPieChartSection(
    Category? category,
    String? selectedCategoryId,
    Map<String, (int, Category?, int)> categoryDisplayMap,
    List<Expense> filteredExpenseList,
    double total,
    ExpenseProvider expenseProvider,
  ) {
    final double value = expenseProvider.getExpenseListSum(
      filteredExpenseList.where(
        (expense) => expense.categoryId == category?.id,
      ),
    );
    final int percentage = total != 0 ? (value / total * 100).round() : 0;

    final String categoryId = category?.id ?? "null";
    final String categoryName = category?.name ?? "Uncategorized";
    final Color categoryColor = category?.color ?? KCategory.defaultColor;

    categoryDisplayMap[categoryId] = (percentage, category, value.floor());

    return _CategoryPieChartSection._(
      value: value,
      selected: categoryId == selectedCategoryId,
      categoryId: categoryId,
      categoryName: categoryName,
      categoryColor: categoryColor,
    );
  }
}
