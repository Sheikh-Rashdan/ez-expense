import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_hero_tags.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/models/category.dart';
import 'package:ez_expense/models/expense.dart';
import 'package:ez_expense/pages/categories/input_category_page.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_provider.dart';
import 'package:ez_expense/providers/expense_template_provider.dart';
import 'package:ez_expense/providers/settings_provider.dart';
import 'package:ez_expense/utilities/currency.dart';
import 'package:ez_expense/utilities/field_update.dart';
import 'package:ez_expense/utilities/time.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:ez_expense/widgets/display/default_animated_snackbar.dart';
import 'package:ez_expense/widgets/input/dialog_widgets.dart';
import 'package:ez_expense/widgets/input/expense_template_card.dart';
import 'package:ez_expense/widgets/input/neutral_text_field.dart';
import 'package:ez_expense/widgets/input/primary_button.dart';
import 'package:ez_expense/widgets/layout/content_column.dart';
import 'package:ez_expense/widgets/input/date_picker_builder.dart';
import 'package:ez_expense/widgets/input/date_picker_button.dart';
import 'package:ez_expense/widgets/input/category_dropdown_button.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:provider/provider.dart';

enum _PageState { createExpense, editExpense, createTemplate, editTemplate }

class InputExpensePage extends StatefulWidget {
  const InputExpensePage({
    super.key,
    this.editingExpenseIdList, // for _pageState.editExpense
    this.isCreatingTemplate = false, // for _pageState.createTemplate
    this.createTemplateFromExpenseUpdate, // for _pageState.createTemplate from ExpenseUpdate
    this.editingTemplateId, // for _pageState.editTemplate
    this.createExpenseFromExpenseTemplate, // for _pageState.createExpense from ExpenseTemplate
  });

  final Set<String>? editingExpenseIdList;
  final bool isCreatingTemplate;
  final ExpenseUpdate? createTemplateFromExpenseUpdate;
  final String? editingTemplateId;
  final ExpenseTemplate? createExpenseFromExpenseTemplate;

  @override
  State<InputExpensePage> createState() => _InputExpensePageState();
}

class _InputExpensePageState extends State<InputExpensePage> {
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
  DateTime? _selectedDate = DateTime.now();

  bool _amountInputInvalid = false;
  bool _templateNameInputInvalid = false;
  String? _deletedCategoryId;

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
    final ExpenseTemplateProvider expenseTemplateProvider = context
        .read<ExpenseTemplateProvider>();
    final ExpenseProvider expenseProvider = context.read<ExpenseProvider>();
    final CategoryProvider categoryProvider = context.read<CategoryProvider>();

