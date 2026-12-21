import 'package:animated_to/animated_to.dart';
import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/pages/expenses/input_expense_page.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_template_provider.dart';
import 'package:ez_expense/utilities/currency.dart';
import 'package:ez_expense/widgets/display/default_hero_here.dart';
import 'package:ez_expense/widgets/input/neutral_text_field.dart';
import 'package:ez_expense/widgets/input/translucent_outlined_button.dart';
import 'package:ez_expense/widgets/layout/fade_shader_mask.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';

class ViewExpenseTemplateBottomsheet extends StatelessWidget {
  const ViewExpenseTemplateBottomsheet({super.key, this.onTapTemplate});

  final ValueChanged<ExpenseTemplate>? onTapTemplate;

  void _onCreateTemplatesPressed(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => InputExpensePage(isCreatingTemplate: true),
      ),
    );
  }

  void _onHoldTemplate(BuildContext context, String expenseTemplateId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            InputExpensePage(editingTemplateId: expenseTemplateId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseTemplateProvider>(
      builder: (context, expenseTemplateProvider, child) => AnimatedToBoundary(
        child: BottomSheet(
          enableDrag: false,
          backgroundColor: context.kColors.card,
          onClosing: () {},
          builder: (context) {
            Iterable<ExpenseTemplate> filteredExpenseTemplateList =
                expenseTemplateProvider.filteredExpenseTemplateList;

            return Padding(
              padding: EdgeInsetsGeometry.symmetric(
                horizontal: 24,
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Expense Templates",
                    style: KTextStyles.regular22.copyWith(
                      color: context.kColors.grayText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: KPagePaddings.columnSpacing),
                  NeutralTextField(
                    labelText: "Search",
                    prefixIconData: Icons.search_rounded,
                    controller: expenseTemplateProvider.searchController,
                  ),
                  SizedBox(height: KPagePaddings.columnSpacing),
                  Text(
                    filteredExpenseTemplateList.isNotEmpty
                        ? "Tap and Hold to edit a template"
                        : "No templates match your search",
                    style: KTextStyles.regular16.copyWith(
                      color: context.kColors.grayText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: KPagePaddings.columnGroupedSpacing),
                  Flexible(
                    child: FadeShaderMask(
                      ratio: 0.05,
                      child: ClippedHeroHereSwitcher(
                        child: AlignedGridView.count(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          physics: BouncingScrollPhysics(),
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          crossAxisCount: 3,
                          itemCount: filteredExpenseTemplateList.length,
                          itemBuilder: (context, index) {
                            final ExpenseTemplate expenseTemplate =
                                filteredExpenseTemplateList.elementAt(index);
                            return _ExpenseTemplateCard(
                              expenseTemplate: expenseTemplate,
                              onTapTemplate: onTapTemplate,
                              onHoldTemplate: _onHoldTemplate,
                              index: index,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: KPagePaddings.columnGroupedSpacing),
                  TranslucentOutlinedButton(
                    label: Text(
                      "Create Templates",
                      style: KTextStyles.regular22,
                    ),
                    icon: Icon(
                      Icons.dashboard_customize_rounded,
                      size: KTextStyles.regular22.fontSize,
                    ),
                    onPressed: () => _onCreateTemplatesPressed(context),
                  ),
                  SizedBox(height: KPagePaddings.columnGroupedSpacing),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ExpenseTemplateCard extends StatelessWidget {
  const _ExpenseTemplateCard({
    required this.expenseTemplate,
    this.onTapTemplate,
    this.onHoldTemplate,
    required this.index,
  });

  final ExpenseTemplate expenseTemplate;
  final ValueChanged<ExpenseTemplate>? onTapTemplate;
  final Function(BuildContext, String)? onHoldTemplate;
  final int index;

  void _closeSheetAndRunMethod(BuildContext context, Function method) {
    Navigator.of(context).pop();
    method();
  }

  @override
  Widget build(BuildContext context) {
    final String? categoryId = expenseTemplate.expenseUpdate.categoryId.value;
    final double? amount = expenseTemplate.expenseUpdate.amount.value;

    final Color categoryColor = categoryId != null
        ? context.read<CategoryProvider>().getCategoryById(categoryId)?.color ??
              KCategory.defaultColor
        : KCategory.defaultColor;

    return GestureDetector(
      onTap: () => _closeSheetAndRunMethod(
        context,
        () => onTapTemplate?.call(expenseTemplate),
      ),
      onLongPress: () => _closeSheetAndRunMethod(
        context,
        () => onHoldTemplate?.call(context, expenseTemplate.id),
      ),
      child: SpringyHeroHere(
        key: ValueKey((expenseTemplate.id, index)),
        tag: expenseTemplate.id,
        child: Container(
          padding: EdgeInsets.all(10),
          decoration: ShapeDecoration(
            color: categoryColor,
            shape: RoundedSuperellipseBorder(
              side: BorderSide(width: 3, color: KColors.highlight),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                expenseTemplate.name,
                style: KTextStyles.regular16.copyWith(height: 1.2),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              if (amount != null)
                Text(
                  formatCurrency(amount),
                  style: KTextStyles.medium12,
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
