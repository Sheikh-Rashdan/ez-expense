import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_filter_provider.dart';
import 'package:ez_expense/utilities/time.dart';
import 'package:ez_expense/widgets/input/category_dropdown_button.dart';
import 'package:ez_expense/widgets/input/date_picker_builder.dart';
import 'package:ez_expense/widgets/input/date_picker_button.dart';
import 'package:ez_expense/widgets/input/translucent_outlined_button.dart';
import 'package:ez_expense/widgets/layout/fade_shader_mask.dart';
import 'package:ez_expense/widgets/layout/horizontal_list_view.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

class ExpenseFilterBottomSheet extends StatelessWidget {
  const ExpenseFilterBottomSheet({super.key});

  void _onFilterDatePressed(BuildContext context, bool isStart) async {
    final ExpenseFilterProvider expenseFilterProvider = context
        .read<ExpenseFilterProvider>();

    DateTime? selectedDateTime = await showDatePicker(
      context: context,
      firstDate: DateTime(0),
      lastDate: normalizeDateTime(DateTime.now()),
      barrierDismissible: false,
      initialDate:
          (isStart
              ? expenseFilterProvider.filterDateStart
              : expenseFilterProvider.filterDateEnd) ??
          DateTime.now(),
      builder: (context, child) => DatePickerBuilder(child: child!),
    );

    if (selectedDateTime != null) {
      selectedDateTime = normalizeDateTime(selectedDateTime);
    }

    if (isStart) {
      expenseFilterProvider.filterDateStart = selectedDateTime;
    } else {
      expenseFilterProvider.filterDateEnd = selectedDateTime;
    }
  }

  void _onFilterClearPressed(BuildContext context) {
    context.read<ExpenseFilterProvider>().clearAllFilters();
  }

  void _onFilterCategorySelect(BuildContext context, String? categoryId) {
    context.read<ExpenseFilterProvider>().addCategoryToFilter(categoryId);
  }

