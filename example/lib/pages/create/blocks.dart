import 'dart:math';

import 'package:amil_ui/amil_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../catalog/columns.dart';

/// Trechos de tela reais, em quantas colunas couberem.
class Blocks extends StatelessWidget {
  const Blocks({super.key});

  static const _blocks = [
    Visits(),
    _Booking(),
    Specialties(),
    _Balance(),
    _Team(),
    _Notifications(),
    _Plan(),
    _Upload(),
    _Delete(),
  ];

  @override
  Widget build(BuildContext context) =>
      const Columns(minWidth: 280, children: _blocks);
}

class Block extends StatelessWidget {
  const Block({
    super.key,
    required this.children,
    this.title,
    this.description,
  });

  final String? title;
  final String? description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(context.space(5)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.space(4),
          children: [
            if (title case final title?)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: context.space(1),
                children: [
                  Text(title, style: theme.textTheme.titleLarge),
                  if (description case final description?)
                    Text(
                      description,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ...children,
          ],
        ),
      ),
    );
  }
}

class Visits extends StatelessWidget {
  const Visits({super.key});

  static const _months = {
    'Dec': 62,
    'Jan': 86,
    'Feb': 70,
    'Mar': 101,
    'Apr': 58,
    'May': 110,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = Radius.circular(min($radiusSm.resolve(context).x, 8));
    return Block(
      title: 'Visits',
      description: 'Last 6 months',
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: context.space(2),
          children: [
            for (final MapEntry(key: month, value: visits) in _months.entries)
              Expanded(
                child: Column(
                  spacing: context.space(1),
                  children: [
                    Text('$visits', style: theme.textTheme.bodySmall),
                    Container(
                      height: visits.toDouble(),
                      decoration: BoxDecoration(
                        color: $chart3.resolve(context),
                        borderRadius: BorderRadius.vertical(top: radius),
                      ),
                    ),
                    Text(month, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
          ],
        ),
        FilledButton(onPressed: () {}, child: const Text('View report')),
      ],
    );
  }
}

class _Booking extends StatefulWidget {
  const _Booking();

  @override
  State<_Booking> createState() => _BookingState();
}

class _BookingState extends State<_Booking> {
  double _distance = 10;

  @override
  Widget build(BuildContext context) => Block(
    title: 'Book an appointment',
    description: 'Find a doctor near you.',
    children: [
      const DropdownMenu<String>(
        expandedInsets: EdgeInsets.zero,
        requestFocusOnTap: false,
        label: Text('Specialty'),
        initialSelection: 'cardiology',
        dropdownMenuEntries: [
          DropdownMenuEntry(value: 'cardiology', label: 'Cardiology'),
          DropdownMenuEntry(value: 'dermatology', label: 'Dermatology'),
          DropdownMenuEntry(value: 'orthopedics', label: 'Orthopedics'),
        ],
      ),
      Text('Within ${_distance.round()} km'),
      Slider(
        min: 5,
        max: 50,
        divisions: 9,
        value: _distance,
        label: '${_distance.round()} km',
        onChanged: (distance) => setState(() => _distance = distance),
      ),
      const TextField(
        minLines: 3,
        maxLines: 5,
        decoration: InputDecoration(
          labelText: 'Notes',
          alignLabelWithHint: true,
        ),
      ),
      FilledButton(onPressed: () {}, child: const Text('Search')),
    ],
  );
}

class _Balance extends StatelessWidget {
  const _Balance();

  @override
  Widget build(BuildContext context) => Block(
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: context.space(2),
        children: [
          Text(
            'Available balance',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Text(r'$1,280.00', style: Theme.of(context).textTheme.displaySmall),
          Wrap(
            spacing: context.space(2),
            runSpacing: context.space(2),
            children: [
              AmilBadge(
                label: 'Paid',
                tone: AmilTone.success,
                icon: Symbols.check_circle_rounded,
              ),
              AmilBadge(
                label: 'Due soon',
                tone: AmilTone.warning,
                icon: Symbols.schedule_rounded,
              ),
              AmilBadge(label: 'New', tone: AmilTone.primary),
            ],
          ),
        ],
      ),
      Wrap(
        spacing: context.space(2),
        runSpacing: context.space(2),
        children: [
          FilledButton(onPressed: () {}, child: const Text('Transfer')),
          FilledButton.tonal(onPressed: () {}, child: const Text('Statement')),
        ],
      ),
    ],
  );
}

class _Team extends StatelessWidget {
  const _Team();

  static const _people = {
    'Helena Prado': 'Cardiology',
    'Rui Matos': 'Orthopedics',
    'Lia Campos': 'Dermatology',
  };

