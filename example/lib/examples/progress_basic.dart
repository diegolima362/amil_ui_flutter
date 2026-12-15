import 'package:material_ui/material_ui.dart';

class ProgressBasic extends StatelessWidget {
  const ProgressBasic({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 24,
      children: [
        LinearProgressIndicator(value: 0.6, semanticsLabel: 'File upload'),
        CircularProgressIndicator(semanticsLabel: 'Loading'),
      ],
    ),
  );
}
