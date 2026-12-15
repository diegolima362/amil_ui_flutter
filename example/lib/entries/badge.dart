import '../catalog/entry.dart';
import '../examples/badge_icon.dart';
import '../examples/badge_tones.dart';

const badgeEntry = Entry(
  id: 'badge',
  name: 'Badge',
  description: 'Shows the status or category of an item in one or two words. Not tappable.',
  group: EntryGroup.content,
  examples: [
    Example(
      title: 'Tones',
      description: 'The text states the status. Color only helps you find it.',
      file: 'badge_tones.dart',
      child: BadgeTones(),
    ),
    Example(
      title: 'With icon',
      description:
          'The icon sets statuses apart for people who cannot tell the colors.',
      file: 'badge_icon.dart',
      child: BadgeIcon(),
    ),
  ],
);
