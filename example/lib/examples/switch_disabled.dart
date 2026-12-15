import 'package:material_ui/material_ui.dart';

class SwitchDisabled extends StatelessWidget {
  const SwitchDisabled({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SwitchListTile(
          title: Text('Automatic backup'),
          value: true,
          onChanged: null,
        ),
        SwitchListTile(
          title: Text('Airplane mode'),
          value: false,
          onChanged: null,
        ),
      ],
    ),
  );
}
