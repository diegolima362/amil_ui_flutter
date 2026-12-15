import '../catalog/entry.dart';
import '../examples/segmented_basic.dart';
import '../examples/segmented_multiple.dart';

const segmentedEntry = Entry(
  id: 'segmented',
  name: 'Segmented button',
  description: 'SegmentedButton. Switches between two to five short options.',
  group: EntryGroup.forms,
  examples: [
    Example(
      title: 'Basic',
      file: 'segmented_basic.dart',
      child: SegmentedBasic(),
    ),
    Example(
      title: 'Multiple choice',
      file: 'segmented_multiple.dart',
      child: SegmentedMultiple(),
    ),
  ],
);
