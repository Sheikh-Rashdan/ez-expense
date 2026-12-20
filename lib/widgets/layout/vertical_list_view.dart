import 'package:material_ui/material_ui.dart';

class VerticalListView extends StatelessWidget {
  const VerticalListView({
    super.key,
    required this.height,
    required this.itemCount,
    required this.itemBuilder,
    this.separatorBuilder,
    this.padding = const EdgeInsets.symmetric(vertical: 10),
    this.shrinkWrap = false,
    this.addRepaintBoundaries = true,
  });

  final double height;
  final int itemCount;
  final Widget? Function(BuildContext context, int index) itemBuilder;
  final Widget Function(BuildContext context, int index)? separatorBuilder;
  final EdgeInsets padding;
  final bool shrinkWrap;
  final bool addRepaintBoundaries;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: height),
      child: ListView.separated(
        shrinkWrap: shrinkWrap,
        physics: BouncingScrollPhysics(),
        itemCount: itemCount,
        padding: padding,
        separatorBuilder:
            separatorBuilder ?? (context, index) => SizedBox.shrink(),
        itemBuilder: itemBuilder,
        addRepaintBoundaries: addRepaintBoundaries,
      ),
    );
  }
}
