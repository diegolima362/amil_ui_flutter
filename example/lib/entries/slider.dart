import '../catalog/entry.dart';
import '../examples/slider_basic.dart';
import '../examples/slider_disabled.dart';
import '../examples/slider_divisions.dart';

const sliderEntry = Entry(
  id: 'slider',
  name: 'Slider',
  description: 'Slider. Use it when an approximate value is enough.',
  group: EntryGroup.forms,
  examples: [
    Example(title: 'Basic', file: 'slider_basic.dart', child: SliderBasic()),
    Example(
      title: 'With steps',
      description: 'The value moves in steps of 5 km.',
      file: 'slider_divisions.dart',
      child: SliderDivisions(),
    ),
    Example(
      title: 'Disabled',
      file: 'slider_disabled.dart',
      child: SliderDisabled(),
    ),
  ],
);
