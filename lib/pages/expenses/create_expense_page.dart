import 'package:ez_expense/constants/colors.dart';
import 'package:ez_expense/constants/hero_tags.dart';
import 'package:ez_expense/constants/page_paddings.dart';
import 'package:ez_expense/constants/text_styles.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:ez_expense/widgets/input/expense_template_card.dart';
import 'package:ez_expense/widgets/input/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CreateExpensePage extends StatefulWidget {
  const CreateExpensePage({super.key, this.isEditing = false});

  final bool isEditing;

  @override
  State<CreateExpensePage> createState() => _CreateExpensePageState();
}

class _CreateExpensePageState extends State<CreateExpensePage> {
  final TextEditingController _amountController = TextEditingController();
  String? _selectedCategoryId;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tempCategoryList = [
      "-",
      "id1",
      "id2",
      "id3",
      "id4",
      "id5",
      "id6",
      "id7",
      "id8",
      "id9",
      "id10",
      "id11",
      "id12",
      "id13",
    ];

    return Scaffold(
      appBar: AppBar(title: Text("Create Expense")),
      body: Padding(
        padding: const EdgeInsetsGeometry.symmetric(
          horizontal: KPagePaddings.horizontalMargin,
          vertical: KPagePaddings.columnSpacing,
        ),
        child: SingleChildScrollView(
          clipBehavior: Clip.none,
          physics: BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.sizeOf(context).height * 0.8,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KPagePaddings.columnSpacing,
              children: [
                if (!widget.isEditing) ExpenseTemplateCard(),
                WhiteCard(
                  child: Column(
                    spacing: 10,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: KColors.greenPrimary2,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Text("Amount", style: KTextStyles.regular28),
                            _AmountField(amountController: _amountController),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsGeometry.symmetric(
                          horizontal: 10,
                        ),
                        child: _CategoryDropdownButton(
                          categoryList: tempCategoryList,
                          selectedCategoryId: _selectedCategoryId,
                          onChanged: (String? categoryId) {
                            setState(() {
                              _selectedCategoryId = categoryId != "-"
                                  ? categoryId
                                  : null;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: KPagePaddings.columnGroupedSpacing,
                  children: [
                    Hero(
                      tag: KHeroTags.addExpenseButton,
                      child: PrimaryButton(
                        label: Text(
                          "Add Expense",
                          style: KTextStyles.regular22,
                        ),
                        icon: Icon(
                          Icons.add_circle_rounded,
                          size: KTextStyles.regular22.fontSize,
                        ),
                        onPressed: () {},
                      ),
                    ),
                    PrimaryButton(
                      label: Text(
                        "Repeat Last Expense",
                        style: KTextStyles.regular22,
                      ),
                      icon: Icon(
                        Icons.reply_all_rounded,
                        size: KTextStyles.regular22.fontSize,
                      ),
                      color: KColors.yellowSecondary2,
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryDropdownButton extends StatelessWidget {
  const _CategoryDropdownButton({
    required this.categoryList,
    required this.selectedCategoryId,
    this.onChanged,
  });

  final List<String> categoryList;
  final String? selectedCategoryId;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButton<String>(
      items: categoryList
          .map(
            (categoryName) => DropdownMenuItem<String>(
              value: categoryName,
              child: Text(categoryName),
            ),
          )
          .toList(),
      selectedItemBuilder: (context) => categoryList
          .map(
            (categoryName) =>
                _CategoryDisplayWidget(categoryName: categoryName),
          )
          .toList(),
      value: selectedCategoryId,
      style: KTextStyles.regular22.copyWith(color: KColors.grayLightText),
      menuMaxHeight: 400,
      isExpanded: true,
      hint: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          "Category",
          style: KTextStyles.regular22.copyWith(color: KColors.grayLightText),
        ),
      ),
      alignment: AlignmentGeometry.center,
      underline: Container(height: 1, color: KColors.grayLightText),
      onChanged: onChanged,
    );
  }
}

class _CategoryDisplayWidget extends StatelessWidget {
  const _CategoryDisplayWidget({required this.categoryName});

  final String categoryName;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      margin: EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          Icon(Icons.category_rounded, color: Colors.pink),
          Text(
            categoryName.toUpperCase(),
            style: KTextStyles.regular22.copyWith(color: Colors.pink),
          ),
        ],
      ),
    );
  }
}

class _AmountField extends StatefulWidget {
  const _AmountField({required this._amountController});

  final TextEditingController _amountController;

  @override
  State<_AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<_AmountField> {
  double _getAmountWidth() {
    final String text = widget._amountController.text;
    final painter = TextPainter(
      text: TextSpan(
        text: text.isEmpty ? "0" : text,
        style: KTextStyles.regular36,
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    return painter.width + 36;
  }

  @override
  Widget build(BuildContext context) {
    final Color activeColor = widget._amountController.text.isEmpty
        ? KColors.greenPrimary3
        : KColors.whiteText;
    final UnderlineInputBorder textFieldBorder = UnderlineInputBorder(
      borderSide: BorderSide(width: 2, color: activeColor),
    );

    return Center(
      child: SizedBox(
        width: _getAmountWidth(),
        child: TextField(
          controller: widget._amountController,
          decoration: InputDecoration(
            prefixText: "₹ ",
            prefixStyle: KTextStyles.regular36.copyWith(color: activeColor),
            hintText: "0",
            hintStyle: KTextStyles.regular36.copyWith(
              color: KColors.greenPrimary3,
            ),
            floatingLabelBehavior: FloatingLabelBehavior.always,
            enabledBorder: textFieldBorder,
            focusedBorder: textFieldBorder,
          ),
          style: KTextStyles.regular36,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          autofocus: true,
          onChanged: (_) {
            setState(() {});
          },
        ),
      ),
    );
  }
}
