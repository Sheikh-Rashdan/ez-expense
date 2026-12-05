import 'package:ez_expense/constants/colors.dart';
import 'package:ez_expense/constants/page_paddings.dart';
import 'package:ez_expense/constants/text_styles.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:ez_expense/widgets/input/primary_button.dart';
import 'package:ez_expense/widgets/layout/content_column.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CreateCategoryPage extends StatefulWidget {
  const CreateCategoryPage({super.key, this.isEditing = false});

  final bool isEditing;

  @override
  State<CreateCategoryPage> createState() => _CreateCategoryPageState();
}

class _CreateCategoryPageState extends State<CreateCategoryPage> {
  final TextEditingController _nameController = TextEditingController();
  bool categorySpendingRatioSet = false;
  double categorySpendingRatio = 0;
  int categoryColorIndex = 0;
  int categoryIconIndex = 0;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _onCategorySpendingRatioCheckboxPressed() {
    setState(() {
      categorySpendingRatioSet = !categorySpendingRatioSet;
    });
  }

  void _onCategorySpendingRatioSliderChange(double value) {
    setState(() {
      categorySpendingRatio = value;
    });
  }

  void _onCategoryColorGridPressed(int index) {
    setState(() {
      categoryColorIndex = index;
    });
  }

  void _onCategoryIconGridPressed(int index) {
    setState(() {
      categoryIconIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.isEditing ? "Edit" : "Create"} Category"),
      ),
      body: Padding(
        padding: EdgeInsetsGeometry.symmetric(
          horizontal: KPagePaddings.horizontalMargin,
          vertical: KPagePaddings.columnSpacing,
        ),
        child: ContentColumn(
          children: [
            WhiteCard(
              child: Column(
                spacing: KPagePaddings.columnGroupedSpacing,
                children: [
                  _NameTextField(nameController: _nameController),
                  _CategorySpendingCard(
                    categorySpendingRatioSet: categorySpendingRatioSet,
                    categorySpendingRatio: categorySpendingRatio,
                    onCategorySpendingRatioCheckboxClick:
                        _onCategorySpendingRatioCheckboxPressed,
                    onCategorySpendingRatioSliderChange:
                        _onCategorySpendingRatioSliderChange,
                  ),
                ],
              ),
            ),
            _LabelledWhiteCard(
              labelString: "Color",
              itemBuilder: (context, index) {
                bool selected = index == 2;
                return Container(
                  margin: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: selected
                        ? Border.all(color: KColors.highlight, width: 3.5)
                        : null,
                    color: Colors.pink,
                  ),
                  child: selected
                      ? Icon(
                          Icons.check_rounded,
                          size: KTextStyles.regular36.fontSize,
                        )
                      : null,
                );
              },
            ),
            _LabelledWhiteCard(
              labelString: "Icon",
              itemBuilder: (context, index) {
                bool selected = index == 5;
                return Container(
                  margin: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: selected
                        ? Border.all(color: KColors.highlight, width: 3.5)
                        : null,
                    color: selected ? Colors.pink : KColors.grayLight,
                  ),
                  child: Icon(
                    Icons.forum_outlined,
                    size: KTextStyles.regular36.fontSize,
                    color: selected ? KColors.whiteText : KColors.grayLightText,
                  ),
                );
              },
            ),
            PrimaryButton(
              label: Text(
                "${widget.isEditing ? "Edit" : "Create"} Category",
                style: KTextStyles.regular22,
              ),
              icon: Icon(
                Icons.add_circle_rounded,
                size: KTextStyles.regular22.fontSize,
              ),
              onPressed: () {},
              color: KColors.purpleSecondary2,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategorySpendingCard extends StatelessWidget {
  const _CategorySpendingCard({
    required this.categorySpendingRatioSet,
    required this.categorySpendingRatio,
    required this.onCategorySpendingRatioCheckboxClick,
    required this.onCategorySpendingRatioSliderChange,
  });

  final bool categorySpendingRatioSet;
  final double categorySpendingRatio;
  final VoidCallback onCategorySpendingRatioCheckboxClick;
  final ValueChanged<double> onCategorySpendingRatioSliderChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: KColors.orangePrimary2,
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: onCategorySpendingRatioCheckboxClick,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Checkbox(
                  value: categorySpendingRatioSet,
                  onChanged: (bool? _) =>
                      onCategorySpendingRatioCheckboxClick(),
                  activeColor: KColors.orangePrimary1,
                ),
                Text(
                  "Set Category Spending Ratio",
                  style: KTextStyles.regular16,
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width / 5,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    "₹ ${(categorySpendingRatio * 3000).round()}",
                    style: KTextStyles.regular22.copyWith(
                      color: categorySpendingRatioSet
                          ? KColors.whiteText
                          : KColors.orangePrimary3,
                    ),
                  ),
                ),
              ),
              SliderTheme(
                data: Theme.of(context).sliderTheme.copyWith(
                  thumbShape: categorySpendingRatioSet
                      ? null
                      : SliderComponentShape.noThumb,
                ),
                child: Slider(
                  value: categorySpendingRatio,
                  onChanged: categorySpendingRatioSet
                      ? onCategorySpendingRatioSliderChange
                      : null,
                  thumbColor: KColors.whiteText,
                  activeColor: KColors.orangePrimary1,
                  inactiveColor: KColors.orangePrimary3,
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  divisions: 100,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LabelledWhiteCard extends StatelessWidget {
  const _LabelledWhiteCard({
    required this.labelString,
    required this.itemBuilder,
  });

  final String labelString;
  final Widget? Function(BuildContext, int) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: EdgeInsetsGeometry.only(top: 14),
          child: WhiteCard(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height / 6.4,
                  child: PageView.builder(
                    scrollBehavior: CupertinoScrollBehavior(),
                    itemCount: (20 / 10).toInt(),
                    itemBuilder: (context, outerIndex) => Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                      child: GridView.builder(
                        padding: EdgeInsets.zero,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                        ),
                        itemCount: 10,
                        itemBuilder: itemBuilder,
                        physics: NeverScrollableScrollPhysics(),
                        scrollDirection: Axis.horizontal,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16),
          padding: EdgeInsets.symmetric(horizontal: 24),
          decoration: ShapeDecoration(
            color: KColors.greenPrimary2,
            shape: StadiumBorder(),
          ),
          child: Text(labelString, style: KTextStyles.regular16),
        ),
      ],
    );
  }
}

class _NameTextField extends StatelessWidget {
  const _NameTextField({required this._nameController});

  final TextEditingController _nameController;

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder textFieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: KColors.grayLight, width: 1.5),
    );

    return TextField(
      controller: _nameController,
      style: KTextStyles.regular16.copyWith(color: KColors.grayLightText),
      decoration: InputDecoration(
        labelText: "Category Name",
        labelStyle: KTextStyles.regular16.copyWith(
          color: KColors.grayLightText,
        ),
        enabledBorder: textFieldBorder,
        focusedBorder: textFieldBorder,
      ),
    );
  }
}
