import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/category.dart';
import 'package:material_ui/material_ui.dart';

class CategoryDropdownButton extends StatelessWidget {
  const CategoryDropdownButton({
    super.key,
    required this.categoryList,
    required this.selectedCategoryId,
    this.onChanged,
    this.filtering = false,
  });

  final Iterable<Category> categoryList;
  final String? selectedCategoryId;
  final ValueChanged<String?>? onChanged;
  final bool filtering;

  @override
  Widget build(BuildContext context) {
    return DropdownButton<String>(
      dropdownColor: context.kColors.card,
      items: [
        if (!filtering) DropdownMenuItem(value: "-", child: Text("-")),
        ...categoryList.map<DropdownMenuItem<String>>((category) {
          return DropdownMenuItem<String>(
            value: category.id,
            child: Row(
              spacing: KPagePaddings.columnGroupedSpacing,
              children: [
                Icon(category.iconData, color: category.color),
                Text(
                  category.name,
                  style: KTextStyles.regular16.copyWith(color: category.color),
                ),
              ],
            ),
          );
        }),
      ],
      selectedItemBuilder: (context) => [
        if (!filtering)
          _CategoryDisplayWidget(
            categoryName: "-",
            categoryColorIndex: 0,
            categoryIconIndex: 0,
          ),
        ...categoryList.map<Widget>(
          (category) => _CategoryDisplayWidget(
            categoryName: category.name,
            categoryColorIndex: category.colorIndex,
            categoryIconIndex: category.iconIndex,
            filtering: filtering,
          ),
        ),
      ],
      value: selectedCategoryId,
      style: KTextStyles.regular16.copyWith(color: context.kColors.grayText),
      menuMaxHeight: 400,
      isExpanded: true,
      hint: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          categoryList.isNotEmpty
              ? (filtering ? "Select" : "Category")
              : "No Categories",
          style: (filtering ? KTextStyles.regular16 : KTextStyles.regular22)
              .copyWith(color: context.kColors.grayText),
        ),
      ),
      alignment: AlignmentGeometry.center,
      underline: Container(height: 1.5, color: context.kColors.gray),
      onChanged: onChanged ?? ((_) {}),
    );
  }
}

class _CategoryDisplayWidget extends StatelessWidget {
  const _CategoryDisplayWidget({
    required this.categoryName,
    required this.categoryColorIndex,
    required this.categoryIconIndex,
    this.filtering = false,
  });

  final String categoryName;
  final int categoryColorIndex;
  final int categoryIconIndex;
  final bool filtering;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      margin: EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          Icon(
            KCategory.icons[categoryIconIndex],
            color: KCategory.colors[categoryColorIndex],
          ),
          Flexible(
            child: Text(
              categoryName,
              style: (filtering ? KTextStyles.medium16 : KTextStyles.medium22)
                  .copyWith(
                    color: KCategory.colors[categoryColorIndex],
                    overflow: TextOverflow.ellipsis,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
