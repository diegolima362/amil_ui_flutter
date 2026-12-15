import '../catalog/entry.dart';
import '../examples/card_actions.dart';
import '../examples/card_basic.dart';
import '../examples/card_metric.dart';

const cardEntry = Entry(
  id: 'card',
  name: 'Card',
  description: 'Groups information and actions about one subject.',
  group: EntryGroup.content,
  examples: [
    Example(title: 'Basic', file: 'card_basic.dart', child: CardBasic()),
    Example(
      title: 'With actions',
      description: 'The main action sits on the right.',
      file: 'card_actions.dart',
      child: CardActions(),
    ),
    Example(title: 'Key number', file: 'card_metric.dart', child: CardMetric()),
  ],
);
