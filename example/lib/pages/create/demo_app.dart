import 'package:amil_ui/amil_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../catalog/columns.dart';
import 'blocks.dart';

/// App pequeno de clínica, para ver o tema em telas completas.
class DemoApp extends StatefulWidget {
  const DemoApp({super.key});

  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AmilNavigation(
      items: const [
        AmilNavItem(label: 'Home', icon: Symbols.home_rounded),
        AmilNavItem(label: 'Visits', icon: Symbols.calendar_month_rounded),
        AmilNavItem(label: 'Settings', icon: Symbols.settings_rounded),
      ],
      selected: _selected,
      onSelect: (index) => setState(() => _selected = index),
      child: switch (_selected) {
        0 => const _Home(),
        1 => const _Visits(),
        _ => const _Settings(),
      },
    ),
  );
}

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final gutter = $gutter.resolve(context);
    final padding = MediaQuery.paddingOf(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        gutter,
        padding.top + gutter,
        gutter,
        padding.bottom + gutter,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.space(6),
        children: [
          Text(title, style: Theme.of(context).textTheme.displaySmall),
          child,
        ],
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home();

  void _confirm(BuildContext context) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Visit confirmed.')));

  void _cancel(BuildContext context) => showDialog<void>(
    context: context,
    // Com o Navigator da raiz, o diálogo cobriria o criador inteiro.
    useRootNavigator: false,
    builder: (context) => AlertDialog(
      title: const Text('Cancel this visit?'),
      content: const Text('You can book again at any time.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Keep it'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel visit'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => _Page(
    title: 'Good morning, Ana',
    child: Columns(
      minWidth: 280,
      maxColumns: 3,
      children: [
        Block(
          title: 'Next visit',
          description: 'Dr. Helena Prado, cardiology',
          children: [
            const Text('Thursday, May 14, at 9:30'),
            Wrap(
              spacing: context.space(2),
              runSpacing: context.space(2),
              children: [
                FilledButton(
                  onPressed: () => _confirm(context),
                  child: const Text('Confirm'),
                ),
                FilledButton.tonal(
                  onPressed: () {},
                  child: const Text('Reschedule'),
                ),
                OutlinedButton(
                  onPressed: () => _cancel(context),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        ),
        const Visits(),
        const Specialties(),
      ],
    ),
  );
}

class _Visits extends StatefulWidget {
  const _Visits();

  @override
  State<_Visits> createState() => _VisitsState();
}

class _VisitsState extends State<_Visits> {
  static const _items = [
    (name: 'Helena Prado', role: 'Cardiology', date: 'May 14', paid: true),
    (name: 'Rui Matos', role: 'Orthopedics', date: 'May 21', paid: false),
    (name: 'Lia Campos', role: 'Dermatology', date: 'Jun 2', paid: true),
    (name: 'Otto Reis', role: 'Pediatrics', date: 'Jun 9', paid: true),
  ];

  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final item = _items[_selected];
    return _Page(
      title: 'Visits',
      // Lista e detalhe ficam lado a lado quando há espaço.
      child: Columns(
        minWidth: 320,
        maxColumns: 2,
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (index, item) in _items.indexed)
                  ListTile(
                    selected: index == _selected,
                    leading: CircleAvatar(child: Text(item.name[0])),
                    title: Text(item.name),
                    subtitle: Text(item.role),
                    trailing: Text(item.date),
                    onTap: () => setState(() => _selected = index),
                  ),
              ],
            ),
          ),
          Block(
            title: item.name,
            description: '${item.role}, ${item.date}',
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: item.paid
                    ? const AmilBadge(
                        label: 'Paid',
                        tone: AmilTone.success,
                        icon: Symbols.check_circle_rounded,
                      )
                    : const AmilBadge(
                        label: 'Payment due',
                        tone: AmilTone.warning,
                        icon: Symbols.schedule_rounded,
                      ),
              ),
              const TextField(
                minLines: 3,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: 'Notes for the doctor',
                  alignLabelWithHint: true,
                ),
              ),
              FilledButton(onPressed: () {}, child: const Text('Save')),
            ],
          ),
        ],
      ),
    );
  }
}

class _Settings extends StatefulWidget {
  const _Settings();

  @override
  State<_Settings> createState() => _SettingsState();
}

class _SettingsState extends State<_Settings> {
  final _enabled = {'Reminders'};

  @override
  Widget build(BuildContext context) => _Page(
    title: 'Settings',
    child: Columns(
      minWidth: 320,
      maxColumns: 2,
      children: [
        const Block(
          title: 'Profile',
          children: [
            TextField(decoration: InputDecoration(labelText: 'Name')),
            TextField(decoration: InputDecoration(labelText: 'Email')),
          ],
        ),
        Block(
          title: 'Notifications',
          children: [
            Column(
              children: [
                for (final name in const ['Reminders', 'Test results', 'News'])
                  SwitchListTile(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: context.space(2),
                    ),
                    title: Text(name),
                    value: _enabled.contains(name),
                    onChanged: (on) => setState(
                      () => on ? _enabled.add(name) : _enabled.remove(name),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}
