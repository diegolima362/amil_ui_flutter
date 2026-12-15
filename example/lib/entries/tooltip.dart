import '../catalog/entry.dart';
import '../examples/tooltip_basic.dart';

const tooltipEntry = Entry(
  id: 'tooltip',
  name: 'Tooltip',
  description: 'Tooltip. Explains an icon-only button.',
  group: EntryGroup.overlays,
  examples: [
    Example(
      title: 'Basic',
      description: 'Hover, or press and hold.',
      file: 'tooltip_basic.dart',
      child: TooltipBasic(),
    ),
  ],
);
