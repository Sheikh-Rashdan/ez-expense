import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_hero_tags.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/pages/categories/create_category_page.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:ez_expense/widgets/input/neutral_text_field.dart';
import 'package:ez_expense/widgets/input/primary_button.dart';
import 'package:ez_expense/widgets/layout/content_column.dart';
import 'package:material_ui/material_ui.dart';

class ViewCategoryPage extends StatefulWidget {
  const ViewCategoryPage({super.key});

  @override
  State<ViewCategoryPage> createState() => _ViewCategoryPageState();
}

class _ViewCategoryPageState extends State<ViewCategoryPage> {
  final TextEditingController _searchController = TextEditingController();

  String get searchText => _searchController.text.toLowerCase();

  @override
  void dispose() {
    super.dispose();
    _searchController.dispose();
  }

  void _onCreateCategoryPressed() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => CreateCategoryPage()));
  }

  void _onCategoryPressed(String categoryId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateCategoryPage(editingCategoryId: categoryId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Your Categories")),
      body: Padding(
        padding: EdgeInsetsGeometry.symmetric(
          horizontal: KPagePaddings.horizontalMargin,
          vertical: KPagePaddings.columnSpacing,
        ),
        child: ContentColumn(
          children: [
            WhiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NeutralTextField(
                    labelText: "Search",
                    prefixIconData: Icons.search_rounded,
                  ),
                  SizedBox(height: KPagePaddings.columnGroupedSpacing),
                  Text(
                    "Tap a category below to edit it",
                    style: KTextStyles.regular16.copyWith(
                      color: KColors.grayLightText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Hero(
              tag: KHeroTags.primaryCreateEditButton,
              child: PrimaryButton(
                label: Text("Create Category", style: KTextStyles.regular22),
                icon: Icon(
                  Icons.add_circle_rounded,
                  size: KTextStyles.regular22.fontSize,
                ),
                onPressed: _onCreateCategoryPressed,
                color: KColors.purpleSecondary2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
