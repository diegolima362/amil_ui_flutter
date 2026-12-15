import '../catalog/entry.dart';
import '../examples/progress_basic.dart';

const progressEntry = Entry(
  id: 'progress',
  name: 'Progress',
  description: 'LinearProgressIndicator and CircularProgressIndicator. Show that something is in progress.',
  group: EntryGroup.feedback,
  examples: [
    Example(
      title: 'Bar and circle',
      file: 'progress_basic.dart',
      child: ProgressBasic(),
    ),
  ],
);
