import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/widgets/container/appbar_container.dart';
import 'package:ez_expense/widgets/layout/sliver_page_column.dart';
import 'package:material_ui/material_ui.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SliverPageColumn(
        title: "Settings",
        children: [
          AppbarContainer(
            topPadding: 4,
            bottomPadding: 16,
            child: Column(
              children: [
                CircleAvatar(radius: 64),
                SizedBox(height: 8),
                Text("Username", style: KTextStyles.regular22),
                Text("username@service.com", style: KTextStyles.regular12),
              ],
            ),
          ),
          SizedBox(height: KPagePaddings.columnSpacing),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(
              horizontal: KPagePaddings.horizontalMargin,
            ),
            child: Column(
              spacing: KPagePaddings.columnSpacing,
              children: [
              ],
            ),
          ),
          SizedBox(height: KPagePaddings.columnSpacing * 2),
        ],
      ),
    );
  }
}

class _SettingsListViewItem {
  final String label;
  final IconData iconData;
  final VoidCallback onTap;

  const _SettingsListViewItem({
    required this.label,
    required this.iconData,
    required this.onTap,
  });
}
