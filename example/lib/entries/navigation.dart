import '../catalog/entry.dart';
import '../examples/navigation_bar.dart';
import '../examples/navigation_panel.dart';

const navigationEntry = Entry(
  id: 'navigation',
  name: 'Navigation',
  description:
      'Leads to the main areas of the app. Its layout follows its own width.',
  group: EntryGroup.navigation,
  examples: [
    Example(
      title: 'Bar on phones',
      description: 'Up to 767 px. Scroll the list down to hide the bar, and up to bring it back.',
      file: 'navigation_bar.dart',
      child: NavigationBarExample(),
    ),
    Example(
      title: 'Panel on desktop',
      description: 'From 1024 px. Between 768 and 1023 px the panel narrows and the icon sits above the label. Scroll sideways to see the whole frame.',
      file: 'navigation_panel.dart',
      child: NavigationPanelExample(),
    ),
  ],
);