    switch (_pageState) {
      case _PageState.createExpense:
        if (widget.createExpenseFromExpenseTemplate != null) {
          _setFieldsUsingExpenseUpdate(
            widget.createExpenseFromExpenseTemplate!.expenseUpdate.copyWith(
              createdAt: FieldUpdate.set(DateTime.now()),
            ),
          );
          expenseTemplateProvider.onUseTemplate(
            widget.createExpenseFromExpenseTemplate!,
          );
        }
        break;
      case _PageState.editExpense:
        commonValues = expenseProvider.findCommonValues(
          widget.editingExpenseIdList!,
        );

        final String? categoryId = commonValues.categoryId.value;
        if (categoryId != null &&
            !categoryProvider.getCategoryExists(categoryId)) {
          _deletedCategoryId = categoryId;
        }

        _setFieldsUsingExpenseUpdate(commonValues);
        break;
      case _PageState.createTemplate:
        if (widget.createTemplateFromExpenseUpdate != null) {
          _setFieldsUsingExpenseUpdate(widget.createTemplateFromExpenseUpdate!);
        }
        break;
      case _PageState.editTemplate:
        final ExpenseTemplate? expenseTemplate = expenseTemplateProvider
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

  void _setFieldsUsingExpenseUpdate(
    ExpenseUpdate expenseUpdate, {
    bool checkFields = true,
  }) {
    _amountController.text = expenseUpdate.amount.value != null
        ? truncateDoubleIfIntegral(expenseUpdate.amount.value!).toString()
        : "";
    _selectedCategoryId = expenseUpdate.categoryId.value;
    _merchantController.text = expenseUpdate.merchant.value ?? "";
    _descriptionController.text = expenseUpdate.description.value ?? "";
    _selectedDate = expenseUpdate.createdAt.value;

    if (checkFields) {
      _verifyAmountInput(_amountController.text);
      _verifyCategoryInput(_selectedCategoryId);
    }
  }

  void _clearFields() {
    _setFieldsUsingExpenseUpdate(
      ExpenseUpdate(createdAt: FieldUpdate.set(DateTime.now())),
      checkFields: false,
    );
    setState(() {});
  }

  void _onAddExpensePressed() {
    _applyOperatorsToAmountField();

    if (<bool>[_verifyAmountInput(_amountController.text)].any((x) => x)) {
      return;
    }

    final double? amount = double.tryParse(_amountController.text.trim());
    final String? categoryId = _selectedCategoryId;
    final String description = _descriptionController.text.trim();
    final String merchant = _merchantController.text.trim();
    final DateTime createdAt = normalizeDateTime(
      _selectedDate ?? DateTime.now(),
    );

    context.read<ExpenseProvider>().addExpense(
      amount: amount!,
      categoryId: categoryId,
      merchant: merchant.isEmpty ? null : merchant,
      description: description.isEmpty ? null : description,
      createdAt: createdAt,
    );

    context.read<ExpenseTemplateProvider>().saveLastExpense(
      _getCurrentFieldsAsExpenseUpdate(),
    );

    _clearFields();

    DefaultAnimatedSnackbar(
      text: "Expense Added",
      iconData: Icons.check_rounded,
    ).show(context);

    final DateTime now = DateTime.now();
    if (createdAt.year == now.year && createdAt.month == now.month) {
      _checkForOverspend(amount, categoryId);
    }
  }

  void _onEditExpensePressed() {
    _applyOperatorsToAmountField();

    if (<bool>[_verifyAmountInput(_amountController.text)].any((x) => x)) {
      return;
    }

    final double? amount = double.tryParse(_amountController.text.trim());
    final String? categoryId = _selectedCategoryId;
    String? description = _descriptionController.text.trim();
    description = description.isNotEmpty ? description : null;
    String? merchant = _merchantController.text.trim();
    merchant = merchant.isNotEmpty ? merchant : null;
    final DateTime? createdAt = normalizeDateTimeNullable(_selectedDate);

    final ExpenseUpdate updateValues = ExpenseUpdate(
      amount: amount != commonValues.amount.value
          ? FieldUpdate.set(amount)
          : FieldUpdate.unset(),
      categoryId: categoryId != commonValues.categoryId.value
          ? FieldUpdate.set(categoryId)
          : FieldUpdate.unset(),
      description: description != commonValues.description.value
          ? FieldUpdate.set(
              (description?.isEmpty ?? false) ? null : description,
            )
          : FieldUpdate.unset(),
      merchant: merchant != commonValues.merchant.value
          ? FieldUpdate.set((merchant?.isEmpty ?? false) ? null : merchant)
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

    DefaultAnimatedSnackbar(
      text: "Expense Edited",
      iconData: Icons.edit_rounded,
    ).show(context);
  }

  void _onSaveTemplatePressed() {
    _applyOperatorsToAmountField();

    final String templateName = _templateNameController.text.trim();

    if (<bool>[
      _verifyTemplateNameInput(templateName),
      _verifyAmountInput(_amountController.text),
    ].any((x) => x)) {
      return;
    }

    final ExpenseUpdate expenseUpdate = _getCurrentFieldsAsExpenseUpdate();
    context.read<ExpenseTemplateProvider>().addExpenseTemplate(
      name: templateName,
      expenseUpdate: expenseUpdate,
    );

    Navigator.of(context).pop();

    DefaultAnimatedSnackbar(
      text: "Template Saved",
      iconData: Icons.check_rounded,
      backgroundColor: KColors.purpleSecondary2,
    ).show(context);
  }

  void _onEditTemplatePressed() {
    _applyOperatorsToAmountField();

    final String templateName = _templateNameController.text.trim();

    if (<bool>[
      _verifyTemplateNameInput(templateName),
      _verifyAmountInput(_amountController.text),
    ].any((x) => x)) {
      return;
    }

    final ExpenseUpdate expenseUpdate = _getCurrentFieldsAsExpenseUpdate();
    context.read<ExpenseTemplateProvider>().editExpenseTemplateById(
      id: widget.editingTemplateId!,
      name: templateName,
      expenseUpdate: expenseUpdate,
    );

    Navigator.of(context).pop();

    DefaultAnimatedSnackbar(
      text: "Template Edited",
      iconData: Icons.edit_rounded,
      backgroundColor: KColors.purpleSecondary2,
    ).show(context);
  }

  void _onDeleteTemplatePressed() {
    showDialog(
      context: context,
      builder: (context) => ConfirmationDialog(
        contentText: "Delete expense template?",
        onConfirm: () {
          context.read<ExpenseTemplateProvider>().deleteExpenseTemplateById(
            widget.editingTemplateId!,
          );

          Navigator.of(context).pop();

          DefaultAnimatedSnackbar(
            text: "Template Deleted",
            iconData: Symbols.delete_rounded,
            backgroundColor: KColors.redPrimary2,
          ).show(context);
        },
      ),
    );
  }

  void _onRepeatLastExpensePressed() {
    final ExpenseTemplateProvider expenseTemplateProvider = context
        .read<ExpenseTemplateProvider>();
    if (expenseTemplateProvider.lastExpenseAvailable) {
      _setFieldsUsingExpenseUpdate(
        expenseTemplateProvider.lastExpense!.copyWith(
          createdAt: FieldUpdate.set(DateTime.now()),
        ),
      );
    }
  }

  void _onSaveAsTemplatePressed() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => InputExpensePage(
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
      _selectedCategoryId = categoryId;
    });
  }

