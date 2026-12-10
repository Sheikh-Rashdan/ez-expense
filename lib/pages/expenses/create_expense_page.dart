import 'package:ez_expense/constants/k_category.dart';
import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_hero_tags.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/pages/categories/create_category_page.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_provider.dart';
import 'package:ez_expense/utilities/field_update.dart';
import 'package:ez_expense/utilities/time.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:ez_expense/widgets/input/expense_template_card.dart';
import 'package:ez_expense/widgets/input/primary_button.dart';
import 'package:ez_expense/widgets/layout/content_column.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';

class CreateExpensePage extends StatefulWidget {
  const CreateExpensePage({super.key, this.editingExpenseIdList});

  final List<String>? editingExpenseIdList;

  @override
  State<CreateExpensePage> createState() => _CreateExpensePageState();
}

class _CreateExpensePageState extends State<CreateExpensePage> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _merchantController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  late FocusNode _amountFocusNode;
  late FocusNode _merchantFocusNode;

  final ScrollController _pageScrollControler = ScrollController();

  late ExpenseUpdate commonValues;

  String? _selectedCategoryId;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _amountFocusNode = FocusNode();
    _merchantFocusNode = FocusNode();

    _merchantFocusNode.addListener(_onMerchantFocusChanged);

    _setFieldsForEditing();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    _descriptionController.dispose();
    _amountFocusNode.dispose();
    _merchantFocusNode.dispose();
    _pageScrollControler.dispose();
    super.dispose();
  }

  void _setFieldsForEditing() {
    if (widget.editingExpenseIdList == null) return;

    commonValues = context.read<ExpenseProvider>().findCommonValues(
      widget.editingExpenseIdList!,
    );

    _amountController.text = commonValues.amount.value != null
        ? commonValues.amount.value.toString()
        : "";
    _selectedCategoryId = commonValues.categoryId.value;
    _merchantController.text = commonValues.merchant.value ?? "";
    _descriptionController.text = commonValues.description.value ?? "";
    _selectedDate = commonValues.createdAt.value;
  }

  // TODO: implement editing createdAt
  void _onAddEditExpensePressed() {
    final double? amount = double.tryParse(_amountController.text.trim());
    final String? categoryId = _selectedCategoryId;
    final String description = _descriptionController.text.trim();
    final String merchant = _merchantController.text.trim();
    final DateTime? createdAt = _selectedDate != null
        ? normalizeDateTime(_selectedDate!)
        : null;

    final bool isEditing = widget.editingExpenseIdList?.isNotEmpty ?? false;

    if (!isEditing) {
      if (amount == null) {
        _amountFocusNode.requestFocus();
        return;
      }

      context.read<ExpenseProvider>().addExpense(
        amount: amount,
        categoryId: categoryId,
        merchant: merchant.isEmpty ? null : merchant,
        description: description.isEmpty ? null : description,
      );
    } else {
      final ExpenseUpdate updateValues = ExpenseUpdate(
        amount: amount != commonValues.amount.value
            ? FieldUpdate.set(amount)
            : FieldUpdate.unset(),
        categoryId: categoryId != commonValues.categoryId.value
            ? FieldUpdate.set(categoryId)
            : FieldUpdate.unset(),
        description: description != commonValues.description.value
            ? FieldUpdate.set(description.isEmpty ? null : description)
            : FieldUpdate.unset(),
        merchant: merchant != commonValues.merchant.value
            ? FieldUpdate.set(merchant.isEmpty ? null : merchant)
            : FieldUpdate.unset(),
        createdAt: createdAt != commonValues.createdAt.value
            ? FieldUpdate.set(createdAt)
            : FieldUpdate.unset(),
      );

      context.read<ExpenseProvider>().editExpenseListByIds(
        widget.editingExpenseIdList!,
        updateValues,
      );
    }

    Navigator.of(context).pop<bool>(true);
  }

  void _setCategoryNull(String? categoryId) {
    setState(() {
      _selectedCategoryId = categoryId != "-" ? categoryId : null;
    });
  }

  void _onCategoryPlusPressed() async {
    String? newCategoryId = await Navigator.of(context).push<String?>(
      MaterialPageRoute(builder: (context) => CreateCategoryPage()),
    );

    if (newCategoryId == null) return;

    setState(() {
      _selectedCategoryId = newCategoryId;
    });
  }

  void _onMerchantFocusChanged() {
    if (_merchantFocusNode.hasFocus) {
      Future.delayed(
        700.ms,
        () => _pageScrollControler.animateTo(
          _pageScrollControler.position.maxScrollExtent,
          duration: 300.ms,
          curve: Curves.easeOut,
        ),
      );
    }
  }

  void _onExpenseDatePressed() async {
    _selectedDate =
        await showDatePicker(
          context: context,
          firstDate: DateTime(0),
          lastDate: DateTime.now(),
          initialDate: _selectedDate,
          builder: (context, child) => Theme(
            data: Theme.of(context).copyWith(
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: KColors.greenPrimary3,
                ),
              ),
              inputDecorationTheme: InputDecorationThemeData(
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(width: 1.5, color: KColors.grayLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(width: 1.5, color: KColors.grayLight),
                ),
                labelStyle: KTextStyles.regular16.copyWith(
                  color: KColors.grayLightText,
                ),
              ),
              textTheme: Theme.of(context).textTheme.copyWith(
                bodyLarge: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: KColors.grayLightText),
              ),
            ),
            child: child!,
          ),
        ) ??
        _selectedDate;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tempMerchantNames = [
      "Hungry House",
      "Taco House",
      "Butterfly Cafe",
      "Mandify",
    ];

    final bool isEditing = widget.editingExpenseIdList?.isNotEmpty ?? false;

    // TODO:  implement filling from templates
    // TODO:  implement repeat last expense
    return Scaffold(
      appBar: AppBar(title: Text("${isEditing ? "Edit" : "Create"} Expense")),
      body: Padding(
        padding: const EdgeInsetsGeometry.symmetric(
          horizontal: KPagePaddings.horizontalMargin,
          vertical: KPagePaddings.columnSpacing,
        ),
        child: ContentColumn(
          controller: _pageScrollControler,
          children: [
            if (!isEditing) ExpenseTemplateCard(),
            WhiteCard(
              child: Column(
                spacing: KPagePaddings.columnGroupedSpacing,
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
                        _AmountField(
                          amountController: _amountController,
                          amountFocusNode: _amountFocusNode,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(),
                  Padding(
                    padding: const EdgeInsetsGeometry.symmetric(horizontal: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width / 1.4,
                              child: Consumer<CategoryProvider>(
                                builder: (context, categoryProvider, child) =>
                                    _CategoryDropdownButton(
                                      categoryList:
                                          categoryProvider.categoryList,
                                      selectedCategoryId: _selectedCategoryId,
                                      onChanged: _setCategoryNull,
                                    ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsetsGeometry.only(
                                bottom: 12,
                                right: 4,
                              ),
                              child: IconButton.filled(
                                style: FilledButton.styleFrom(
                                  foregroundColor: KColors.whiteText,
                                  backgroundColor: KColors.grayLightText,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: _onCategoryPlusPressed,
                                icon: Icon(Icons.add_rounded),
                                padding: EdgeInsets.zero,
                                constraints: BoxConstraints(),
                              ),
                            ),
                          ],
                        ),
                        _MerchantAutocompleteField(
                          tempMerchantNames: tempMerchantNames,
                          textEditingController: _merchantController,
                          focusNode: _merchantFocusNode,
                        ),
                        _DescriptionTextbox(
                          descriptionController: _descriptionController,
                        ),
                        if (isEditing) ...[
                          SizedBox(height: KPagePaddings.columnGroupedSpacing),
                          OutlinedButton.icon(
                            onPressed: _onExpenseDatePressed,
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadiusGeometry.circular(10),
                              ),
                              side: BorderSide(
                                width: 1.5,
                                color: KColors.grayLight,
                              ),
                              visualDensity: VisualDensity(
                                vertical: VisualDensity.maximumDensity * 0.75,
                              ),
                            ),
                            icon: Icon(Icons.calendar_today_rounded),
                            label: Text(
                              _selectedDate == null
                                  ? "Date"
                                  : DateFormat(
                                      "dd MMMM yyyy",
                                    ).format(_selectedDate!),
                              style: KTextStyles.regular16.copyWith(
                                color: KColors.grayLightText,
                              ),
                            ),
                          ),
                        ],
                      ],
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
                      "${isEditing ? "Edit" : "Add"} Expense",
                      style: KTextStyles.regular22,
                    ),
                    icon: Icon(
                      isEditing ? Icons.edit_rounded : Icons.add_circle_rounded,
                      size: KTextStyles.regular22.fontSize,
                    ),
                    onPressed: _onAddEditExpensePressed,
                  ),
                ),
                if (!isEditing)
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
    );
  }
}

