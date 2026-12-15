import 'package:amil_ui/amil_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class NavigationPanelExample extends StatefulWidget {
  const NavigationPanelExample({super.key});

  @override
  State<NavigationPanelExample> createState() => _NavigationPanelExampleState();
}

class _NavigationPanelExampleState extends State<NavigationPanelExample> {
  static const _items = [
    AmilNavItem(label: 'Home', icon: Symbols.home_rounded),
    AmilNavItem(label: 'Calendar', icon: Symbols.calendar_month_rounded),
    AmilNavItem(label: 'Profile', icon: Symbols.person_rounded),
  ];

  int _selected = 0;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: SizedBox(width: 1024, height: 400, child: _navigation(context)),
  );

  Widget _navigation(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    // A moldura não encosta nas bordas da tela, então descarta o recuo dela.
    child: MediaQuery(
      data: MediaQuery.of(context).copyWith(padding: EdgeInsets.zero),
      child: AmilNavigation(
        items: _items,
        selected: _selected,
        onSelect: (index) => setState(() => _selected = index),
        child: ListView(
          key: ValueKey(_selected),
          children: [
            for (var i = 1; i <= 12; i++)
              Padding(
                padding: EdgeInsets.all(16),
                child: Text('${_items[_selected].label}, item $i'),
              ),
          ],
        ),
      ),
    ),
  );
}
