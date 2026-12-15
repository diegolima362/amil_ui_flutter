import '../catalog/entry.dart';
import '../examples/accordion_basic.dart';

const accordionEntry = Entry(
  id: 'accordion',
  name: 'Accordion',
  description: 'ExpansionTile. Hides details not everyone needs to read.',
  group: EntryGroup.content,
  examples: [
    Example(
      title: 'Basic',
      file: 'accordion_basic.dart',
      child: AccordionBasic(),
    ),
  ],
);
