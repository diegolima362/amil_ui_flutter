import 'package:material_ui/material_ui.dart';

class TextFieldMultiline extends StatelessWidget {
  const TextFieldMultiline({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: const TextField(
      minLines: 4,
      maxLines: 8,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: 'Notes',
        hintText: 'Tell us what happened',
        alignLabelWithHint: true,
      ),
    ),
  );
}
