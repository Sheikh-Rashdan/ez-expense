import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/widgets/layout/content_column.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class GraphPage extends StatelessWidget {
  const GraphPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Graphs")),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: KPagePaddings.horizontalMargin,
          vertical: KPagePaddings.columnSpacing,
        ),
        child: ContentColumn(children: []),
      ),
    );
  }
}