  void _onFilterCategoryChipPressed(BuildContext context, String? categoryId) {
    context.read<ExpenseFilterProvider>().removeCategoryFromFilter(categoryId);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseFilterProvider>(
      builder: (context, expenseFilterProvider, child) => BottomSheet(
        enableDrag: false,
        backgroundColor: context.kColors.card,
        onClosing: () {},
        builder: (context) {
          final Iterable<Category> dropdownFilterCategories =
              [...context.read<CategoryProvider>().historicCategoryList]
                ..removeWhere(
                  (category) => expenseFilterProvider.filterCategoryIdList
                      .contains(category.id),
                );
          final bool showNullOption = expenseFilterProvider.filterCategoryIdList
              .contains(null);

          return Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _FilterTitleText(title: "Filters", center: true),
                SizedBox(height: KPagePaddings.columnSpacing),
                _FilterTitleText(title: "Date"),
                Row(
                  spacing: KPagePaddings.columnGroupedSpacing,
                  children: [
                    Expanded(
                      child: DatePickerButton(
                        selectedDate: expenseFilterProvider.filterDateStart,
                        onPressed: () => _onFilterDatePressed(context, true),
                        compact: true,
                        missingDateText: "Start",
                      ),
                    ),
                    Expanded(
                      child: DatePickerButton(
                        selectedDate: expenseFilterProvider.filterDateEnd,
                        onPressed: () => _onFilterDatePressed(context, false),
                        compact: true,
                        missingDateText: "End",
                      ),
                    ),
                  ],
                ),
                SizedBox(height: KPagePaddings.columnSpacing),
                _FilterTitleText(title: "Amount"),
                SizedBox(height: KPagePaddings.columnGroupedSpacing),
                Row(
                  spacing: KPagePaddings.columnGroupedSpacing,
                  children: [
                    Expanded(child: _FilterAmountTextField(isStart: true)),
                    Expanded(child: _FilterAmountTextField(isStart: false)),
                  ],
                ),
                SizedBox(height: KPagePaddings.columnSpacing),
                _FilterTitleText(title: "Category"),
                CategoryDropdownButton(
                  categoryList: dropdownFilterCategories,
                  selectedCategoryId: null,
                  filtering: true,
                  showNullOption: !showNullOption,
                  onChanged: (categoryId) =>
                      _onFilterCategorySelect(context, categoryId),
                ),
                FadeShaderMask(
                  axis: Axis.horizontal,
                  ratio: 0.025,
                  child: HorizontalListView(
                    height: 40,
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    itemCount:
                        expenseFilterProvider.filterCategoryIdList.length,
                    itemBuilder: (context, index) {
                      final String? categoryId = expenseFilterProvider
                          .filterCategoryIdList
                          .elementAt(index);

                      final Category? category = categoryId == null
                          ? null
                          : context.read<CategoryProvider>().getCategoryById(
                              categoryId,
                            );

                      String categoryName = category?.name ?? "Uncategorized";
                      Color categoryColor =
                          category?.color ?? KCategory.defaultColor;

                      return Chip(
                        label: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 150),
                          child: Text(
                            categoryName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        labelStyle: KTextStyles.medium12.copyWith(
                          color: KColors.whiteText,
                        ),
                        labelPadding: EdgeInsets.symmetric(horizontal: 4),
                        deleteIcon: Icon(
                          Icons.close_rounded,
                          color: KColors.whiteText,
                          size: KTextStyles.regular16.fontSize,
                        ),
                        backgroundColor: categoryColor,
                        shape: StadiumBorder(),
                        side: BorderSide.none,
                        onDeleted: () =>
                            _onFilterCategoryChipPressed(context, categoryId),
                      );
                    },
                    separatorBuilder: (context, index) => SizedBox(width: 6),
                  ),
                ),
                Spacer(),
                TranslucentOutlinedButton(
                  label: Text("Clear", style: KTextStyles.regular22),
                  icon: Icon(
                    Icons.filter_alt_off_rounded,
                    size: KTextStyles.regular22.fontSize,
                  ),
                  color: KColors.pinkSecondary2,
                  onPressed: () => _onFilterClearPressed(context),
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

class _FilterTitleText extends StatelessWidget {
  const _FilterTitleText({required this.title, this.center = false});

  final String title;
  final bool center;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: (center ? KTextStyles.regular22 : KTextStyles.regular16).copyWith(
        color: context.kColors.grayText,
      ),
      textAlign: center ? TextAlign.center : TextAlign.left,
    );
  }
}

class _FilterAmountTextField extends StatelessWidget {
  const _FilterAmountTextField({required this.isStart});

  final bool isStart;

  @override
  Widget build(BuildContext context) {
    final ExpenseFilterProvider expenseFilterProvider = context
        .read<ExpenseFilterProvider>();

    final OutlineInputBorder textFieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(width: 1.5, color: context.kColors.gray),
    );
    final OutlineInputBorder errorTextFieldBorder = textFieldBorder.copyWith(
      borderSide: BorderSide(width: 3, color: KColors.pinkSecondary2),
    );

    return TextField(
      controller: isStart
          ? expenseFilterProvider.filterAmountStartController
          : expenseFilterProvider.filterAmountEndController,
      onChanged: (value) => expenseFilterProvider.onAmountRangeUpdate(),
      textAlign: TextAlign.center,
      style: KTextStyles.medium16.copyWith(
        color: expenseFilterProvider.invalidAmountValues
            ? KColors.pinkSecondary3
            : context.kColors.grayText,
      ),
      decoration: InputDecoration(
        label: Center(child: Text("₹ ${isStart ? "Start" : "End"}")),
        labelStyle: KTextStyles.regular16.copyWith(
          color: context.kColors.grayText,
        ),
        errorText: expenseFilterProvider.invalidAmountValues
            ? "Invalid Range"
            : null,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        visualDensity: VisualDensity(vertical: VisualDensity.minimumDensity),
        enabledBorder: textFieldBorder,
        focusedBorder: textFieldBorder,
        errorBorder: errorTextFieldBorder,
        focusedErrorBorder: errorTextFieldBorder,
        errorStyle: KTextStyles.medium12.copyWith(
          color: KColors.pinkSecondary2,
        ),
      ),
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
    );
  }
}
