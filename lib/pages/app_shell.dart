import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_information.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/pages/categories/view_category_page.dart';
import 'package:ez_expense/pages/expenses/view_expense_page.dart';
import 'package:ez_expense/pages/home_page.dart';
import 'package:ez_expense/pages/settings_page.dart';
import 'package:ez_expense/providers/settings_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: NavigationDrawer(
        backgroundColor: context.kColors.card,
        header: _NavigationDrawerHeader(),
        footer: _NavigationDrawerFooter(),
        children: [
          SizedBox(height: 4),
          _NavigationDrawerButton(
            destinationName: "Home",
            destinationIconData: Icons.home_rounded,
            selected: true,
          ),
          _NavigationDrawerButton(
            destinationName: "Expenses",
            destinationIconData: Icons.wallet_rounded,
            pageBuilder: (context) => ViewExpensePage(),
            selected: false,
          ),
          _NavigationDrawerButton(
            destinationName: "Categories",
            destinationIconData: Icons.grid_view_rounded,
            pageBuilder: (context) => ViewCategoryPage(),
            selected: false,
          ),
          _NavigationDrawerButton(
            destinationName: "Settings",
            destinationIconData: Icons.settings_rounded,
            pageBuilder: (context) => SettingsPage(),
            selected: false,
          ),
        ],
      ),
      body: HomePage(),
    );
  }
}

class _NavigationDrawerButton extends StatelessWidget {
  const _NavigationDrawerButton({
    required this.destinationName,
    required this.destinationIconData,
    this.pageBuilder,
    required this.selected,
  });

  final String destinationName;
  final IconData destinationIconData;
  final WidgetBuilder? pageBuilder;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsGeometry.symmetric(horizontal: 20, vertical: 4),
      child: InkWell(
        onTap: () {
          Navigator.of(context).pop();
          if (pageBuilder != null) {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: pageBuilder!));
          }
        },
        customBorder: StadiumBorder(),
        child: Container(
          padding: EdgeInsetsGeometry.symmetric(vertical: 12, horizontal: 16),
          decoration: ShapeDecoration(
            color: selected ? KColors.greenPrimary2 : null,
            shape: StadiumBorder(
              side: BorderSide(
                width: selected ? 4 : 2,
                color: selected ? KColors.highlight : context.kColors.gray,
              ),
            ),
          ),
          child: Row(
            spacing: 12,
            children: [
              Icon(
                destinationIconData,
                size: KTextStyles.regular22.fontSize,
                color: selected ? KColors.whiteText : context.kColors.grayText,
              ),
              Text(
                destinationName,
                style: KTextStyles.medium16.copyWith(
                  color: selected
                      ? KColors.whiteText
                      : context.kColors.grayText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigationDrawerFooter extends StatelessWidget {
  const _NavigationDrawerFooter();

  void _onContactDevPressed(String version) async {
    await launchUrl(
      Uri.parse(
        "mailto:${KInformation.devEmailid}?subject=\"My thoughts on EzExpense v.$version\"",
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SettingsProvider settingsProvider = context.read<SettingsProvider>();

    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                spacing: 4,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    settingsProvider.isDarkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: context.kColors.grayText,
                  ),
                  SwitchTheme(
                    data: Theme.of(context).switchTheme.copyWith(
                      thumbColor: WidgetStateColor.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return KColors.whiteText;
                        }
                        return context.kColors.grayText;
                      }),
                      trackColor: WidgetStateColor.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return KColors.greenPrimary2;
                        }
                        return context.kColors.gray;
                      }),
                    ),
                    child: Switch(
                      value: settingsProvider.isDarkMode,
                      onChanged: (_) => settingsProvider.toggleDarkMode(),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              if (snapshot.hasData)
                Text(
                  "EzExpense v.${snapshot.data!.version}",
                  style: KTextStyles.medium16.copyWith(
                    color: context.kColors.grayText,
                  ),
                ),
              GestureDetector(
                onTap: () => _onContactDevPressed(snapshot.data!.version),
                child: Text(
                  "Contact Developer",
                  style: KTextStyles.regular10.copyWith(
                    color: context.kColors.grayText,
                  ),
                ),
              ),
              SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

class _NavigationDrawerHeader extends StatelessWidget {
  const _NavigationDrawerHeader();

  @override
  Widget build(BuildContext context) {
    return DrawerHeader(
      child: Column(
        spacing: KPagePaddings.columnGroupedSpacing,
        children: [
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: ShapeDecoration(
                shape: StadiumBorder(),
                color: KColors.purpleSecondary3,
              ),
              child: CircleAvatar(
                radius: 36,
                foregroundImage: NetworkImage(
                  r"https://plus.unsplash.com/premium_photo-1664474619075-644dd191935f?fm=jpg&q=60&w=3000&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8aW1hZ2V8ZW58MHx8MHx8fDA%3D",
                ),
              ),
            ),
          ),
          Column(
            children: [
              Text(
                "User Name",
                style: KTextStyles.regular16.copyWith(
                  color: context.kColors.grayText,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                "usermail@service.com",
                style: KTextStyles.regular10.copyWith(
                  color: context.kColors.grayText,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
