import 'package:amil_ui/amil_ui.dart';
import 'package:material_ui/material_ui.dart';

class ButtonExpand extends StatelessWidget {
  const ButtonExpand({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.space(2),
      children: [
        FilledButton(onPressed: () {}, child: const Text('Sign in')),
        OutlinedButton(onPressed: () {}, child: const Text('Create account')),
      ],
    ),
  );
}
