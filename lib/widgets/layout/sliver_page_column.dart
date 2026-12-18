import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:material_ui/material_ui.dart';

class SliverPageColumn extends StatelessWidget {
  const SliverPageColumn({
    super.key,
    required this.title,
    required this.children,
    this.scrollable = true,
    this.color = KColors.greenPrimary1,
    this.showHamburgerMenu = false,
  });

  final String title;
  final List<Widget> children;
  final bool scrollable;
  final Color color;
  final bool showHamburgerMenu;

  void _onNavigationMenuPressed(BuildContext context) {
    if (!context.mounted) return;
    Scaffold.of(context).openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: scrollable
          ? const ClampingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      slivers: [
        SliverAppBar(
          title: Text(title),
          backgroundColor: color,
          leading: showHamburgerMenu
              ? IconButton(
                  onPressed: () => _onNavigationMenuPressed(context),
                  icon: Icon(
                    Icons.menu_rounded,
                    size: KTextStyles.regular28.fontSize,
                    shadows: [
                      Shadow(
                        offset: Offset(0, 1.5),
                        blurRadius: 2,
                        color: KColors.shadow,
                      ),
                    ],
                  ),
                )
              : null,
        ),
        SliverList(delegate: SliverChildListDelegate(children)),
      ],
    );
  }
}
