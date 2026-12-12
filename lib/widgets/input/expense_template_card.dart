import 'dart:math';

import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_template_provider.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:ez_expense/widgets/input/translucent_outlined_button.dart';
import 'package:ez_expense/widgets/layout/horizontal_list_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ExpenseTemplateCard extends StatelessWidget {
  const ExpenseTemplateCard({
    super.key,
    this.navigateToPage = false,
    this.onTap,
  });

  final bool navigateToPage;
  final ValueChanged<ExpenseTemplate>? onTap;

  @override
  Widget build(BuildContext context) {
    final int maxExpenseTemplateDisplay = 10;

    return Consumer<ExpenseTemplateProvider>(
      builder: (context, expenseTemplateProvider, child) {
        return WhiteCard(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              if (expenseTemplateProvider.expenseTemplatesExist)
                HorizontalListView(
                  height: 40,
                  itemCount: min(
                    expenseTemplateProvider.expenseTemplateList.length,
                    maxExpenseTemplateDisplay,
                  ),
                  itemBuilder: (context, index) {
                    return _ExpenseTemplateChip(
                      expenseTemplate:
                          expenseTemplateProvider.expenseTemplateList[index],
                      onTap: () {},
                    );
                  },
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: TranslucentOutlinedButton(
                  label: Text(
                    "${expenseTemplateProvider.expenseTemplatesExist ? "More" : "Create"} Templates",
                    style: KTextStyles.regular22,
                  ),
                  icon: Icon(
                    Icons.dashboard_customize_rounded,
                    size: KTextStyles.regular22.fontSize,
                  ),
                  onPressed: () {},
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
  const _ExpenseTemplateChip({required this.expenseTemplate, this.onTap});

  final ExpenseTemplate expenseTemplate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final CategoryProvider categoryProvider = context.read<CategoryProvider>();
    final String? categoryId = expenseTemplate.expenseUpdate.categoryId.value;
    final Color categoryColor = categoryId != null
        ? categoryProvider.getCategoryById(categoryId)?.color ??
              KCategory.defaultColor
        : KCategory.defaultColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: ShapeDecoration(
          color: categoryColor,
          shape: StadiumBorder(
            side: BorderSide(width: 3, color: KColors.highlight),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        child: Text(expenseTemplate.name, style: KTextStyles.medium16),
      ),
    );
  }
}
