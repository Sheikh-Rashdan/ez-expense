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
import 'package:ez_expense/providers/expense_template_provider.dart';
import 'package:ez_expense/utilities/currency.dart';
import 'package:ez_expense/utilities/field_update.dart';
import 'package:ez_expense/utilities/time.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:ez_expense/widgets/input/expense_template_card.dart';
import 'package:ez_expense/widgets/input/neutral_text_field.dart';
import 'package:ez_expense/widgets/input/primary_button.dart';
import 'package:ez_expense/widgets/layout/content_column.dart';
import 'package:ez_expense/widgets/input/date_picker_builder.dart';
import 'package:ez_expense/widgets/input/date_picker_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

enum _PageState { createExpense, editExpense, createTemplate, editTemplate }

class CreateExpensePage extends StatefulWidget {
  const CreateExpensePage({
    super.key,
    this.editingExpenseIdList, // for _pageState.editExpense
    this.isCreatingTemplate = false, // for _pageState.createTemplate
    this.createTemplateFromExpenseUpdate, // for _pageState.createTemplate from ExpenseUpdate
    this.editingTemplateId, // for _pageState.editTemplate
    this.createExpenseFromExpenseTemplate, // for _pageState.createExpense from ExpenseTemplate
  });

  final List<String>? editingExpenseIdList;
  final bool isCreatingTemplate;
  final ExpenseUpdate? createTemplateFromExpenseUpdate;
  final String? editingTemplateId;
  final ExpenseTemplate? createExpenseFromExpenseTemplate;

  @override
  State<CreateExpensePage> createState() => _CreateExpensePageState();
}