class _DescriptionTextbox extends StatelessWidget {
  const _DescriptionTextbox({required this.descriptionController});

  final TextEditingController descriptionController;

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder textFieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(width: 1.5, color: KColors.grayLight),
    );

    return Padding(
      padding: EdgeInsetsGeometry.directional(top: 15),
      child: TextField(
        controller: descriptionController,
        style: KTextStyles.regular16.copyWith(color: KColors.grayLightText),
        maxLines: 2,
        decoration: InputDecoration(
          labelText: "Description",
          labelStyle: KTextStyles.regular16.copyWith(
            color: KColors.grayLightText,
          ),
          enabledBorder: textFieldBorder,
          focusedBorder: textFieldBorder,
        ),
      ),
    );
  }
}

class _MerchantAutocompleteField extends StatelessWidget {
  const _MerchantAutocompleteField({
    required this.tempMerchantNames,
    required this.textEditingController,
    required this.focusNode,
  });

  final List<String> tempMerchantNames;
  final TextEditingController textEditingController;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    final UnderlineInputBorder textFieldBorder = UnderlineInputBorder(
      borderSide: BorderSide(color: KColors.grayLight),
    );

    return Autocomplete<String>(
      textEditingController: textEditingController,
      focusNode: focusNode,
      optionsBuilder: (TextEditingValue textEditingValue) {
        final String lowerCaseText = textEditingValue.text.toLowerCase();
        if (lowerCaseText.isEmpty) {
          return const Iterable<String>.empty();
        }
        return tempMerchantNames.where(
          (String name) => name.toLowerCase().contains(lowerCaseText),
        );
      },
      fieldViewBuilder:
          (
            BuildContext context,
            TextEditingController controller,
            FocusNode focusNode,
            VoidCallback onFieldSubmitted,
          ) => TextField(
            controller: controller,
            focusNode: focusNode,
            style: KTextStyles.regular22.copyWith(color: KColors.grayLightText),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: "Merchant",
              hintStyle: KTextStyles.regular22.copyWith(
                color: KColors.grayLightText,
              ),
              enabledBorder: textFieldBorder,
              focusedBorder: textFieldBorder,
            ),
          ),
      optionsViewBuilder: (context, onSelected, options) =>
          _MerchantAutocompleteOptionsBuilder(
            onSelected: onSelected,
            options: options,
          ),
    );
  }
}

