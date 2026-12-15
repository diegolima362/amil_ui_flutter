import 'package:material_ui/material_ui.dart';

class SnackBarBasic extends StatelessWidget {
  const SnackBarBasic({super.key});

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Conversation archived.'),
        action: SnackBarAction(label: 'Undo', onPressed: () {}),
      ),
    ),
    child: const Text('Archive'),
  );
}
