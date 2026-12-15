import 'package:amil_ui/amil_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ButtonIcon extends StatelessWidget {
  const ButtonIcon({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: context.space(2),
    runSpacing: context.space(2),
    children: [
      FilledButton.icon(
        onPressed: () {},
        icon: const Icon(Symbols.add_rounded),
        label: const Text('New record'),
      ),
      OutlinedButton.icon(
        onPressed: () {},
        icon: const Icon(Symbols.download_rounded),
        label: const Text('Export'),
      ),
      IconButton(
        onPressed: () {},
        icon: const Icon(Symbols.more_vert_rounded),
        tooltip: 'More actions',
      ),
    ],
  );
}
