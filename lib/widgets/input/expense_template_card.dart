import 'dart:math';

import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/pages/expenses/input_expense_page.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_template_provider.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:ez_expense/widgets/display/default_hero_here.dart';
import 'package:ez_expense/widgets/input/translucent_outlined_button.dart';
import 'package:ez_expense/widgets/layout/horizontal_list_view.dart';
import 'package:ez_expense/widgets/routes/view_expense_template_bottomsheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ExpenseTemplateCard extends StatefulWidget {
  const ExpenseTemplateCard({
    super.key,
    this.onTapTemplate,
    required this.uniqueTag,
  });

  final ValueChanged<ExpenseTemplate>? onTapTemplate;
  final String uniqueTag;

  @override
  State<ExpenseTemplateCard> createState() => _ExpenseTemplateCardState();
}

class _ExpenseTemplateCardState extends State<ExpenseTemplateCard> {
  final Map<String, GlobalObjectKey> _keys = {};

  void _onCreateTemplatesPressed(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => InputExpensePage(isCreatingTemplate: true),
      ),
    );
  }

  void _onMoreTemplatesPressed(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) =>
          ViewExpenseTemplateBottomsheet(onTapTemplate: widget.onTapTemplate),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int maxExpenseTemplateDisplay = 10;

    return Consumer<ExpenseTemplateProvider>(
      builder: (context, expenseTemplateProvider, child) {
        final bool expenseTemplatesExist =
            expenseTemplateProvider.expenseTemplatesExist;

        return WhiteCard(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              if (expenseTemplatesExist)
                ClippedHeroHereSwitcher(
                  child: HorizontalListView(
                    height: 40,
                    itemCount: min(
                      expenseTemplateProvider.expenseTemplateList.length,
                      maxExpenseTemplateDisplay,
                    ),
                    itemBuilder: (context, index) {
                      return _ExpenseTemplateChip(
                        index: index,
                        expenseTemplate:
                            expenseTemplateProvider.expenseTemplateList[index],
                        onTapTemplate: widget.onTapTemplate,
                        globalObjectKey: _keys.putIfAbsent(
                          expenseTemplateProvider.expenseTemplateList[index].id,
                          () => GlobalObjectKey(Object()),
                        ),
                      );
                    },
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: TranslucentOutlinedButton(
                  label: Text(
                    "${expenseTemplatesExist ? "More" : "Create"} Templates",
                    style: KTextStyles.regular22,
                  ),
                  icon: Icon(
                    Icons.dashboard_customize_rounded,
                    size: KTextStyles.regular22.fontSize,
                  ),
                  onPressed: () => (expenseTemplatesExist
                      ? _onMoreTemplatesPressed
                      : _onCreateTemplatesPressed)(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ExpenseTemplateChip extends StatelessWidget {
  const _ExpenseTemplateChip({
    required this.index,
    required this.expenseTemplate,
    this.onTapTemplate,
    required this.globalObjectKey,
  });

  final int index;
  final ExpenseTemplate expenseTemplate;
  final ValueChanged<ExpenseTemplate>? onTapTemplate;
  final GlobalObjectKey globalObjectKey;

  @override
  Widget build(BuildContext context) {
    final CategoryProvider categoryProvider = context.watch<CategoryProvider>();
    final String? categoryId = expenseTemplate.expenseUpdate.categoryId.value;
    final Color categoryColor = categoryId != null
        ? categoryProvider.getCategoryById(categoryId)?.color ??
              KCategory.defaultColor
        : KCategory.defaultColor;

    return GestureDetector(
      onTap: () => onTapTemplate?.call(expenseTemplate),
      child: SpringyHeroHere(
        key: ValueKey((expenseTemplate.id, index)),
        tag: expenseTemplate.id,
        child: Container(
          decoration: ShapeDecoration(
            color: categoryColor,
            shape: StadiumBorder(
              side: BorderSide(width: 3, color: KColors.highlight),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 200),
            child: Text(
              expenseTemplate.name,
              style: KTextStyles.medium16,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
