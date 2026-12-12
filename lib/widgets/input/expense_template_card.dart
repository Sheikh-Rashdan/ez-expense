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
                    return ExpenseTemplateChip(
                      label: index.toString() * 5,
                      color: Colors.pink,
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
