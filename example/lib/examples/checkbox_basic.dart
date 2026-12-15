import 'package:material_ui/material_ui.dart';

class CheckboxBasic extends StatefulWidget {
  const CheckboxBasic({super.key});

  @override
  State<CheckboxBasic> createState() => _CheckboxBasicState();
}

class _CheckboxBasicState extends State<CheckboxBasic> {
  bool _accepted = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: CheckboxListTile(
      controlAffinity: ListTileControlAffinity.leading,
      title: const Text('I accept the terms of use'),
      value: _accepted,
      onChanged: (accepted) => setState(() => _accepted = accepted!),
    ),
  );
}
