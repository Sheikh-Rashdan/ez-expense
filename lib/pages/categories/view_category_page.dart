import 'dart:async';
import 'dart:math';

import 'package:animated_to/animated_to.dart';
import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_hero_tags.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/pages/categories/input_category_page.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_provider.dart';
import 'package:ez_expense/providers/settings_provider.dart';
import 'package:ez_expense/utilities/currency.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:ez_expense/widgets/input/neutral_text_field.dart';
import 'package:ez_expense/widgets/input/primary_button.dart';
import 'package:ez_expense/widgets/layout/content_column.dart';
import 'package:ez_expense/widgets/layout/fade_shader_mask.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ViewCategoryPage extends StatefulWidget {
  const ViewCategoryPage({super.key});

  @override
  State<ViewCategoryPage> createState() => _ViewCategoryPageState();
}

class _ViewCategoryPageState extends State<ViewCategoryPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    super.dispose();
    _searchController.dispose();
  }

  void _onCreateCategoryPressed() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => InputCategoryPage()));
  }

  void _onCategoryPressed(String categoryId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => InputCategoryPage(editingCategoryId: categoryId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedToBoundary(
      child: Scaffold(
        appBar: AppBar(title: Text("Your Categories")),
        body: Padding(
          padding: EdgeInsetsGeometry.symmetric(
            horizontal: KPagePaddings.horizontalMargin,
            vertical: KPagePaddings.columnSpacing,
          ),
          child: ContentColumn(
            children: [
              Consumer2<CategoryProvider, SettingsProvider>(
                builder: (context, categoryProvider, settingsProvider, child) {
                  final double unallocatedRatio = categoryProvider
                      .getMaxSpendingRatioExcluding();

                  if (!settingsProvider.monthlyGoalSet ||
                      unallocatedRatio <= 1e-8) {
                    return SizedBox.shrink();
                  }

                  final double unallocatedAmount =
                      settingsProvider.monthlyGoal! * unallocatedRatio;

                  return Text(
                    "Unallocated monthly budget: ${formatCurrency(unallocatedAmount)} (${(unallocatedRatio * 100).floor()}%)",
                    style: KTextStyles.regular16.copyWith(
                      color: context.kColors.grayText,
                    ),
                    textAlign: TextAlign.center,
                  );
                },
              ),
              _CategoryRatioDisplay(),
              WhiteCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsetsGeometry.all(10),
                      child: Column(
                        children: [
                          NeutralTextField(
                            labelText: "Search",
                            prefixIconData: Icons.search_rounded,
                            controller: _searchController,
                          ),
                        ],
                      ),
                    ),
                    _CategoryMasonryGrid(
                      searchController: _searchController,
                      onTap: _onCategoryPressed,
                    ),
                  ],
                ),
              ),
              Hero(
                tag: KHeroTags.primaryCreateEditButton,
                child: PrimaryButton(
                  label: Text("Create Category", style: KTextStyles.regular22),
                  icon: Icon(
                    Icons.add_circle_rounded,
                    size: KTextStyles.regular22.fontSize,
                  ),
                  onPressed: _onCreateCategoryPressed,
                  color: KColors.purpleSecondary2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// MARK: currently unused
class _CategoryRatioDisplay extends StatelessWidget {
  const _CategoryRatioDisplay();

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryProvider>(
      builder: (context, categoryProvider, child) {
        final categoryList = categoryProvider.categoryListWithSpendingRatio;

        return Container(
          height: 14,
          decoration: ShapeDecoration(
            shape: StadiumBorder(
              side: BorderSide(width: 2, color: KColors.depth),
            ),
            color: KColors.depth,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) => ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: NeverScrollableScrollPhysics(),
              itemCount: categoryList.length,
              itemBuilder: (context, index) {
                final Category category = categoryList.elementAt(index);

                return AnimatedContainer(
                  duration: 300.ms,
                  curve: Curves.easeOut,
                  width:
                      (constraints.maxWidth - (categoryList.length - 1) * 2) *
                      (category.spendingRatio!),
                  decoration: BoxDecoration(
                    color: category.color,
                    border: BoxBorder.symmetric(
                      horizontal: BorderSide(
                        width: 2,
                        color: KColors.highlight,
                      ),
                    ),
                    borderRadius: BorderRadius.horizontal(
                      left: index == 0
                          ? Radius.circular(constraints.maxHeight / 2)
                          : Radius.zero,
                      right: index == categoryList.length - 1
                          ? Radius.circular(constraints.maxHeight / 2)
                          : Radius.zero,
                    ),
                  ),
                );
              },
              separatorBuilder: (context, index) =>
                  Container(width: 2, color: KColors.highlight),
            ),
          ),
        );
      },
    );
  }
}

class _CategoryMasonryGrid extends StatefulWidget {
  const _CategoryMasonryGrid({
    required this.searchController,
    required this.onTap,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onTap;

  @override
  State<_CategoryMasonryGrid> createState() => _CategoryMasonryGridState();
}

class _CategoryMasonryGridState extends State<_CategoryMasonryGrid> {
  static const double edgeZone = 80;
  static const double maxSpeed = 18;

  final ScrollController _gridScrollController = ScrollController();
  final GlobalKey _gridKey = GlobalKey();

  Timer? _autoScrollTimer;
  double? _pointerY;

  @override
  void initState() {
    super.initState();
    widget.searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _gridScrollController.dispose();
    super.dispose();
  }

  void _onDragUpdate(Offset globalPosition) {
    _pointerY = globalPosition.dy;
    _autoScrollTimer ??= Timer.periodic(16.ms, (_) => _tick());
  }

  void _onDragEnd() {
    _pointerY = null;
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
  }

  void _tick() {
    final double? pointerY = _pointerY;
    final RenderBox? box =
        _gridKey.currentContext?.findRenderObject() as RenderBox?;

    if (pointerY == null || box == null || !_gridScrollController.hasClients) {
      return;
    }

    final double top = box.localToGlobal(Offset.zero).dy;
    final double bottom = top + box.size.height;

    final double distanceFromTop = pointerY - top;
    final double distanceFromBottom = bottom - pointerY;

    double speed = 0;
    if (distanceFromTop >= 0 && distanceFromTop < edgeZone) {
      speed = -maxSpeed * (1 - distanceFromTop / edgeZone);
    } else if (distanceFromBottom >= 0 && distanceFromBottom < edgeZone) {
      speed = maxSpeed * (1 - distanceFromBottom / edgeZone);
    }

    if (speed == 0) return;

    final double target = (_gridScrollController.offset + speed).clamp(
      _gridScrollController.position.minScrollExtent,
      _gridScrollController.position.maxScrollExtent,
    );
    _gridScrollController.jumpTo(target);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryProvider>(
      builder: (context, categoryProvider, child) {
        final SettingsProvider settingsProvider = context
            .read<SettingsProvider>();

        final String searchText = widget.searchController.text
            .trim()
            .toLowerCase();

        final Iterable<Category> filteredCategoryList = categoryProvider
            .getFilteredCategoryList(searchText);

        final bool monthlyGoalSet = settingsProvider.monthlyGoalSet;
        final int? monthlyGoal = settingsProvider.monthlyGoal;

        final String infoText = filteredCategoryList.isNotEmpty
            ? "Tap and Drag to reorder categories"
            : searchText.isEmpty || categoryProvider.categoryList.isEmpty
            ? "Create a category to see it here"
            : "No categories match your search";

        return Column(
          children: [
            Text(
              infoText,
              style: KTextStyles.regular16.copyWith(
                color: context.kColors.grayText,
              ),
              textAlign: TextAlign.center,
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 400),
              child: FadeShaderMask(
                ratio: 0.05,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final double itemWidth = constraints.maxWidth / 3 - 6;
                    return MasonryGridView.builder(
                      key: _gridKey,
                      controller: _gridScrollController,
                      padding: EdgeInsets.fromLTRB(10, 10, 10, 20),
                      physics: BouncingScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 6,
                      gridDelegate:
                          SliverSimpleGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                          ),
                      itemCount: filteredCategoryList.length,
                      itemBuilder: (context, index) {
                        final Category category = filteredCategoryList
                            .elementAt(index);
                        return LongPressDraggable<String>(
                          delay: 150.ms,
                          data: category.id,
                          rootOverlay: true,
                          childWhenDragging: _CategoryCard(
                            category: category,
                            grayedOut: true,
                            monthlyGoalSet: monthlyGoalSet,
                            monthlyGoal: monthlyGoal,
                          ),
                          feedback: Material(
                            type: MaterialType.transparency,
                            child: Transform.scale(
                              scale: 1.05,
                              child: _CategoryCard(
                                category: category,
                                fixWidth: itemWidth,
                                monthlyGoalSet: monthlyGoalSet,
                                monthlyGoal: monthlyGoal,
                              ),
                            ),
                          ),
                          child: DragTarget<String>(
                            onAcceptWithDetails: (details) =>
                                categoryProvider.swapCategoriesInList(
                                  details.data,
                                  category.id,
                                ),
                            builder: (context, acceptedData, rejectedData) {
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    widget.onTap(category.id);
                                  });
                                },
                                child: AnimatedTo.spring(
                                  globalKey: GlobalObjectKey(category.id),
                                  description:
                                      SpringDescription.withDampingRatio(
                                        mass: 1,
                                        stiffness: 250,
                                      ),
                                  child: _CategoryCard(
                                    category: category,
                                    highlight: acceptedData.isNotEmpty,
                                    monthlyGoalSet: monthlyGoalSet,
                                    monthlyGoal: monthlyGoal,
                                  ),
                                ),
                              );
                            },
                          ),
                          onDragUpdate: (detail) =>
                              _onDragUpdate(detail.globalPosition),
                          onDragEnd: (detail) => _onDragEnd(),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    this.fixWidth,
    this.grayedOut = false,
    this.highlight = false,
    required this.monthlyGoalSet,
    required this.monthlyGoal,
  });

  final Category category;
  final double? fixWidth;
  final bool grayedOut;
  final bool highlight;
  final bool monthlyGoalSet;
  final int? monthlyGoal;

  @override
  Widget build(BuildContext context) {
    final ExpenseProvider expenseProvider = context.read<ExpenseProvider>();
    final bool hasGoal = category.spendingRatio != null && monthlyGoalSet;

    final int spentOnCategory = expenseProvider
        .getMonthTotalExpenseForCategory(category.id)
        .floor();
    final int? categoryMonthlyLimit = hasGoal
        ? (monthlyGoal! * category.spendingRatio!).floor()
        : null;
    final double? spendingPercentage = hasGoal
        ? spentOnCategory / categoryMonthlyLimit!
        : null;
    final bool overSpending = (spendingPercentage ?? 0) >= 1;

    return AnimatedScale(
      scale: highlight ? 1.025 : 1,
      duration: 150.ms,
      curve: Curves.easeOut,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Container(
            width: fixWidth,
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: grayedOut ? context.kColors.gray : category.color,
              border: BoxBorder.all(color: KColors.highlight, width: 4),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: grayedOut ? context.kColors.gray : category.color,
                  offset: Offset(0, 4),
                ),
                BoxShadow(color: KColors.depth, offset: Offset(0, 4)),
              ],
            ),
            child: Opacity(
              opacity: grayedOut ? 0 : 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    category.iconData,
                    color: KColors.whiteText,
                    size: 50,
                    shadows: [
                      BoxShadow(color: KColors.shadow, offset: Offset(0, 3)),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    category.name,
                    style: KTextStyles.regular16.copyWith(
                      color: KColors.whiteText,
                      height: 1.2,
                      shadows: [
                        BoxShadow(color: KColors.shadow, offset: Offset(0, 1)),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                  SizedBox(height: 2),
                  Text(
                    "₹ ${formatCurrencyNoSymbol(spentOnCategory)} ${hasGoal ? "/ ${formatCurrencyNoSymbol(categoryMonthlyLimit!)}" : ""}",
                    style: KTextStyles.medium12.copyWith(
                      color: KColors.whiteText,
                      height: 1.2,
                      shadows: [
                        BoxShadow(color: KColors.shadow, offset: Offset(0, 1)),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
          if (hasGoal && !grayedOut)
            Positioned.fill(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) {
                  return SweepGradient(
                    colors: [
                      Colors.black,
                      Colors.black,
                      Colors.transparent,
                      Colors.transparent,
                    ],
                    stops: [0, spendingPercentage!, spendingPercentage, 1],
                    transform: GradientRotation(-pi / 2),
                  ).createShader(bounds);
                },
                child: Container(
                  margin: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    border: BoxBorder.all(
                      color: overSpending
                          ? KColors.whiteText
                          : KColors.whiteText.withValues(alpha: 0.5),
                      width: 4,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          if (hasGoal && !grayedOut && !overSpending)
            Positioned.fill(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) {
                  return SweepGradient(
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black,
                      Colors.black,
                    ],
                    stops: [0, spendingPercentage!, spendingPercentage, 1],
                    transform: GradientRotation(-pi / 2),
                  ).createShader(bounds);
                },
                child: Container(
                  margin: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    border: BoxBorder.all(color: KColors.depth, width: 4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
