import 'package:ez_expense/constants/colors.dart';
import 'package:ez_expense/constants/page_paddings.dart';
import 'package:ez_expense/constants/text_styles.dart';
import 'package:ez_expense/pages/home_page.dart';
import 'package:flutter/material.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: NavigationDrawer(
        // MARK: temp destinations
        children: [
          _NavigationDrawerHeader(),
          NavigationDrawerDestination(
            icon: Icon(Icons.home_rounded),
            label: Text("Home"),
          ),
          NavigationDrawerDestination(
            icon: Icon(Icons.temple_hindu),
            label: Text("Expenses"),
          ),
        ],
      ),
      body: HomePage(),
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
          // TODO: open profile page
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
                  color: KColors.grayLightText,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                "usermail@service.com",
                style: KTextStyles.regular10.copyWith(
                  color: KColors.grayLightText,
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
