import 'package:material_ui/material_ui.dart';

class DialogConfirm extends StatelessWidget {
  const DialogConfirm({super.key});

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: () => showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete report?'),
        content: const Text('The file cannot be recovered.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ),
    child: const Text('Delete report'),
  );
}
