import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class MenuBasic extends StatelessWidget {
  const MenuBasic({super.key});

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [
      MenuItemButton(
        leadingIcon: const Icon(Symbols.edit_rounded),
        onPressed: () {},
        child: const Text('Edit'),
      ),
      const MenuItemButton(
        leadingIcon: Icon(Symbols.archive_rounded),
        child: Text('Archive'),
      ),
      MenuItemButton(
        leadingIcon: Icon(
          Symbols.delete_rounded,
          color: Theme.of(context).colorScheme.error,
        ),
        onPressed: () {},
        child: Text(
          'Delete',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
    ],
    builder: (context, menu, _) => OutlinedButton(
      onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      child: const Text('Actions'),
    ),
  );
}
