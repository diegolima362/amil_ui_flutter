import 'package:material_ui/material_ui.dart';

class RadioGroupBasic extends StatefulWidget {
  const RadioGroupBasic({super.key});

  @override
  State<RadioGroupBasic> createState() => _RadioGroupBasicState();
}

class _RadioGroupBasicState extends State<RadioGroupBasic> {
  String? _delivery = 'pickup';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: RadioGroup<String>(
      groupValue: _delivery,
      onChanged: (delivery) => setState(() => _delivery = delivery),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RadioListTile(value: 'pickup', title: Text('Pick up in store')),
          RadioListTile(
            value: 'standard',
            title: Text('Standard delivery'),
            subtitle: Text('Within 5 days'),
          ),
          RadioListTile(
            value: 'express',
            title: Text('Express delivery'),
            subtitle: Text('Next day'),
          ),
        ],
      ),
    ),
  );
}
