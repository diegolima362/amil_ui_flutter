import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ListTileBasic extends StatelessWidget {
  const ListTileBasic({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const CircleAvatar(child: Text('HP')),
            title: const Text('Helena Prado'),
            subtitle: const Text('Cardiology'),
            trailing: const Icon(Symbols.chevron_right_rounded),
            onTap: () {},
          ),
          const Divider(),
          ListTile(
            leading: const CircleAvatar(child: Text('RM')),
            title: const Text('Rui Matos'),
            subtitle: const Text('Orthopedics'),
            trailing: const Icon(Symbols.chevron_right_rounded),
            onTap: () {},
          ),
        ],
      ),
    ),
  );
}
