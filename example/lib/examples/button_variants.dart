import 'package:amil_ui/amil_ui.dart';
import 'package:material_ui/material_ui.dart';

class ButtonVariants extends StatelessWidget {
  const ButtonVariants({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Wrap(
      spacing: context.space(2),
      runSpacing: context.space(2),
      children: [
        FilledButton(onPressed: () {}, child: const Text('Primary')),
        FilledButton.tonal(onPressed: () {}, child: const Text('Secondary')),
        OutlinedButton(onPressed: () {}, child: const Text('Outline')),
        TextButton(onPressed: () {}, child: const Text('Text')),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: () {},
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
