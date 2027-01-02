import 'dart:math';

import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_hero_tags.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/pages/expenses/input_expense_page.dart';
import 'package:ez_expense/pages/expenses/view_expense_page.dart';
import 'package:ez_expense/pages/settings_page.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_provider.dart';
import 'package:ez_expense/providers/settings_provider.dart';
import 'package:ez_expense/utilities/currency.dart';
import 'package:ez_expense/utilities/time.dart';
import 'package:ez_expense/utilities/update_helper.dart';
import 'package:ez_expense/widgets/container/appbar_container.dart';
import 'package:ez_expense/widgets/dialogs/update_progress_dialog.dart';
import 'package:ez_expense/widgets/display/default_animated_snackbar.dart';
import 'package:ez_expense/widgets/input/expense_template_card.dart';
import 'package:ez_expense/widgets/container/outlined_labelled_column.dart';
import 'package:ez_expense/widgets/input/primary_button.dart';
import 'package:ez_expense/widgets/graph/single_value_donut_chart.dart';
import 'package:ez_expense/widgets/layout/sliver_page_column.dart';
import 'package:ez_expense/widgets/layout/vertical_list_view.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:text_autosize/text_autosize.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DefaultAnimatedSnackbar? _updateAvailableSnackbar;

  @override
  void initState() {
    super.initState();

    _showUpdateSnackbar();
  }

  @override
  void dispose() {
    _updateAvailableSnackbar?.remove();
    _updateAvailableSnackbar = null;

    super.dispose();
  }

  void _showUpdateSnackbar() async {
    final (bool checked, String? downloadUrl) = await checkForUpdate();

    if (downloadUrl == null || !mounted) return;

    _updateAvailableSnackbar = DefaultAnimatedSnackbar(
      backgroundColor: KColors.purpleSecondary2,
      widget: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Update Available",
            style: KTextStyles.regular16.copyWith(color: KColors.whiteText),
          ),
          GestureDetector(
            onTap: () {
              _updateAvailableSnackbar?.remove();
              _updateAvailableSnackbar = null;

              showUpdateProgressDialog(context, downloadUrl);
            },
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 4, horizontal: 10),
              decoration: ShapeDecoration(
                shape: StadiumBorder(),
                color: KColors.depth,
              ),
              child: Row(
                spacing: 4,
                children: [
                  Text(
                    "Download",
                    style: KTextStyles.regular12.copyWith(
                      color: KColors.whiteText,
                    ),
                  ),
                  Icon(
                    Icons.download_rounded,
                    color: KColors.whiteText,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      stayDuration: 10.seconds,
    )..show(context);
  }

  void _onAddExpensePressed() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => InputExpensePage()));
  }

  void _onRecentExpensesArrowPressed() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => ViewExpensePage()));
  }

  void _onExpenseTemplatePressed(ExpenseTemplate expenseTemplate) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            InputExpensePage(createExpenseFromExpenseTemplate: expenseTemplate),
      ),
    );
  }

  void _onMonthlySpendingEditPressed() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SettingsPage(openMonthlyGoalDialog: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ExpenseProvider expenseProvider = context.watch<ExpenseProvider>();
    final SettingsProvider settingsProvider = context.read<SettingsProvider>();

    final bool monthlyGoalSet = settingsProvider.monthlyGoalSet;
    final int? monthlyGoal = settingsProvider.monthlyGoal;

    final int monthTotalExpenseInt = expenseProvider
        .getMonthTotalExpense()
        .floor();
    final double monthExpenseLimitPercentage = monthlyGoalSet
        ? (monthTotalExpenseInt / monthlyGoal!)
        : 0;

    final int weeklyAverageSpent = expenseProvider
        .getWeeklyAverageSpentThisMonth()
        .floor();
    final int weeklyAverageShouldSpend = monthlyGoalSet
        ? expenseProvider
              .getWeeklyAverageShouldSpendThisMonth(monthlyGoal!)
              .floor()
        : 0;
    final int weeklyAverageCanSpend = monthlyGoalSet
        ? expenseProvider
              .getWeeklyAverageCanSpendThisMonth(monthlyGoal!)
              .floor()
        : 0;

    final bool onTrack =
        !monthlyGoalSet || weeklyAverageSpent <= weeklyAverageShouldSpend;
    final bool overSpending = monthExpenseLimitPercentage >= 1;

    final Color primaryColor;
    final Color primaryColorLight;
    final List<Color> primaryGradient;

    if (onTrack) {
      primaryColor = KColors.greenPrimary2;
      primaryColorLight = KColors.greenPrimary1;
      primaryGradient = KColors.greenGradientList;
    } else if (!overSpending) {
      primaryColor = KColors.orangePrimary2;
      primaryColorLight = KColors.orangePrimary1;
      primaryGradient = KColors.orangeGradientList;
    } else {
      primaryColor = KColors.redPrimary2;
      primaryColorLight = KColors.redPrimary1;
      primaryGradient = KColors.redGradientList;
    }

    return SliverPageColumn(
      title: "EzExpense",
      showHamburgerMenu: true,
      color: primaryColorLight,
      children: [
        AppbarContainer(
          colors: primaryGradient,
          child: _HomePageAppbar(
            monthlyGoalSet: monthlyGoalSet,
            monthlyGoal: monthlyGoal,
            monthTotalExpenseInt: monthTotalExpenseInt,
            monthExpenseLimitPercentage: monthExpenseLimitPercentage,
            weeklyAverageSpent: weeklyAverageSpent,
            weeklyAverageCanSpend: weeklyAverageCanSpend,
            onTrack: onTrack,
            onMonthlySpendingEditPressed: _onMonthlySpendingEditPressed,
          ),
        ),
        SizedBox(height: KPagePaddings.columnSpacing),
        Padding(
          padding: const EdgeInsetsGeometry.symmetric(
            horizontal: KPagePaddings.horizontalMargin,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KPagePaddings.columnSpacing,
            children: [
              Hero(
                tag: KHeroTags.primaryCreateEditButton,
                child: PrimaryButton(
                  label: Text("Add Expense", style: KTextStyles.regular22),
                  icon: Icon(
                    Icons.add_circle_rounded,
                    size: KTextStyles.regular22.fontSize,
                  ),
                  color: primaryColor,
                  onPressed: _onAddExpensePressed,
                ),
              ),
              ExpenseTemplateCard(
                onTapTemplate: (expenseTemplate) =>
                    _onExpenseTemplatePressed(expenseTemplate),
                uniqueTag: "home_page",
              ),
              _WeekStatisticsCard(),
              Consumer<ExpenseProvider>(
                builder: (context, expenseProvider, child) {
                  final List<Expense> recentExpenseList = expenseProvider
                      .expenseList
                      .take(10)
                      .toList();

                  return OutlinedLabelledColumn(
                    label: "Recent Expenses",
                    iconData: Icons.history_rounded,
                    color: primaryColor,
                    onTap: _onRecentExpensesArrowPressed,
                    children: [
                      Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: context.kColors.card.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(10),
                          ),
                        ),
                        child: recentExpenseList.isNotEmpty
                            ? VerticalListView(
                                height: 280,
                                shrinkWrap: true,
                                itemCount: recentExpenseList.length,
                                itemBuilder: (context, index) {
                                  return _RecentExpenseCard(
                                    expense: recentExpenseList[index],
                                  );
                                },
                                separatorBuilder: (context, index) => Divider(
                                  thickness: 1.5,
                                  color: context.kColors.grayText,
                                  indent: 20,
                                  endIndent: 20,
                                ),
                              )
                            : Padding(
                                padding: EdgeInsetsGeometry.all(10),
                                child: Text(
                                  "Add an expense to see it here",
                                  style: KTextStyles.regular16.copyWith(
                                    color: context.kColors.grayText,
                                  ),
                                ),
                              ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        SizedBox(height: KPagePaddings.columnSpacing * 2),
      ],
    );
  }
}

class _WeekStatisticsCard extends StatelessWidget {
  const _WeekStatisticsCard();

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, expenseProvider, child) {
        final List<double> weekExpenseAmounts = expenseProvider
            .getWeekExpenseAmounts();
        final double weekExpenseAmountSum = weekExpenseAmounts.fold(
          0,
          (previousValue, element) => previousValue + element,
        );

        return WhiteCard(
          borderRadius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          child: Row(
            spacing: 20,
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: KColors.purpleSecondary2,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AutoSizeText(
                        "Last 7 Days",
                        style: KTextStyles.regular16,
                        maxLines: 1,
                      ),
                      AutoSizeText(
                        formatCurrency(weekExpenseAmountSum),
                        style: KTextStyles.medium28,
                        maxLines: 1,
                        minFontSize: KTextStyles.regular12.fontSize ?? 12,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 5,
                child: _WeekBarChart(weekExpenseAmounts: weekExpenseAmounts),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RecentExpenseCard extends StatelessWidget {
  const _RecentExpenseCard({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    context.watch<CategoryProvider>();

    final ExpenseProvider expenseProvider = context.read<ExpenseProvider>();

    final Category? category = expenseProvider.getExpenseCategory(expense);

    final String categoryName = category?.name ?? KCategory.defaultName;
    final Color categoryColor = category?.color ?? KCategory.defaultColor;
    final IconData categoryIconData =
        category?.iconData ?? KCategory.defaultIconData;

    return TooltipVisibility(
      visible: expense.description != null,
      child: Tooltip(
        richMessage: WidgetSpan(
          child: Text(
            expense.description ?? "",
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        showDuration: 5.seconds,
        verticalOffset: 10,
        preferBelow: false,
        triggerMode: TooltipTriggerMode.tap,
        child: SizedBox(
          height: 50,
          child: ListTile(
            textColor: context.kColors.grayText,
            title: AutoSizeText.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: "$categoryName  ",
                    style: KTextStyles.regular22.copyWith(color: categoryColor),
                  ),
                  TextSpan(
                    text: DateFormat("dd MMM").format(expense.createdAt),
                    style: KTextStyles.regular12,
                  ),
                ],
              ),
              maxLines: 1,
              minFontSize: KTextStyles.regular10.fontSize ?? 10,
              overflow: TextOverflow.ellipsis,
            ),
            leading: Icon(
              categoryIconData,
              size: KTextStyles.regular28.fontSize,
              color: categoryColor,
            ),
            trailing: Text(
              formatCurrency(expense.amount),
              style: KTextStyles.regular22,
            ),
          ),
        ),
      ),
    );
  }
}

class _WeekBarChart extends StatefulWidget {
  const _WeekBarChart({required this.weekExpenseAmounts});

  final List<double> weekExpenseAmounts;

  @override
  State<_WeekBarChart> createState() => _WeekBarChartState();
}

class _WeekBarChartState extends State<_WeekBarChart> {
  int? selectedGroup;

  void _touchCallback(FlTouchEvent event, BarTouchResponse? response) {
    if (event is FlTapDownEvent && response?.spot != null) {
      setState(() {
        final index = response!.spot!.touchedBarGroupIndex;
        selectedGroup = selectedGroup == index ? null : index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double maxAmount = widget.weekExpenseAmounts.fold<double>(
      0,
      (previousValue, element) =>
          previousValue > element ? previousValue : element,
    );
    final double maxY = maxAmount * 1.2;

    return SizedBox(
      height: 80,
      child: BarChart(
        BarChartData(
          maxY: maxY != 0 ? maxY : 1,
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: KTextStyles.regular12.fontSize ?? 12,
                getTitlesWidget: (index, meta) => Text(
                  getLast7DaysAbbreviations()[index.floor()],
                  style: KTextStyles.bold10.copyWith(
                    color: widget.weekExpenseAmounts[index.floor()] == maxAmount
                        ? KColors.purpleSecondary2
                        : context.kColors.grayText,
                  ),
                ),
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          alignment: BarChartAlignment.spaceBetween,
          barTouchData: BarTouchData(
            handleBuiltInTouches: false,
            touchCallback: _touchCallback,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (group) =>
                  KColors.yellowSecondary2.withValues(alpha: 0.75),
              getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                  BarTooltipItem(
                    formatCurrency(rod.toY),
                    KTextStyles.regular12,
                  ),
              tooltipPadding: const EdgeInsets.only(left: 4, right: 4, top: 2),
            ),
          ),
          barGroups: widget.weekExpenseAmounts.asMap().entries.map((entry) {
            final int index = entry.key;
            final double value = entry.value;
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: value,
                  color: KColors.purpleSecondary2,
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    color: context.kColors.gray,
                    toY: maxY != 0 ? maxY : 1,
                  ),
                  width: 10,
                ),
              ],
              showingTooltipIndicators: selectedGroup == index ? [0] : [1],
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _HomePageAppbar extends StatelessWidget {
  const _HomePageAppbar({
    required this.monthlyGoalSet,
    required this.monthlyGoal,
    required this.monthTotalExpenseInt,
    required this.monthExpenseLimitPercentage,
    required this.weeklyAverageSpent,
    required this.weeklyAverageCanSpend,
    required this.onTrack,
    required this.onMonthlySpendingEditPressed,
  });

  final bool monthlyGoalSet;
  final int? monthlyGoal;
  final int monthTotalExpenseInt;
  final double monthExpenseLimitPercentage;
  final int weeklyAverageSpent;
  final int weeklyAverageCanSpend;
  final bool onTrack;
  final VoidCallback onMonthlySpendingEditPressed;

  @override
  Widget build(BuildContext context) {
    TextSpan titleSecondTextSpan;
    String subtitleFirstText;
    num subtitleAmount;
    String subtitleSecondText;

    bool overSpending = monthExpenseLimitPercentage >= 1;

    if (monthlyGoalSet) {
      titleSecondTextSpan = TextSpan(
        text: "/${formatCurrencyNoSymbol(monthlyGoal!)}",
      );

      if (overSpending) {
        subtitleFirstText = "You've spent ";
        subtitleAmount = monthTotalExpenseInt - monthlyGoal!;
        subtitleSecondText =
            " more than your monthly budget. Limit further expenses.";
      } else if (!onTrack) {
        subtitleFirstText =
            "You're predicted to exceed your budget. Spend less than ";
        subtitleAmount = weeklyAverageCanSpend;
        subtitleSecondText = " each week.";
      } else {
        subtitleFirstText = "You can spend up to ";
        subtitleAmount = min(
          weeklyAverageCanSpend,
          (monthlyGoal! - monthTotalExpenseInt),
        );
        subtitleSecondText = " each week to stay within your monthly budget.";
      }
    } else {
      titleSecondTextSpan = TextSpan(
        text: "  spent in ${DateFormat("MMM").format(DateTime.now())}",
        style: KTextStyles.medium22,
      );
      subtitleFirstText = "Currently spending ";
      subtitleAmount = weeklyAverageSpent;
      subtitleSecondText = " each week.\nAdd monthly budget?";
    }

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AutoSizeText.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "₹ ${formatCurrencyNoSymbol(monthTotalExpenseInt)}",
                    ),
                    titleSecondTextSpan,
                  ],
                ),
                style: KTextStyles.medium36,
                maxLines: 1,
                minFontSize: KTextStyles.regular22.fontSize ?? 22,
                overflow: TextOverflow.ellipsis,
              ),
              Text.rich(
                TextSpan(
                  style: KTextStyles.light12,
                  children: monthExpenseLimitPercentage != 1
                      ? [
                          TextSpan(text: subtitleFirstText),
                          TextSpan(
                            text: formatCurrency(subtitleAmount.floor()),
                            style: KTextStyles.bold12,
                          ),
                          TextSpan(text: subtitleSecondText),
                        ]
                      : [
                          TextSpan(
                            text:
                                "You've exhausted your monthly budget. Limit further expenses.",
                          ),
                        ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 16),
        SizedBox(
          height: 80,
          width: 80,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SingleValueDonutChart(
                fraction: min(monthExpenseLimitPercentage, 1),
              ),
              monthlyGoalSet
                  ? Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.all(14),
                        child: Center(
                          child: AutoSizeText(
                            "${(monthExpenseLimitPercentage * 100).floor()}%",
                            style: KTextStyles.medium22,
                            maxLines: 1,
                            minFontSize: KTextStyles.regular12.fontSize ?? 12,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    )
                  : GestureDetector(
                      onTap: onMonthlySpendingEditPressed,
                      child: Center(
                        child: Icon(
                          Icons.edit_rounded,
                          color: KColors.whiteText,
                          size: KTextStyles.regular28.fontSize,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ],
    );
  }
}
