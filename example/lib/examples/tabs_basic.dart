import 'package:material_ui/material_ui.dart';

class TabsBasic extends StatelessWidget {
  const TabsBasic({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const DefaultTabController(
      length: 3,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TabBar(
            tabs: [
              Tab(text: 'Summary'),
              Tab(text: 'Tests'),
              Tab(text: 'Notes'),
            ],
          ),
          SizedBox(
            height: 120,
            child: TabBarView(
              children: [
                Center(child: Text('Two appointments this month.')),
                Center(child: Text('No pending tests.')),
                Center(child: Text('No notes.')),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
