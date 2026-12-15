import '../catalog/entry.dart';
import '../examples/snack_bar_basic.dart';

const snackBarEntry = Entry(
  id: 'snack-bar',
  name: 'Snackbar',
  description: 'SnackBar. Confirms an action without interrupting.',
  group: EntryGroup.feedback,
  examples: [
    Example(
      title: 'With action',
      file: 'snack_bar_basic.dart',
      child: SnackBarBasic(),
    ),
  ],
);
