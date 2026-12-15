import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class DialogSheet extends StatelessWidget {
  const DialogSheet({super.key});

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: () => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(8),
        children: [
          ListTile(
            leading: const Icon(Symbols.share_rounded),
            title: const Text('Share'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Symbols.download_rounded),
            title: const Text('Download'),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    ),
    child: const Text('Open options'),
  );
}
