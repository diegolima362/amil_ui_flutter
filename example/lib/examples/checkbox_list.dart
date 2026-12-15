import 'package:material_ui/material_ui.dart';

class CheckboxList extends StatefulWidget {
  const CheckboxList({super.key});

  @override
  State<CheckboxList> createState() => _CheckboxListState();
}

class _CheckboxListState extends State<CheckboxList> {
  final _selected = {'Email'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final channel in const ['Email', 'Text message', 'Phone call'])
          CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(channel),
            value: _selected.contains(channel),
            onChanged: (selected) => setState(
              () => selected!
                  ? _selected.add(channel)
                  : _selected.remove(channel),
            ),
          ),
      ],
    ),
  );
}