class _CreateExpensePageState extends State<CreateExpensePage> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _merchantController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _templateNameController = TextEditingController();

  late FocusNode _amountFocusNode;
  late FocusNode _merchantFocusNode;
  late FocusNode _templateNameFocusNode;

  final ScrollController _pageScrollControler = ScrollController();

  late final ExpenseUpdate commonValues;
  late final _PageState _pageState;

  String? _selectedCategoryId;
  DateTime? _selectedDate;

  bool _amountInputInvalid = false;
  bool _templateNameInputInvalid = false;

  @override
  void initState() {
    super.initState();
    _amountFocusNode = FocusNode();
    _merchantFocusNode = FocusNode();
    _templateNameFocusNode = FocusNode();

    _merchantFocusNode.addListener(_onMerchantFocusChanged);

    _setPageState();
    _setFieldsForPageState();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    _descriptionController.dispose();
    _templateNameController.dispose();

    _amountFocusNode.dispose();
    _merchantFocusNode.dispose();
    _templateNameFocusNode.dispose();

    _pageScrollControler.dispose();

    super.dispose();
  }

  void _setPageState() {
    if (widget.editingExpenseIdList?.isNotEmpty ?? false) {
      _pageState = _PageState.editExpense;
    } else if (widget.isCreatingTemplate) {
      _pageState = _PageState.createTemplate;
    } else if (widget.editingTemplateId != null) {
      _pageState = _PageState.editTemplate;
    } else {
      _pageState = _PageState.createExpense;
    }
  }

  void _setFieldsForPageState() {
    switch (_pageState) {
      case _PageState.createExpense:
        if (widget.createExpenseFromExpenseTemplate != null) {
          _setFieldsUsingExpenseUpdate(
            widget.createExpenseFromExpenseTemplate!.expenseUpdate,
          );
        }
        break;
      case _PageState.editExpense:
        commonValues = context.read<ExpenseProvider>().findCommonValues(
          widget.editingExpenseIdList!,
        );
        _setFieldsUsingExpenseUpdate(commonValues);
        break;
      case _PageState.createTemplate:
        if (widget.createTemplateFromExpenseUpdate != null) {
          _setFieldsUsingExpenseUpdate(widget.createTemplateFromExpenseUpdate!);
        }
        break;
      case _PageState.editTemplate:
        final ExpenseTemplate? expenseTemplate = context
            .read<ExpenseTemplateProvider>()
            .getExpenseTemplateById(widget.editingTemplateId!);

        if (expenseTemplate == null) {
          Navigator.of(context).pop();
          return;
        }

        _templateNameController.text = expenseTemplate.name;
        _setFieldsUsingExpenseUpdate(expenseTemplate.expenseUpdate);
        break;
    }
  }

  void _setFieldsUsingExpenseUpdate(ExpenseUpdate expenseUpdate) {
    _amountController.text = expenseUpdate.amount.value != null
        ? truncateDoubleIfIntegral(expenseUpdate.amount.value!).toString()
        : "";
    _selectedCategoryId = expenseUpdate.categoryId.value;
    _merchantController.text = expenseUpdate.merchant.value ?? "";
    _descriptionController.text = expenseUpdate.description.value ?? "";
    _selectedDate = expenseUpdate.createdAt.value;

    _onAmountInputChanged(_amountController.text);
  }

  void _onAddExpensePressed() {
    final double? amount = double.tryParse(_amountController.text.trim());
    final String? categoryId = _selectedCategoryId;
    final String description = _descriptionController.text.trim();
    final String merchant = _merchantController.text.trim();

    if (amount == 0 || amount == null) {
      _onAmountInputChanged(_amountController.text);
      return;
    }

    context.read<ExpenseProvider>().addExpense(
      amount: amount,
      categoryId: categoryId,
      merchant: merchant.isEmpty ? null : merchant,
      description: description.isEmpty ? null : description,
    );

    context.read<ExpenseTemplateProvider>().saveLastExpense(
      _getCurrentFieldsAsExpenseUpdate(),
    );

    Navigator.of(context).pop();
  }

  void _onEditExpensePressed() {
    final double? amount = double.tryParse(_amountController.text.trim());
    final String? categoryId = _selectedCategoryId;
    final String description = _descriptionController.text.trim();
    final String merchant = _merchantController.text.trim();
    final DateTime? createdAt = normalizeDateTimeNullable(_selectedDate);

    if (amount == 0 || amount == null && commonValues.amount.value != null) {
      _onAmountInputChanged(_amountController.text);
      return;
    }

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

    Navigator.of(context).pop<bool>(true);
  }

  void _onSaveTemplatePressed() {
    final String templateName = _templateNameController.text.trim();

    if (templateName.isEmpty) {
      _onTemplateNameInputChanged(templateName);
      return;
    }

    final ExpenseUpdate expenseUpdate = _getCurrentFieldsAsExpenseUpdate();
    context.read<ExpenseTemplateProvider>().addExpenseTemplate(
      name: templateName,
      expenseUpdate: expenseUpdate,
    );

    Navigator.of(context).pop();
  }

  void _onEditTemplatePressed() {
    final String templateName = _templateNameController.text.trim();

    if (templateName.isEmpty) {
      _onTemplateNameInputChanged(templateName);
      return;
    }

    final ExpenseUpdate expenseUpdate = _getCurrentFieldsAsExpenseUpdate();
    context.read<ExpenseTemplateProvider>().editExpenseTemplateById(
      id: widget.editingTemplateId!,
      name: templateName,
      expenseUpdate: expenseUpdate,
    );

    Navigator.of(context).pop();
  }

  void _onRepeatLastExpensePressed() {
    final ExpenseTemplateProvider expenseTemplateProvider = context
        .read<ExpenseTemplateProvider>();
    if (expenseTemplateProvider.lastExpenseAvailable) {
      _setFieldsUsingExpenseUpdate(expenseTemplateProvider.lastExpense!);
    }
  }

  void _onSaveAsTemplatePressed() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateExpensePage(
          isCreatingTemplate: true,
          createTemplateFromExpenseUpdate: _getCurrentFieldsAsExpenseUpdate(),
        ),
      ),
    );
  }

  ExpenseUpdate _getCurrentFieldsAsExpenseUpdate() {
    final double? amount = double.tryParse(_amountController.text.trim());
    final String? categoryId = _selectedCategoryId;
    final String merchantName = _merchantController.text.trim();
    final String description = _descriptionController.text.trim();

    return ExpenseUpdate(
      amount: FieldUpdate.set(amount),
      categoryId: categoryId != null
          ? FieldUpdate.set(categoryId)
          : FieldUpdate.unset(),
      merchant: merchantName.isNotEmpty
          ? FieldUpdate.set(merchantName)
          : FieldUpdate.unset(),
      description: description.isNotEmpty
          ? FieldUpdate.set(description)
          : FieldUpdate.unset(),
    );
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
          builder: (context, child) => DatePickerBuilder(child: child!),
        ) ??
        _selectedDate;
    setState(() {});
  }

  void _onTemplateNameInputChanged(String templateName) {
    templateName = templateName.trim();
    final bool previousValue = _templateNameInputInvalid;

    if (_templateNameInputInvalid) {
      _templateNameInputInvalid = false;
    }
    if (templateName.isEmpty) {
      _templateNameInputInvalid = true;
      _templateNameFocusNode.requestFocus();
    }

    if (_templateNameInputInvalid != previousValue) {
      setState(() {});
    }
  }

  void _onAmountInputChanged(String amountText) {
    final double? numericValue = double.tryParse(amountText.trim());

    _amountInputInvalid = false;

    if (numericValue == 0) {
      _amountInputInvalid = true;
    }

    if (numericValue == null) {
      if (_pageState == _PageState.createExpense) {
        _amountInputInvalid = true;
      } else if (_pageState == _PageState.editExpense &&
          commonValues.amount.value != null) {
        _amountInputInvalid = true;
      }
    }

    if (_amountInputInvalid) _amountFocusNode.requestFocus();

    setState(() {});
  }

  void _onExpenseTemplatePressed(ExpenseTemplate expenseTemplate) {
    _setFieldsUsingExpenseUpdate(expenseTemplate.expenseUpdate);
  }

  @override
  Widget build(BuildContext context) {
    final tempMerchantNames = [
      "Hungry House",
      "Taco House",
      "Butterfly Cafe",
      "Mandify",
    ];

    final bool isCreatingExpense = _pageState == _PageState.createExpense;
    final bool isEditingExpense = _pageState == _PageState.editExpense;
    final bool isCreatingTemplate = _pageState == _PageState.createTemplate;
    final bool isEditingTemplate = _pageState == _PageState.editTemplate;

    final String appBarText;
    final String primaryButtonText;
    final String? secondaryButtonText;
    final Color primaryColor;
    final Color primaryColorDark;
    final VoidCallback primaryFunction;
    final VoidCallback? secondaryFunction;

    switch (_pageState) {
      case _PageState.createExpense:
        appBarText = "Create Expense";
        primaryButtonText = "Add Expense";
        secondaryButtonText = "Repeat Last Expense";
        primaryColor = KColors.greenPrimary2;
        primaryColorDark = KColors.greenPrimary3;
        primaryFunction = _onAddExpensePressed;
        secondaryFunction =
            context.read<ExpenseTemplateProvider>().lastExpenseAvailable
            ? _onRepeatLastExpensePressed
            : null;
        break;
      case _PageState.editExpense:
        appBarText = "Edit Expense";
        primaryButtonText = "Edit Expense";
        secondaryButtonText = "Save as Template";
        primaryColor = KColors.greenPrimary2;
        primaryColorDark = KColors.greenPrimary3;
        primaryFunction = _onEditExpensePressed;
        secondaryFunction = _onSaveAsTemplatePressed;
        break;
      case _PageState.createTemplate:
        appBarText = "Save Template";
        primaryButtonText = "Save Template";
        secondaryButtonText = null;
        primaryColor = KColors.purpleSecondary2;
        primaryColorDark = KColors.purpleSecondary3;
        primaryFunction = _onSaveTemplatePressed;
        secondaryFunction = null;
        break;
      case _PageState.editTemplate:
        appBarText = "Edit Template";
        primaryButtonText = "Edit Template";
        secondaryButtonText = null;
        primaryColor = KColors.purpleSecondary2;
        primaryColorDark = KColors.purpleSecondary3;
        primaryFunction = _onEditTemplatePressed;
        secondaryFunction = null;
        break;
    }

    // TODO:  implement repeat last expense
    return Scaffold(
      appBar: AppBar(title: Text(appBarText)),
      body: Padding(
        padding: const EdgeInsetsGeometry.symmetric(
          horizontal: KPagePaddings.horizontalMargin,
          vertical: KPagePaddings.columnSpacing,
        ),
        child: ContentColumn(
          controller: _pageScrollControler,
          children: [
            if (isCreatingExpense)
              ExpenseTemplateCard(onTapTemplate: _onExpenseTemplatePressed),
            WhiteCard(
              child: Column(
                spacing: KPagePaddings.columnGroupedSpacing,
                children: [
                  if (isCreatingTemplate || isEditingTemplate)
                    NeutralTextField(
                      labelText: "Template Name",
                      controller: _templateNameController,
                      focusNode: _templateNameFocusNode,
                      errorText: _templateNameInputInvalid
                          ? "Template Name must be filled"
                          : null,
                      onChanged: _onTemplateNameInputChanged,
                    ),
                  Container(
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      spacing: 4,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text("Amount", style: KTextStyles.regular28),
                        ),
                        _AmountField(
                          amountController: _amountController,
                          amountFocusNode: _amountFocusNode,
                          onChanged: _onAmountInputChanged,
                          amountInputInvalid: _amountInputInvalid,
                          primaryColorDark: primaryColorDark,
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
                        if (isEditingExpense) ...[
                          SizedBox(height: KPagePaddings.columnGroupedSpacing),
                          DatePickerButton(
                            selectedDate: _selectedDate,
                            onPressed: _onExpenseDatePressed,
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
                      primaryButtonText,
                      style: KTextStyles.regular22,
                    ),
                    icon: Icon(
                      isEditingExpense
                          ? Icons.edit_rounded
                          : Icons.add_circle_rounded,
                      size: KTextStyles.regular22.fontSize,
                    ),
                    onPressed: primaryFunction,
                    color: primaryColor,
                  ),
                ),
                if (isCreatingExpense || isEditingExpense)
                  PrimaryButton(
                    label: Text(
                      secondaryButtonText!,
                      style: KTextStyles.regular22,
                    ),
                    icon: Icon(
                      isEditingExpense
                          ? Icons.bookmark_rounded
                          : Icons.reply_all_rounded,
                      size: KTextStyles.regular22.fontSize,
                    ),
                    color: KColors.yellowSecondary2,
                    onPressed: secondaryFunction,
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
    required this.amountInputInvalid,
    required this.onChanged,
    required this.primaryColorDark,
  });

  final TextEditingController amountController;
  final FocusNode amountFocusNode;
  final bool amountInputInvalid;
  final ValueChanged<String> onChanged;
  final Color primaryColorDark;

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
        ? (widget.primaryColorDark)
        : KColors.whiteText;
    final UnderlineInputBorder textFieldBorder = UnderlineInputBorder(
      borderSide: BorderSide(width: 2, color: activeColor),
    );
    final UnderlineInputBorder errorTextFieldBorder = textFieldBorder.copyWith(
      borderSide: BorderSide(width: 3, color: KColors.whiteText),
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
              color: widget.primaryColorDark,
            ),
            floatingLabelBehavior: FloatingLabelBehavior.always,
            enabledBorder: textFieldBorder,
            focusedBorder: textFieldBorder,
            errorBorder: errorTextFieldBorder,
            focusedErrorBorder: errorTextFieldBorder,
            errorText: widget.amountInputInvalid ? "Invalid" : null,
            errorStyle: KTextStyles.medium12.copyWith(color: KColors.whiteText),
            contentPadding: EdgeInsets.fromLTRB(0, 8, 0, 0),
          ),
          style: KTextStyles.regular36,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          onChanged: widget.onChanged,
        ),
      ),
    );
  }
}
