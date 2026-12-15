import 'package:material_ui/material_ui.dart';

class CheckboxDisabled extends StatelessWidget {
  const CheckboxDisabled({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CheckboxListTile(
          controlAffinity: ListTileControlAffinity.leading,
          title: Text('Security alerts'),
          value: true,
          onChanged: null,
        ),
        CheckboxListTile(
          controlAffinity: ListTileControlAffinity.leading,
          title: Text('Weekly report'),
          value: false,
          onChanged: null,
        ),
      ],
    ),
  );
}