  @override
  Widget build(BuildContext context) => Block(
    title: 'Team',
    children: [
      Column(
        children: [
          for (final MapEntry(key: name, value: role) in _people.entries)
            ListTile(
              contentPadding: EdgeInsets.symmetric(
                horizontal: context.space(2),
              ),
              leading: CircleAvatar(
                child: Text(name.split(' ').map((part) => part[0]).join()),
              ),
              title: Text(name),
              subtitle: Text(role),
              trailing: const Icon(Symbols.chevron_right_rounded),
              onTap: () {},
            ),
        ],
      ),
      OutlinedButton.icon(
        onPressed: () {},
        icon: const Icon(Symbols.add_rounded),
        label: const Text('Invite'),
      ),
    ],
  );
}

class _Notifications extends StatefulWidget {
  const _Notifications();

  @override
  State<_Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<_Notifications> {
  final _enabled = {'Reminders', 'Test results'};

  @override
  Widget build(BuildContext context) => Block(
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
  );
}

class _Plan extends StatefulWidget {
  const _Plan();

  @override
  State<_Plan> createState() => _PlanState();
}

class _PlanState extends State<_Plan> {
  String _billing = 'monthly';
  String? _plan = 'full';
  bool _accepted = true;

  @override
  Widget build(BuildContext context) => Block(
    title: 'Choose a plan',
    children: [
      SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'monthly', label: Text('Monthly')),
          ButtonSegment(value: 'yearly', label: Text('Yearly')),
        ],
        selected: {_billing},
        onSelectionChanged: (selected) =>
            setState(() => _billing = selected.single),
      ),
      RadioGroup<String>(
        groupValue: _plan,
        onChanged: (plan) => setState(() => _plan = plan),
        child: Column(
          children: [
            RadioListTile(
              contentPadding: EdgeInsets.symmetric(
                horizontal: context.space(2),
              ),
              value: 'basic',
              title: const Text('Basic'),
              subtitle: const Text('Appointments only'),
            ),
            RadioListTile(
              contentPadding: EdgeInsets.symmetric(
                horizontal: context.space(2),
              ),
              value: 'full',
              title: const Text('Full'),
              subtitle: const Text('Appointments and tests'),
            ),
          ],
        ),
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: context.space(2)),
        controlAffinity: ListTileControlAffinity.leading,
        title: const Text('I accept the terms'),
        value: _accepted,
        onChanged: (accepted) => setState(() => _accepted = accepted!),
      ),
      FilledButton(
        onPressed: _accepted ? () {} : null,
        child: const Text('Subscribe'),
      ),
    ],
  );
}

class _Upload extends StatelessWidget {
  const _Upload();

  @override
  Widget build(BuildContext context) => const Block(
    title: 'Uploading results',
    description: '6 of 10 files',
    children: [LinearProgressIndicator(value: 0.6, semanticsLabel: 'Upload')],
  );
}

class _Delete extends StatelessWidget {
  const _Delete();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Block(
      title: 'Delete account',
      description: 'Your data is removed after 30 days.',
      children: [
        const TextField(
          decoration: InputDecoration(
            labelText: 'Email',
            errorText: 'Enter the email of this account.',
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: () {},
          child: const Text('Delete'),
        ),
      ],
    );
  }
}

/// Barra dividida nas cores de gráfico, com o valor escrito na legenda.
class Specialties extends StatelessWidget {
  const Specialties({super.key});

  static const _share = [
    (name: 'Cardiology', percent: 32, color: $chart1),
    (name: 'Orthopedics', percent: 26, color: $chart2),
    (name: 'Dermatology', percent: 19, color: $chart3),
    (name: 'Pediatrics', percent: 14, color: $chart4),
    (name: 'Other', percent: 9, color: $chart5),
  ];

  @override
  Widget build(BuildContext context) => Block(
    title: 'By specialty',
    children: [
      ClipRRect(
        borderRadius: BorderRadius.all($radiusSm.resolve(context)),
        child: SizedBox(
          height: 24,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 2,
            children: [
              for (final item in _share)
                Expanded(
                  flex: item.percent,
                  child: ColoredBox(color: item.color.resolve(context)),
                ),
            ],
          ),
        ),
      ),
      Column(
        spacing: context.space(2),
        children: [
          for (final item in _share)
            Row(
              spacing: context.space(2),
              children: [
                Icon(
                  Icons.circle,
                  size: 12,
                  color: item.color.resolve(context),
                ),
                Expanded(child: Text(item.name)),
                Text('${item.percent}%'),
              ],
            ),
        ],
      ),
    ],
  );
}
