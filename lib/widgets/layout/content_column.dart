import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class ContentColumn extends StatelessWidget {
  const ContentColumn({super.key, required this.children, this.controller});

  final List<Widget> children;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      clipBehavior: Clip.none,
      physics: BouncingScrollPhysics(),
      controller: controller,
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
