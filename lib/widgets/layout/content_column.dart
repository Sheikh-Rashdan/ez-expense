import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:flutter/cupertino.dart';

class ContentColumn extends StatelessWidget {
  const ContentColumn({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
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
          children: children,
        ),
      ),
    );
  }
}