class _MerchantAutocompleteOptionsBuilder extends StatelessWidget {
  const _MerchantAutocompleteOptionsBuilder({
    required this.onSelected,
    required this.options,
  });

  final ValueChanged<String> onSelected;
  final Iterable<String> options;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 250, maxWidth: 400),
          child: ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemCount: options.length,
            itemBuilder: (context, index) {
              final String merchantName = options.elementAt(index);

              return InkWell(
                onTap: () => onSelected(merchantName),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      Text(
                        merchantName,
                        style: KTextStyles.regular16.copyWith(
                          color: KColors.grayLightText,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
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

  final List<Category> categoryList;
  final String? selectedCategoryId;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButton<String>(
      items: [
        DropdownMenuItem(value: "-", child: Text("-")),
        ...categoryList.map<DropdownMenuItem<String>>((category) {
          return DropdownMenuItem<String>(
            value: category.id,
            child: Row(
              spacing: KPagePaddings.columnGroupedSpacing,
              children: [
                Icon(category.iconData, color: category.color),
                Text(
                  category.name,
                  style: KTextStyles.regular22.copyWith(color: category.color),
                ),
              ],
            ),
          );
        }),
      ],
      selectedItemBuilder: (context) => [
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
          ),
        ),
      ],
      value: selectedCategoryId,
      style: KTextStyles.regular16.copyWith(color: KColors.grayLightText),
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
      underline: Container(height: 1, color: KColors.grayLight),
      onChanged: onChanged,
    );
  }
}

class _CategoryDisplayWidget extends StatelessWidget {
  const _CategoryDisplayWidget({
    required this.categoryName,
    required this.categoryColorIndex,
    required this.categoryIconIndex,
  });

  final String categoryName;
  final int categoryColorIndex;
  final int categoryIconIndex;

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
              style: KTextStyles.medium22.copyWith(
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

class _AmountField extends StatefulWidget {
  const _AmountField({
    required this.amountController,
    required this.amountFocusNode,
  });

  final TextEditingController amountController;
  final FocusNode amountFocusNode;

  @override
  State<_AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<_AmountField> {
  double _getAmountWidth() {
    final String text = widget.amountController.text;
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
    final Color activeColor = widget.amountController.text.isEmpty
        ? KColors.greenPrimary3
        : KColors.whiteText;
    final UnderlineInputBorder textFieldBorder = UnderlineInputBorder(
      borderSide: BorderSide(width: 2, color: activeColor),
    );

    return Center(
      child: SizedBox(
        width: _getAmountWidth(),
        child: TextField(
          controller: widget.amountController,
          focusNode: widget.amountFocusNode,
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
          onChanged: (_) {
            setState(() {});
          },
        ),
      ),
    );
  }
}
