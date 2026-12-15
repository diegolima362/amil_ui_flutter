import 'package:material_ui/material_ui.dart';

class ButtonDisabled extends StatelessWidget {
  const ButtonDisabled({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      FilledButton(onPressed: null, child: Text('Save')),
      OutlinedButton(onPressed: null, child: Text('Cancel')),
    ],
  );
}
