import 'package:amil_ui/amil_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../catalog/columns.dart';
import '../catalog/entry.dart';
import '../catalog/example_card.dart';
import '../catalog/page_frame.dart';
import '../entries.dart';

/// Lista e detalhe lado a lado quando cabem, e uma tela de cada vez abaixo disso.
class ComponentsPage extends StatelessWidget {
  const ComponentsPage({this.selected, super.key});

  final String? selected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        _build(context, wide: constraints.maxWidth >= 720),
  );

  Widget _build(BuildContext context, {required bool wide}) {
    final entry = selected == null
        ? (wide ? entries.first : null)
        : entries.where((entry) => entry.id == selected).firstOrNull;

    if (!wide) {
      if (selected == null) {
        return PageFrame(
          title: 'Components',
          description:
              '${entries.length} Flutter components with the theme you are creating.',
          children: const [_EntryList()],
        );
      }
      return _Detail(entry, showBack: true);
    }
    final padding = MediaQuery.paddingOf(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 208,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              $space3.resolve(context),
              $space6.resolve(context) + padding.top,
              0,
              $space6.resolve(context),
            ),
            child: _EntryList(selected: entry?.id),
          ),
        ),
        Expanded(child: _Detail(entry, showBack: false)),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.entry, {required this.showBack});

  final Entry? entry;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final back = TextButton.icon(
      label: const Text('Components'),
      icon: const Icon(Symbols.arrow_back_rounded),
      onPressed: () => context.go('/components'),
    );
    final entry = this.entry;
    if (entry == null) {
      return PageFrame(
        title: 'Component not found',
        description: 'Pick another one from the list.',
        leading: back,
        children: const [],
      );
    }
    return PageFrame(
      key: ValueKey(entry.id),
      title: entry.name,
      description: entry.description,
      leading: showBack ? back : null,
      maxWidth: 1200,
      children: [
        Columns(
          minWidth: 440,
          maxColumns: 2,
          spacing: 32,
          children: [
            for (final example in entry.examples)
              ExampleCard(example, key: ValueKey(example.file)),
          ],
        ),
      ],
    );
  }
}

class _EntryList extends StatelessWidget {
  const _EntryList({this.selected});

  final String? selected;

  @override
  Widget build(BuildContext context) => Columns(
    minWidth: 220,
    maxColumns: 3,
    spacing: 24,
    children: [
      for (final group in EntryGroup.values)
        if (entries.where((entry) => entry.group == group).toList()
            case final items when items.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.all($space2.resolve(context)),
                child: Text(
                  group.label,
                  style: $caption
                      .resolve(context)
                      .copyWith(color: $mutedForeground.resolve(context)),
                ),
              ),
              for (final entry in items)
                _EntryLink(entry, selected: entry.id == selected),
            ],
          ),
    ],
  );
}

class _EntryLink extends StatelessWidget {
  const _EntryLink(this.entry, {required this.selected});

  final Entry entry;
  final bool selected;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(entry.name),
    selected: selected,
    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
    onTap: () => context.go('/components/${entry.id}'),
  );
}
