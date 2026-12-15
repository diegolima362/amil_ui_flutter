import 'package:material_ui/material_ui.dart';

class RadioGroupDisabled extends StatelessWidget {
  const RadioGroupDisabled({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: RadioGroup<String>(
      groupValue: 'basic',
      onChanged: (_) {},
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RadioListTile(value: 'basic', enabled: false, title: Text('Basic')),
          RadioListTile(value: 'full', enabled: false, title: Text('Full')),
        ],
      ),
    ),
  );
}
