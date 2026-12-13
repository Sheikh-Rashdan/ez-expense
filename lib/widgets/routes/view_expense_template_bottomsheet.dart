import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/pages/expenses/create_expense_page.dart';
import 'package:ez_expense/providers/expense_template_provider.dart';
import 'package:ez_expense/widgets/input/neutral_text_field.dart';
import 'package:ez_expense/widgets/input/translucent_outlined_button.dart';
import 'package:ez_expense/widgets/layout/fade_shader_mask.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';

class ViewExpenseTemplateBottomsheet extends StatelessWidget {
  const ViewExpenseTemplateBottomsheet({super.key});

  void _onCreateTemplatesPressed(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateExpensePage(isCreatingTemplate: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseTemplateProvider>(
      builder: (context, expenseTemplateProvider, child) => BottomSheet(
        enableDrag: false,
        backgroundColor: KColors.cardLight,
        onClosing: () {},
        builder: (context) {
          return Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Expense Templates",
                  style: KTextStyles.regular22.copyWith(
                    color: KColors.grayLightText,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: KPagePaddings.columnSpacing),
                NeutralTextField(
                  labelText: "Search",
                  prefixIconData: Icons.search_rounded,
                ),
                SizedBox(height: KPagePaddings.columnSpacing),
                Text(
                  "Tap and Hold to edit a template",
                  style: KTextStyles.regular16.copyWith(
                    color: KColors.grayLightText,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: KPagePaddings.columnGroupedSpacing),
                Flexible(
                  child: FadeShaderMask(
                    ratio: 0.05,
                    child: MasonryGridView.builder(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      physics: BouncingScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      gridDelegate:
                          SliverSimpleGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                          ),
                      itemCount:
                          expenseTemplateProvider.expenseTemplateList.length,
                      itemBuilder: (context, index) {
                        final ExpenseTemplate expenseTemplate =
                            expenseTemplateProvider.expenseTemplateList[index];
                        return const PlaceHolder();
                      },
                    ),
                  ),
                ),
                SizedBox(height: KPagePaddings.columnGroupedSpacing),
                TranslucentOutlinedButton(
                  label: Text("Create Templates", style: KTextStyles.regular22),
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
    );
  }
}
