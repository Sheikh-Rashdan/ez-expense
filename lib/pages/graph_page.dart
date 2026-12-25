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
import 'package:ez_expense/widgets/layout/content_column.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:text_autosize/text_autosize.dart';

class GraphPage extends StatelessWidget {
  const GraphPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Graphs")),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: KPagePaddings.horizontalMargin,
          vertical: KPagePaddings.columnSpacing,
        ),
        child: Consumer2<ExpenseProvider, ExpenseFilterProvider>(
          builder: (context, expenseProvider, expenseFilterProvider, child) {
            final List<Expense> filteredExpenseList = expenseProvider
                .getFilteredExpenses(expenseFilterProvider);
            final double totalAmount = expenseProvider.getExpenseListSum(
              filteredExpenseList,
            );

            return ContentColumn(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                  child: AutoSizeText(
                    "Total: ${formatCurrency(totalAmount)}",
                    style: KTextStyles.regular36.copyWith(
                      color: context.kColors.grayText,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _CategoryPieChart(
                  filteredExpenseList: filteredExpenseList,
                  total: totalAmount,
                ),
              ],
            );
          },
        ),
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

  @override
  State<_CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<_CategoryPieChart> {
  late final ExpenseFilterProvider _expenseFilterProvider;

  String? _selectedCategoryId;
  final Map<String, (int, Color)> _categoryDisplayMap = {};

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
    final touchedSection = response?.touchedSection;
    if (event is! FlTapDownEvent ||
        touchedSection == null ||
        touchedSection.props[0] == null) {
      return;
    }

    final String title = (touchedSection.props[0] as PieChartSectionData).title;

    setState(() {
      _selectedCategoryId = _selectedCategoryId != title ? title : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ExpenseProvider expenseProvider = context.read<ExpenseProvider>();

    final (int? selectedCategoryPercentage, Color? selectedCategoryColor) =
        _categoryDisplayMap[_selectedCategoryId] ?? (null, null);

    return SizedBox.square(
      dimension: MediaQuery.widthOf(context) * 0.6,
      child: Stack(
        children: [
          if (selectedCategoryColor != null)
            Positioned.fill(
              child: Container(
                margin: EdgeInsets.symmetric(
                  horizontal: MediaQuery.widthOf(context) * 0.275,
                ),
                alignment: Alignment.center,
                child: AutoSizeText(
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
                    centerSpaceColor: selectedCategoryColor?.withValues(
                      alpha: 0.25,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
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
         color: categoryColor,
         showTitle: false,
         title: categoryId,
         value: value,
         badgeWidget: selected
             ? Container(
                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
                 child: RichText(
                   text: TextSpan(
                     children: [
                       TextSpan(text: categoryName),
                       TextSpan(
                         text: "\n${formatCurrency(value)}",
                         style: KTextStyles.bold12,
                       ),
                     ],
                     style: KTextStyles.medium12.copyWith(
                       color: KColors.whiteText,
                     ),
                   ),
                   textAlign: TextAlign.center,
                 ),
               ).animate().scale(duration: 150.ms, curve: Curves.easeOut)
             : null,
         borderSide: BorderSide(width: 4, color: KColors.highlight),
         cornerRadius: 12,
         badgePositionPercentageOffset: 1.3,
       );

  factory _CategoryPieChartSection(
    Category? category,
    String? selectedCategoryId,
    Map<String, (int, Color)> categoryDisplayMap,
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

    categoryDisplayMap[categoryId] = (percentage, categoryColor);

    return _CategoryPieChartSection._(
      value: value,
      selected: selectedCategoryId == categoryId,
      categoryId: categoryId,
      categoryName: categoryName,
      categoryColor: categoryColor,
    );
  }
}
