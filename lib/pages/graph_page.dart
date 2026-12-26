import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_filter_provider.dart';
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
import 'package:text_autosize/text_autosize.dart';

class GraphPage extends StatefulWidget {
  const GraphPage({super.key});

  @override
  State<GraphPage> createState() => _GraphPageState();
}

class _GraphPageState extends State<GraphPage> {
  late DateTime _filterDateStart;
  late DateTime _filterDateEnd;

  @override
  void initState() {
    super.initState();

    final DateTime now = DateTime.now();
    _filterDateStart = DateTime(now.year, now.month);
    _filterDateEnd = normalizeDateTime(now);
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
                ),
                _FilterDateCard(
                  totalAmount: totalAmount,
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
    return WhiteCard(
      child: Column(
        children: [
          AutoSizeText(
            "Total: ${formatCurrency(totalAmount)}",
            style: KTextStyles.regular28.copyWith(
              color: context.kColors.grayText,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
                ),
              ),
              Expanded(
                child: DatePickerButton(
                  selectedDate: filterDateEnd,
                  onPressed: () => onFilterDatePressed(false),
                  missingDateText: "End",
                  compact: true,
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
  });

  final List<Expense> filteredExpenseList;
  final double total;

  static const double radius = 40;
  static const double borderWidth = 5;

  @override
  State<_CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<_CategoryPieChart> {
  late final ExpenseFilterProvider _expenseFilterProvider;

  String? _selectedCategoryId;
  final Map<String, (int, Category?, int)> _categoryDisplayMap = {};

  @override
  void initState() {
    super.initState();

    _expenseFilterProvider = context.read<ExpenseFilterProvider>();
    _expenseFilterProvider.addListener(_clearSelectedCategoryId);
  }

  @override
  void dispose() {
    _expenseFilterProvider.removeListener(_clearSelectedCategoryId);
    super.dispose();
  }

  void _clearSelectedCategoryId() {
    if (!mounted) return;
    setState(() {
      _selectedCategoryId = null;
    });
  }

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

    final (
      int? selectedCategoryPercentage,
      Category? selectedCategory,
      int? selectedCategoryValue,
    ) = _categoryDisplayMap[_selectedCategoryId] ?? (null, null, null);

    final String selectedCategoryName =
        selectedCategory?.name ?? "Uncategorized";
    final IconData selectedCategoryIcon =
        selectedCategory?.iconData ?? KCategory.defaultIconData;
    final Color selectedCategoryColor =
        selectedCategory?.color ?? KCategory.defaultColor;

    final double dimensions = MediaQuery.widthOf(context) * 0.6;

    return WhiteCard(
      padding: EdgeInsets.all(16),
      child: Column(
        spacing: KPagePaddings.columnSpacing,
        children: [
          SizedBox.square(
            dimension: dimensions,
            child: Stack(
              children: [
                if (_selectedCategoryId != null)
                  Positioned.fill(
                    child: Center(
                      child: Text(
                        selectedCategoryPercentage != null
                            ? "$selectedCategoryPercentage%"
                            : "",
                        style: KTextStyles.regular40.copyWith(
                          fontSize: 48,
                          color: selectedCategoryColor,
                          shadows: [
                            BoxShadow(
                              color: KColors.shadow,
                              offset: Offset(0, 2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: Consumer<CategoryProvider>(
                    builder: (context, categoryProvider, child) {
                      return PieChart(
                        PieChartData(
                          sections: [...categoryProvider.categoryList, null]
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
                              .toList(),
                          pieTouchData: PieTouchData(
                            enabled: true,
                            touchCallback: _onPieChartPressed,
                          ),
                          startDegreeOffset: -90,
                          centerSpaceColor: selectedCategoryColor.withValues(
                            alpha: 0.25,
                          ),
                          sectionsSpace: 0,
                        ),
                      );
                    },
                  ),
                ),
                _PieChartBorder(dimensions: dimensions),
                _PieChartBorder(
                  dimensions:
                      dimensions -
                      (_CategoryPieChart.radius -
                              _CategoryPieChart.borderWidth) *
                          2,
                ),
              ],
            ),
          ),
          _SelectedCategoryChip(
            show: _selectedCategoryId != null,
            categoryIcon: selectedCategoryIcon,
            categoryName: selectedCategoryName,
            categoryColor: selectedCategoryColor,
            categoryValue: selectedCategoryValue ?? 0,
          ),
        ],
      ),
    );
  }
}

class _SelectedCategoryChip extends StatelessWidget {
  const _SelectedCategoryChip({
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    required this.categoryValue,
    required this.show,
  });

  final bool show;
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
                  "Tap a segment",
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
  const _PieChartBorder({required this.dimensions});

  final double dimensions;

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
                color: KColors.highlight,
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
         color: categoryColor.withValues(alpha: selected ? 1 : 0.9),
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
      selected: selectedCategoryId == categoryId,
      categoryId: categoryId,
      categoryName: categoryName,
      categoryColor: categoryColor,
    );
  }
}
