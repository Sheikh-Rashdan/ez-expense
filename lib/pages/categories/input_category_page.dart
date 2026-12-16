import 'dart:math';

import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_hero_tags.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_template_provider.dart';
import 'package:ez_expense/providers/settings_provider.dart';
import 'package:ez_expense/utilities/currency.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:ez_expense/widgets/display/default_animated_snackbar.dart';
import 'package:ez_expense/widgets/input/confirmation_dialog.dart';
import 'package:ez_expense/widgets/input/primary_button.dart';
import 'package:ez_expense/widgets/layout/content_column.dart';
import 'package:ez_expense/widgets/input/neutral_text_field.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:text_autosize/text_autosize.dart';

enum _PageState { create, edit }

class InputCategoryPage extends StatefulWidget {
  const InputCategoryPage({super.key, this.editingCategoryId});

  final String? editingCategoryId;

  @override
  State<InputCategoryPage> createState() => _InputCategoryPageState();
}

class _InputCategoryPageState extends State<InputCategoryPage> {
  final TextEditingController _nameController = TextEditingController();
  late FocusNode _nameFocusNode;

  bool _categorySpendingRatioSet = false;
  double _categorySpendingRatio = 0;
  int _categoryColorIndex = 0;
  int _categoryIconIndex = 0;

  bool _nameInputInvalid = false;
  double _categorySpendingErrorAnimationTarget = 0;

  late final _PageState _pageState;