  void _onCategoryPlusPressed() async {
    String? newCategoryId = await Navigator.of(context).push<String?>(
      MaterialPageRoute(builder: (context) => InputCategoryPage()),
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

  bool _verifyTemplateNameInput(String templateName) {
    templateName = templateName.trim();
    final bool inputInvalid = templateName.isEmpty;

    setState(() {
      _templateNameInputInvalid = inputInvalid;
      if (inputInvalid) _templateNameFocusNode.requestFocus();
    });

    return inputInvalid;
  }

  bool _verifyAmountInput(String amountText) {
    final double? numericValue = _applyOperatorsToAmountField(
      modifyInput: false,
    );
    bool inputInvalid = false;

    setState(() {
      if (numericValue == 0 || (numericValue != null && numericValue < 0)) {
        inputInvalid = true;
      }
      if (numericValue == null) {
        if (_pageState == _PageState.createExpense) {
          inputInvalid = true;
        } else if (_pageState == _PageState.editExpense &&
            commonValues.amount.value != null) {
          inputInvalid = true;
        }
      }
      _amountInputInvalid = inputInvalid;

      if (inputInvalid) _amountFocusNode.requestFocus();
    });

    return inputInvalid;
  }

  bool _verifyCategoryInput(String? categoryId) {
    if (categoryId == null) return false;

    final inputInvalid = !context.read<CategoryProvider>().getCategoryExists(
      categoryId,
    );

    setState(() {
      if (inputInvalid && _deletedCategoryId != _selectedCategoryId) {
        _selectedCategoryId = null;
      }
    });

    return inputInvalid;
  }

  void _onExpenseTemplatePressed(ExpenseTemplate expenseTemplate) {
    _setFieldsUsingExpenseUpdate(
      expenseTemplate.expenseUpdate.copyWith(
        createdAt: FieldUpdate.set(DateTime.now()),
      ),
    );
    context.read<ExpenseTemplateProvider>().onUseTemplate(expenseTemplate);
  }

  void _checkForOverspend(double amount, String? categoryId) {
    final ExpenseProvider expenseProvider = context.read<ExpenseProvider>();
    final CategoryProvider categoryProvider = context.read<CategoryProvider>();
    final SettingsProvider settingsProvider = context.read<SettingsProvider>();

    if (!settingsProvider.monthlyGoalSet) return;

    double? limitPercentage;
    bool forCategory = false;

    final int totalMonthlyExpense = expenseProvider
        .getMonthTotalExpense()
        .floor();

    final Category? category = categoryId != null
        ? categoryProvider.getCategoryById(categoryId)
        : null;

    limitPercentage = settingsProvider.checkMonthlyGoalExceeded(
      amount,
      totalMonthlyExpense,
    );

    if (limitPercentage == null &&
        category != null &&
        category.spendingRatio != null) {
      forCategory = true;
      final int categoryMonthlyExpense = expenseProvider
          .getMonthTotalExpenseForCategory(categoryId!)
          .floor();

      limitPercentage = settingsProvider.checkMonthlyGoalExceeded(
        amount,
        categoryMonthlyExpense,
        spendingRatio: category.spendingRatio!,
      );
    }

    if (limitPercentage != null) {
      final bool exceeded = limitPercentage >= 1;

      showDialog(
        context: context,
        builder: (context) => ContentDialog(
          titleText: exceeded ? "Budget Exceeded" : "Warning",
          titleIcon: exceeded
              ? Icons.crisis_alert_rounded
              : Icons.warning_rounded,
          content: RichText(
            text: TextSpan(
              children: [
                TextSpan(text: "You've spent"),
                TextSpan(
                  text: " ${(limitPercentage! * 100).floor()}% ",
                  style: KTextStyles.bold16.copyWith(
                    color: exceeded
                        ? KColors.redPrimary2
                        : KColors.orangePrimary2,
                  ),
                ),
                TextSpan(text: "of your monthly budget for"),
                TextSpan(
                  text: forCategory
                      ? " ${category!.name}"
                      : " ${DateFormat("MMMM").format(DateTime.now())}",
                  style: KTextStyles.bold16.copyWith(
                    color: forCategory ? category!.color : null,
                  ),
                ),
                TextSpan(text: "."),
              ],
              style: KTextStyles.regular16.copyWith(
                color: context.kColors.grayText,
              ),
            ),
          ),
          actions: [
            DialogActionButton(text: "Okay", iconData: Icons.thumb_up_rounded),
          ],
        ),
      );
    }
  }

  double? _applyOperatorsToAmountField({bool modifyInput = true}) {
    final String inputText = _amountController.text.trim();

    final double? numericValue = double.tryParse(inputText);
    if (numericValue != null) return numericValue;

    try {
      final String sanitizedInput = inputText.replaceAll("×", "*");

      final parser = GrammarParser();
      final exp = parser.parse(sanitizedInput);
      final double result =
          (RealEvaluator(ContextModel()).evaluate(exp) * 100).toInt() / 100;
      final String resultString = truncateDoubleIfIntegral(result).toString();

      if (modifyInput) {
        _amountController.text = resultString;
        _verifyAmountInput(resultString);
      }

      return result;
    } catch (e) {
      // Invalid mathematical expression
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final SettingsProvider settingsProvider = context.read<SettingsProvider>();
    final ExpenseProvider expenseProvider = context.read<ExpenseProvider>();

    final bool isCreatingExpense = _pageState == _PageState.createExpense;
    final bool isEditingExpense = _pageState == _PageState.editExpense;
    final bool isCreatingTemplate = _pageState == _PageState.createTemplate;
    final bool isEditingTemplate = _pageState == _PageState.editTemplate;

    final String appBarText;
    final String primaryButtonText;
    final String? secondaryButtonText;
    final IconData primaryButtonIconData;
    final IconData? secondaryButtonIconData;
    final Color appBarColor;
    final Color primaryColor;
    final Color primaryColorDark;
    final Color? secondaryColor;
    final VoidCallback primaryFunction;
    final VoidCallback? secondaryFunction;

    switch (_pageState) {
      case _PageState.createExpense:
        appBarText = "Add Expense";
        primaryButtonText = "Add Expense";
        secondaryButtonText = "Repeat Last Expense";
        primaryButtonIconData = Icons.add_circle_rounded;
        secondaryButtonIconData = Icons.reply_all_rounded;
        if (expenseProvider.isOnTrack(settingsProvider)) {
          appBarColor = KColors.greenPrimary2;
          primaryColor = KColors.greenPrimary2;
          primaryColorDark = KColors.greenPrimary3;
        } else if (!expenseProvider.isOverSpending(settingsProvider)) {
          appBarColor = KColors.orangePrimary2;
          primaryColor = KColors.orangePrimary2;
          primaryColorDark = KColors.orangePrimary3;
        } else {
          appBarColor = KColors.redPrimary2;
          primaryColor = KColors.redPrimary2;
          primaryColorDark = KColors.redPrimary3;
        }
        secondaryColor = KColors.yellowSecondary2;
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
        primaryButtonIconData = Icons.edit_rounded;
        secondaryButtonIconData = Icons.bookmark_rounded;
        appBarColor = KColors.greenPrimary2;
        primaryColor = KColors.greenPrimary2;
        primaryColorDark = KColors.greenPrimary3;
        secondaryColor = KColors.yellowSecondary2;
        primaryFunction = _onEditExpensePressed;
        secondaryFunction =
            _deletedCategoryId == null ||
                _selectedCategoryId != _deletedCategoryId
            ? _onSaveAsTemplatePressed
            : null;
        break;
      case _PageState.createTemplate:
        appBarText = "Save Template";
        primaryButtonText = "Save Template";
        secondaryButtonText = null;
        primaryButtonIconData = Icons.bookmark_rounded;
        secondaryButtonIconData = null;
        appBarColor = KColors.greenPrimary2;
        primaryColor = KColors.purpleSecondary2;
        primaryColorDark = KColors.purpleSecondary3;
        secondaryColor = null;
        primaryFunction = _onSaveTemplatePressed;
        secondaryFunction = null;
        break;
      case _PageState.editTemplate:
        appBarText = "Edit Template";
        primaryButtonText = "Edit Template";
        secondaryButtonText = "Delete Template";
        primaryButtonIconData = Icons.edit_rounded;
        secondaryButtonIconData = Symbols.delete_rounded;
        appBarColor = KColors.greenPrimary2;
        primaryColor = KColors.purpleSecondary2;
        primaryColorDark = KColors.purpleSecondary3;
        secondaryColor = KColors.redPrimary2;
        primaryFunction = _onEditTemplatePressed;
        secondaryFunction = _onDeleteTemplatePressed;
        break;
    }

    return Scaffold(
      appBar: AppBar(title: Text(appBarText), backgroundColor: appBarColor),
      body: Padding(
        padding: const EdgeInsetsGeometry.symmetric(
          horizontal: KPagePaddings.horizontalMargin,
          vertical: KPagePaddings.columnSpacing,
        ),
        child: ContentColumn(
          controller: _pageScrollControler,
          children: [
            if (isCreatingExpense)
              ExpenseTemplateCard(
                onTapTemplate: _onExpenseTemplatePressed,
                uniqueTag: "input_expense_page",
              ),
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
                      onChanged: _verifyTemplateNameInput,
                    ),
                  Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(color: primaryColor, offset: Offset(0, 4)),
                        BoxShadow(color: KColors.depth, offset: Offset(0, 4)),
                      ],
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
                          onChanged: _verifyAmountInput,
                          applyOperators: _applyOperatorsToAmountField,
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
                          spacing: KPagePaddings.columnSpacing,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Consumer<CategoryProvider>(
                                builder: (context, categoryProvider, child) {
                                  List<Category> categoryList = categoryProvider
                                      .categoryList
                                      .toList();

                                  if (_deletedCategoryId != null) {
                                    categoryList =
                                        categoryList +
                                        [
                                          categoryProvider.getCategoryById(
                                            _deletedCategoryId!,
                                          )!,
                                        ];
                                  }

                                  return CategoryDropdownButton(
                                    categoryList: categoryList,
                                    selectedCategoryId: _selectedCategoryId,
                                    onChanged: _setCategoryNull,
                                  );
                                },
                              ),
                            ),
                            Padding(
                              padding: EdgeInsetsGeometry.only(bottom: 12),
                              child: Row(
                                spacing: KPagePaddings.columnGroupedSpacing,
                                children: [
                                  if (_deletedCategoryId != null &&
                                      _selectedCategoryId == _deletedCategoryId)
                                    Tooltip(
                                      message: "This Category has been deleted",
                                      triggerMode: TooltipTriggerMode.tap,
                                      child: Icon(
                                        Icons.info_rounded,
                                        color: KColors.orangePrimary2,
                                        size: KTextStyles.regular28.fontSize,
                                      ),
                                    ),
                                  IconButton.filled(
                                    style: FilledButton.styleFrom(
                                      foregroundColor: KColors.whiteText,
                                      backgroundColor: context.kColors.grayText,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: _onCategoryPlusPressed,
                                    icon: Icon(Icons.add_rounded),
                                    padding: EdgeInsets.zero,
                                    constraints: BoxConstraints(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        _MerchantAutocompleteField(
                          textEditingController: _merchantController,
                          focusNode: _merchantFocusNode,
                        ),
                        Padding(
                          padding: EdgeInsetsGeometry.directional(top: 15),
                          child: NeutralTextField(
                            labelText: "Description",
                            controller: _descriptionController,
                            maxLines: 2,
                          ),
                        ),
                        if (isCreatingExpense || isEditingExpense) ...[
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
                  tag: KHeroTags.primaryCreateEditButton,
                  child: PrimaryButton(
                    label: Text(
                      primaryButtonText,
                      style: KTextStyles.regular22,
                    ),
                    icon: Icon(
                      primaryButtonIconData,
                      size: KTextStyles.regular22.fontSize,
                    ),
                    onPressed: primaryFunction,
                    color: primaryColor,
                  ),
                ),
                if (!isCreatingTemplate)
                  PrimaryButton(
                    label: Text(
                      secondaryButtonText!,
                      style: KTextStyles.regular22,
                    ),
                    icon: Icon(
                      secondaryButtonIconData,
                      size: KTextStyles.regular22.fontSize,
                      fill: 1,
                    ),
                    color: secondaryColor!,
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

class _MerchantAutocompleteField extends StatelessWidget {
  const _MerchantAutocompleteField({
    required this.textEditingController,
    required this.focusNode,
  });

  final TextEditingController textEditingController;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    final UnderlineInputBorder textFieldBorder = UnderlineInputBorder(
      borderSide: BorderSide(color: context.kColors.gray, width: 1.5),
    );
    return Autocomplete<String>(
      textEditingController: textEditingController,
      focusNode: focusNode,
      optionsBuilder: (TextEditingValue textEditingValue) => context
          .read<ExpenseProvider>()
          .getFilteredMerchantNames(textEditingValue.text),
      fieldViewBuilder:
          (
            BuildContext context,
            TextEditingController controller,
            FocusNode focusNode,
            VoidCallback onFieldSubmitted,
          ) => TextField(
            controller: controller,
            focusNode: focusNode,
            style: KTextStyles.regular22.copyWith(
              color: context.kColors.grayText,
            ),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: "Merchant",
              hintStyle: KTextStyles.regular22.copyWith(
                color: context.kColors.grayText,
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
        color: context.kColors.card,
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
                          color: context.kColors.grayText,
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

class _AmountField extends StatefulWidget {
  const _AmountField({
    required this.amountController,
    required this.amountFocusNode,
    required this.amountInputInvalid,
    required this.onChanged,
    required this.applyOperators,
    required this.primaryColorDark,
  });

  final TextEditingController amountController;
  final FocusNode amountFocusNode;
  final bool amountInputInvalid;
  final ValueChanged<String> onChanged;
  final VoidCallback applyOperators;
  final Color primaryColorDark;

  @override
  State<_AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<_AmountField>
    with WidgetsBindingObserver {
  bool _wasKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final isKeyboardvisible = View.of(context).viewInsets.bottom > 0;

    if (_wasKeyboardVisible && !isKeyboardvisible) {
      widget.amountFocusNode.unfocus();
    }

    _wasKeyboardVisible = isKeyboardvisible;
  }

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

  void _addOperatorToText(String operator) {
    final int position = widget.amountController.selection.baseOffset;
    final String currentInput = widget.amountController.text;
    final String newInput =
        "${currentInput.substring(0, position)}$operator${currentInput.substring(position)}";

    widget.amountController.value = TextEditingValue(
      text: newInput,
      selection: TextSelection.collapsed(offset: position + 1),
    );
    widget.onChanged(widget.amountController.text);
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
        child: KeyboardActions(
          child: KeyboardField(
            showBar: false,
            showDone: false,
            footer: PreferredSize(
              preferredSize: Size.fromHeight(46),
              child: Container(
                margin: EdgeInsets.only(
                  bottom: KPagePaddings.columnGroupedSpacing,
                ),
                decoration: ShapeDecoration(
                  shape: StadiumBorder(
                    side: BorderSide(width: 4, color: KColors.highlight),
                  ),
                  color: KColors.yellowSecondary2,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      onPressed: () => _addOperatorToText("+"),
                      icon: Icon(Icons.add_rounded, color: KColors.whiteText),
                    ),
                    IconButton(
                      onPressed: () => _addOperatorToText("-"),
                      icon: Icon(
                        Icons.remove_rounded,
                        color: KColors.whiteText,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _addOperatorToText("×"),
                      icon: Icon(Icons.close_rounded, color: KColors.whiteText),
                    ),
                    Transform.rotate(
                      angle: -1,
                      child: IconButton(
                        onPressed: () => _addOperatorToText("/"),
                        icon: Icon(
                          Icons.horizontal_rule_rounded,
                          color: KColors.whiteText,
                        ),
                      ),
                    ),
                    IconButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: KColors.highlight,
                      ),
                      onPressed: widget.applyOperators,
                      icon: Icon(
                        Symbols.equal_rounded,
                        color: KColors.whiteText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
                errorStyle: KTextStyles.medium12.copyWith(
                  color: KColors.whiteText,
                ),
                contentPadding: EdgeInsets.fromLTRB(0, 8, 0, 0),
              ),
              style: KTextStyles.regular36,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                TextInputFormatter.withFunction((oldValue, newValue) {
                  return RegExp(
                        r'^\d*\.?\d{0,2}([+\-×/]\d*\.?\d{0,2})*$',
                      ).hasMatch(newValue.text)
                      ? newValue
                      : oldValue;
                }),
              ],
              onChanged: widget.onChanged,
            ),
          ),
        ),
      ),
    );
  }
}
