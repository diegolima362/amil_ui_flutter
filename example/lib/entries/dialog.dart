import '../catalog/entry.dart';
import '../examples/dialog_confirm.dart';
import '../examples/dialog_sheet.dart';

const dialogEntry = Entry(
  id: 'dialog',
  name: 'Dialog',
  description: 'AlertDialog and bottom sheet. They interrupt the screen to ask for a decision.',
  group: EntryGroup.overlays,
  examples: [
    Example(
      title: 'Confirmation',
      description: 'Use it before an action that cannot be undone.',
      file: 'dialog_confirm.dart',
      child: DialogConfirm(),
    ),
    Example(
      title: 'Bottom sheet',
      description: 'For options on a phone.',
      file: 'dialog_sheet.dart',
      child: DialogSheet(),
    ),
  ],
);