  @override
  void initState() {
    super.initState();
    _nameFocusNode = FocusNode();

    _setPageState();
    _setFieldsForPageState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _setPageState() {
    if (widget.editingCategoryId != null) {
      _pageState = _PageState.edit;
    } else {
      _pageState = _PageState.create;
    }
  }

  void _setFieldsForPageState() {
    if (_pageState != _PageState.edit) return;

    final Category? category = context.read<CategoryProvider>().getCategoryById(
      widget.editingCategoryId!,
    );

    if (category == null) return;

    setState(() {
      _nameController.text = category.name;
      _categorySpendingRatioSet = category.spendingRatio != null;
      _categorySpendingRatio = category.spendingRatio ?? 0;
      _categoryColorIndex = category.colorIndex;
      _categoryIconIndex = category.iconIndex;
    });
  }

  void _onCreateCategoryPressed() {
    final String categoryName = _nameController.text.trim();
    final int colorIndex = _categoryColorIndex;
    final int iconIndex = _categoryIconIndex;
    final bool spendingRatioSet = _categorySpendingRatioSet;
    final double? spendingRatio = _categorySpendingRatioSet
        ? _categorySpendingRatio
        : null;

    if (<bool>[
      _verifyNameInput(categoryName),
      if (spendingRatioSet) _verifyCategorySpendingRatio(spendingRatio ?? 0),
    ].any((x) => x)) {
      return;
    }

    final String categoryId = context.read<CategoryProvider>().addCategory(
      name: categoryName,
      colorIndex: colorIndex,
      iconIndex: iconIndex,
      spendingRatio: spendingRatio,
    );

    Navigator.of(context).pop<String>(categoryId);

    DefaultAnimatedSnackbar(
      text: "Category Created",
      iconData: Icons.check_rounded,
      backgroundColor: KColors.purpleSecondary2,
    ).show(context);
  }

  void _onEditCategoryPressed() {
    final String categoryName = _nameController.text.trim();
    final int colorIndex = _categoryColorIndex;
    final int iconIndex = _categoryIconIndex;
    final bool spendingRatioSet = _categorySpendingRatioSet;
    final double? spendingRatio = _categorySpendingRatioSet
        ? _categorySpendingRatio
        : null;

    if (<bool>[
      _verifyNameInput(categoryName),
      if (spendingRatioSet) _verifyCategorySpendingRatio(spendingRatio ?? 0),
    ].any((x) => x)) {
      return;
    }

    context.read<CategoryProvider>().editCategoryById(
      widget.editingCategoryId!,
      name: categoryName,
      spendingRatioSet: spendingRatioSet,
      spendingRatio: spendingRatio,
      colorIndex: colorIndex,
      iconIndex: iconIndex,
    );

    Navigator.of(context).pop();

    DefaultAnimatedSnackbar(
      text: "Category Edited",
      iconData: Icons.check_rounded,
      backgroundColor: KColors.purpleSecondary2,
    ).show(context);
  }

  void _onDeleteCategoryPressed() {
    final ExpenseTemplateProvider expenseTemplateProvider = context
        .read<ExpenseTemplateProvider>();
    final CategoryProvider categoryProvider = context.read<CategoryProvider>();

    final bool expenseTemplatesDependent = expenseTemplateProvider
        .getExpenseTemplatesDependentOnCategory(widget.editingCategoryId!);

    showDialog(
      context: context,
      builder: (context) => ConfirmationDialog(
        contentText:
            "Delete category?${expenseTemplatesDependent ? "\nThis will modify your existing templates." : ""}",
        onConfirm: () {
          categoryProvider.deleteCategoryById(widget.editingCategoryId!);
          if (expenseTemplatesDependent) {
            expenseTemplateProvider.removeCategoryFromExpenseTemplates(
              categoryId: widget.editingCategoryId!,
            );
          }

          Navigator.of(context).pop();

          DefaultAnimatedSnackbar(
            text: "Category Deleted",
            iconData: Icons.check_rounded,
            backgroundColor: KColors.redPrimary2,
          ).show(context);
        },
      ),
    );
  }

  void _onCategorySpendingRatioCheckboxClick(bool? value) {
    _categorySpendingRatioSet = value ?? false;
    _verifyCategorySpendingRatio(_categorySpendingRatio);
  }

  bool _verifyCategorySpendingRatio(double value) {
    final double maxSpendingRatio = context
        .read<CategoryProvider>()
        .getMaxSpendingRatioExcluding(id: widget.editingCategoryId);
    final bool inputInvalid = value == 0;

    setState(() {
      _categorySpendingRatio = min(maxSpendingRatio, value);
      if (inputInvalid) _categorySpendingErrorAnimationTarget = 1;
    });

    return inputInvalid;
  }

  void _resetCategorySpendingErrorAnimation() {
    setState(() {
      _categorySpendingErrorAnimationTarget = 0;
    });
  }

  void _onCategoryColorGridPressed(int index) {
    setState(() {
      _categoryColorIndex = index;
    });
  }

  void _onCategoryIconGridPressed(int index) {
    setState(() {
      _categoryIconIndex = index;
    });
  }

  bool _verifyNameInput(String categoryName) {
    final bool inputInvalid = categoryName.isEmpty;

    setState(() {
      _nameInputInvalid = inputInvalid;
      if (inputInvalid) _nameFocusNode.requestFocus();
    });

    return inputInvalid;
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = _pageState == _PageState.edit;

    String appBarText;
    String primaryButtonText;
    String? secondaryButtonText;
    IconData primaryButtonIconData;
    IconData? secondaryButtonIconData;
    final VoidCallback primaryFunction;
    final VoidCallback? secondaryFunction;

    switch (_pageState) {
      case _PageState.create:
        appBarText = "Create Category";
        primaryButtonText = "Create Category";
        secondaryButtonText = null;
        primaryButtonIconData = Icons.add_circle_rounded;
        secondaryButtonIconData = null;
        primaryFunction = _onCreateCategoryPressed;
        secondaryFunction = null;
        break;
      case _PageState.edit:
        appBarText = "Edit Category";
        primaryButtonText = "Edit Category";
        secondaryButtonText = "Delete Category";
        primaryButtonIconData = Icons.edit_rounded;
        secondaryButtonIconData = Icons.delete_forever_rounded;
        primaryFunction = _onEditCategoryPressed;
        secondaryFunction = _onDeleteCategoryPressed;
        break;
    }

    final CategoryProvider categoryProvider = context.read<CategoryProvider>();
    final SettingsProvider settingsProvider = context.read<SettingsProvider>();

    final double maxSpendingRatio = categoryProvider
        .getMaxSpendingRatioExcluding(id: widget.editingCategoryId);
    final int? monthlyGoal = settingsProvider.monthlyGoal;
    final disableCategorySpendingCard =
        !settingsProvider.monthlyGoalSet || maxSpendingRatio <= 0;

    return Scaffold(
      appBar: AppBar(title: Text(appBarText)),
      body: Padding(
        padding: EdgeInsetsGeometry.symmetric(
          horizontal: KPagePaddings.horizontalMargin,
          vertical: KPagePaddings.columnSpacing,
        ),
        child: ContentColumn(
          children: [
            WhiteCard(
              child: Column(
                spacing: KPagePaddings.columnGroupedSpacing,
                children: [
                  NeutralTextField(
                    labelText: "Category Name",
                    controller: _nameController,
                    focusNode: _nameFocusNode,
                    onChanged: _verifyNameInput,
                    errorText: _nameInputInvalid
                        ? "Category name must be filled"
                        : null,
                  ),
                  if (!disableCategorySpendingCard)
                    _CategorySpendingCard(
                      editingCategoryId: widget.editingCategoryId,
                      monthlyGoal: monthlyGoal!,
                      categorySpendingRatioSet: _categorySpendingRatioSet,
                      categorySpendingRatio: _categorySpendingRatio,
                      onCategorySpendingRatioCheckboxClick:
                          _onCategorySpendingRatioCheckboxClick,
                      onCategorySpendingRatioSliderChange:
                          _verifyCategorySpendingRatio,
                      shakeTarget: _categorySpendingErrorAnimationTarget,
                      resetAnimation: _resetCategorySpendingErrorAnimation,
                    ),
                ],
              ),
            ),
            _LabelledWhiteCard(
              labelString: "Color",
              itemCount: KCategory.colors.length,
              selectedIndex: _categoryColorIndex,
              checkWhenSelected: true,
              onPressed: _onCategoryColorGridPressed,
            ),
            _LabelledWhiteCard(
              labelString: "Icon",
              itemCount: KCategory.icons.length,
              selectedIndex: _categoryIconIndex,
              checkWhenSelected: false,
              activeColor: KCategory.colors[_categoryColorIndex],
              onPressed: _onCategoryIconGridPressed,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KPagePaddings.columnGroupedSpacing,
              children: [
                Hero(
                  tag: KHeroTags.primaryCreateEditButton,
                  child: PrimaryButton(
                    label: Text(
                      primaryButtonText,
                      style: KTextStyles.regular22,
                    ),
                    icon: Icon(
                      primaryButtonIconData,
                      size: KTextStyles.regular22.fontSize,
                    ),
                    onPressed: primaryFunction,
                    color: KColors.purpleSecondary2,
                  ),
                ),
                if (isEditing)
                  PrimaryButton(
                    label: Text(
                      secondaryButtonText!,
                      style: KTextStyles.regular22,
                    ),
                    icon: Icon(
                      secondaryButtonIconData,
                      size: KTextStyles.regular22.fontSize,
                    ),
                    onPressed: secondaryFunction,
                    color: KColors.redPrimary2,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategorySpendingCard extends StatelessWidget {
  const _CategorySpendingCard({
    required this.editingCategoryId,
    required this.monthlyGoal,
    required this.categorySpendingRatioSet,
    required this.categorySpendingRatio,
    required this.onCategorySpendingRatioCheckboxClick,
    required this.onCategorySpendingRatioSliderChange,
    required this.shakeTarget,
    required this.resetAnimation,
  });

  final String? editingCategoryId;
  final int monthlyGoal;
  final bool categorySpendingRatioSet;
  final double categorySpendingRatio;
  final ValueChanged<bool?> onCategorySpendingRatioCheckboxClick;
  final ValueChanged<double> onCategorySpendingRatioSliderChange;
  final double shakeTarget;
  final VoidCallback resetAnimation;

  @override
  Widget build(BuildContext context) {
    final bool categorySpendingRatioInputInvalid =
        categorySpendingRatioSet && categorySpendingRatio == 0;

    final Color primaryColor = categorySpendingRatioInputInvalid
        ? KColors.redPrimary2
        : KColors.orangePrimary2;
    final Color primaryColorDark = categorySpendingRatioInputInvalid
        ? KColors.redPrimary3
        : KColors.orangePrimary3;
    final Color primaryColorLight = categorySpendingRatioInputInvalid
        ? KColors.redPrimary1
        : KColors.orangePrimary1;

    return AnimatedContainer(
          duration: 150.ms,
          curve: Curves.easeOut,
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: primaryColor,
            boxShadow: const [
              BoxShadow(
                blurRadius: 8,
                offset: Offset(0, 2),
                color: KColors.shadow,
              ),
            ],
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => onCategorySpendingRatioCheckboxClick(
                  categorySpendingRatioSet,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Checkbox(
                      value: categorySpendingRatioSet,
                      onChanged: onCategorySpendingRatioCheckboxClick,
                      activeColor: primaryColorLight,
                      visualDensity: VisualDensity.compact,
                    ),
                    Text(
                      "Set Category Spending Ratio",
                      style: KTextStyles.regular16,
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 1,
                    child: AutoSizeText(
                      formatCurrency(categorySpendingRatio * (monthlyGoal)),
                      style: KTextStyles.regular22.copyWith(
                        color: categorySpendingRatioSet
                            ? KColors.whiteText
                            : primaryColorDark,
                      ),
                      maxLines: 1,
                      minFontSize: KTextStyles.regular12.fontSize ?? 12,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: SliderTheme(
                      data: Theme.of(context).sliderTheme.copyWith(
                        thumbShape: categorySpendingRatioSet
                            ? null
                            : SliderComponentShape.noThumb,
                        showValueIndicator: ShowValueIndicator.onDrag,
                        activeTrackColor: primaryColorLight,
                        valueIndicatorColor: primaryColorDark,
                      ),
                      child: Slider(
                        value: categorySpendingRatioSet
                            ? categorySpendingRatio
                            : 0,
                        label: "  ${(categorySpendingRatio * 100).toInt()}%  ",
                        onChanged: categorySpendingRatioSet
                            ? onCategorySpendingRatioSliderChange
                            : null,
                        thumbColor: KColors.whiteText,
                        inactiveColor: primaryColorDark,
                        padding: EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 10,
                        ),
                        divisions: 100,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        )
        .animate(target: shakeTarget, onComplete: (_) => resetAnimation())
        .shakeX(duration: 50.ms, curve: Curves.easeInOut, hz: 10, amount: 5);
  }
}

class _LabelledWhiteCard extends StatefulWidget {
  const _LabelledWhiteCard({
    required this.labelString,
    required this.itemCount,
    required this.selectedIndex,
    required this.onPressed,
    this.activeColor,
    required this.checkWhenSelected,
  });

  final String labelString;
  final int itemCount;
  final int selectedIndex;
  final bool checkWhenSelected;
  final ValueChanged<int> onPressed;
  final Color? activeColor;

  @override
  State<_LabelledWhiteCard> createState() => _LabelledWhiteCardState();
}

class _LabelledWhiteCardState extends State<_LabelledWhiteCard> {
  int _pageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final int gridCount = 10;
    final int outerItemCount = (widget.itemCount / gridCount).ceil();
    final bool perfectFit = widget.itemCount % gridCount == 0;

    return Stack(
      children: [
        Padding(
          padding: EdgeInsetsGeometry.only(top: 14),
          child: WhiteCard(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height / 6.42,
                  child: PageView.builder(
                    scrollBehavior: CupertinoScrollBehavior(),
                    itemCount: outerItemCount,
                    itemBuilder: (context, outerIndex) => Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                      child: GridView.builder(
                        padding: EdgeInsets.zero,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                        ),
                        itemCount: perfectFit
                            ? gridCount
                            : outerIndex == outerItemCount - 1
                            ? widget.itemCount % gridCount
                            : gridCount,
                        itemBuilder: (context, innerIndex) {
                          int currentIndex =
                              outerIndex * gridCount + innerIndex;
                          bool selected = currentIndex == widget.selectedIndex;
                          return GestureDetector(
                            onTap: () => widget.onPressed(currentIndex),
                            child: AnimatedContainer(
                              duration: 300.ms,
                              curve: Curves.easeOut,
                              margin: EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                border: selected
                                    ? Border.all(
                                        color: KColors.highlight,
                                        width: 3.5,
                                      )
                                    : null,
                                color: widget.activeColor != null
                                    ? selected
                                          ? widget.activeColor
                                          : context.kColors.gray
                                    : KCategory.colors[currentIndex],
                              ),
                              child: widget.checkWhenSelected
                                  ? selected
                                        ? Icon(
                                            Icons.check_rounded,
                                            size:
                                                KTextStyles.regular36.fontSize,
                                            color: KColors.whiteText,
                                          ).animate().fadeIn(
                                            duration: 300.ms,
                                            curve: Curves.easeOut,
                                          )
                                        : null
                                  : Icon(
                                      KCategory.icons[currentIndex],
                                      size: KTextStyles.regular36.fontSize,
                                      color: selected
                                          ? KColors.whiteText
                                          : context.kColors.grayText,
                                    ),
                            ),
                          );
                        },
                        physics: NeverScrollableScrollPhysics(),
                        scrollDirection: Axis.horizontal,
                      ),
                    ),
                    onPageChanged: (index) => setState(() {
                      _pageIndex = index;
                    }),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    outerItemCount,
                    (index) => AnimatedContainer(
                      duration: 150.ms,
                      curve: Curves.easeOut,
                      padding: EdgeInsets.all(3),
                      margin: EdgeInsets.only(top: 3, left: 2, right: 2),
                      decoration: ShapeDecoration(
                        shape: CircleBorder(),
                        color: index == _pageIndex
                            ? context.kColors.grayText
                            : context.kColors.gray,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16),
          padding: EdgeInsets.symmetric(horizontal: 24),
          decoration: ShapeDecoration(
            color: KColors.greenPrimary2,
            shape: StadiumBorder(),
            shadows: const [
              BoxShadow(
                blurRadius: 8,
                offset: Offset(0, 2),
                color: KColors.shadow,
              ),
            ],
          ),
          child: Text(widget.labelString, style: KTextStyles.regular16),
        ),
      ],
    );
  }
}
