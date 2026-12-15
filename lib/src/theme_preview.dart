import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'amil_scope.dart';
import 'amil_theme.dart';
import 'components/badge.dart';
import 'components/glass.dart';
import 'spacing.dart';
import 'tokens.g.dart';

/// Um tema pronto, com nome e a ideia por trás dele.
class const AmilPreset({
  required final String name,
  required final String description,
  required final AmilTheme theme,
});

/// Tema em teste, que vale por cima do `theme` de todo [AmilScope].
///
/// Nulo devolve o tema do app. Não tem efeito na versão publicada.
final amilThemePreview = ValueNotifier<AmilTheme?>(null);

/// Abre um seletor de temas por cima do app. Ao tocar em um, o app inteiro muda
/// na hora.
///
/// É uma ferramenta de desenvolvimento: na versão publicada, não faz nada.
Future<void> showAmilThemes(
  BuildContext context, {
  required List<AmilPreset> themes,
}) async {
  if (kReleaseMode) return;
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    // Sem escurecer, para o app mostrar a mudança.
    barrierColor: const Color(0x00000000),
    backgroundColor: const Color(0x00000000),
    elevation: 0,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.45,
    ),
    builder: (context) => _ThemeSheet(themes),
  );
}

class const _ThemeSheet(final List<AmilPreset> themes) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => AmilGlass(
    borderRadius: .vertical(top: $radiusXl.resolve(context) * 1.5),
    child: ValueListenableBuilder(
      valueListenable: amilThemePreview,
      builder: (context, current, _) => Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          Padding(
            padding: .fromLTRB(
              context.space(4),
              context.space(3),
              context.space(2),
              context.space(2),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Try a theme',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton(
                  onPressed: current == null
                      ? null
                      : () => amilThemePreview.value = null,
                  child: const Text('App theme'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: .fromLTRB(
                context.space(4),
                0,
                context.space(4),
                context.space(4) + MediaQuery.paddingOf(context).bottom,
              ),
              child: AmilThemeGallery(
                themes: themes,
                selected: themes
                    .where((preset) => preset.theme == current)
                    .firstOrNull,
                onSelect: (preset) => amilThemePreview.value = preset.theme,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Grade de temas, cada um com a miniatura de uma tela feita com ele.
class const AmilThemeGallery({
  required final List<AmilPreset> themes,
  required final ValueChanged<AmilPreset> onSelect,
  final AmilPreset? selected,
  final double tileWidth = 220,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final gap = context.space(3);
      final columns = ((constraints.maxWidth + gap) / (tileWidth + gap))
          .ceil()
          .clamp(1, themes.length);
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final preset in themes)
            SizedBox(
              width: width.floorToDouble(),
              child: _Tile(
                preset,
                selected: preset == selected,
                onTap: () => onSelect(preset),
              ),
            ),
        ],
      );
    },
  );
}

class const _Tile(
  final AmilPreset preset, {
  required final bool selected,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final shape = AmilSurfaceStyle.cornerOf(context).border(
      .all($radiusLg.resolve(context)),
      BorderSide(
        width: selected ? 2 : 1,
        color: selected ? $ring.resolve(context) : colors.outlineVariant,
      ),
    );
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: colors.surfaceContainerLowest,
        shape: shape,
        clipBehavior: .antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: AmilThemeThumbnail(preset.theme),
              ),
              Padding(
                padding: .all(context.space(3)),
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(preset.name, style: text.titleSmall),
                    Text(
                      preset.description,
                      style: text.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Uma tela pequena montada com os widgets nativos e [theme].
class const AmilThemeThumbnail(final AmilTheme theme, {super.key})
    extends StatelessWidget {
  static const _size = Size(360, 270);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ExcludeFocus(
      child: IgnorePointer(
        child: FittedBox(
          fit: .cover,
          alignment: .topCenter,
          child: SizedBox.fromSize(
            size: _size,
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(size: _size, padding: .zero, textScaler: .noScaling),
              child: AmilScope(
                theme: theme,
                brightness: Theme.of(context).brightness,
                touch: false,
                followsPreview: false,
                child: Builder(
                  builder: (context) => ColoredBox(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: const _Screen(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class const _Screen() extends StatelessWidget {
  static const _bars = [0.5, 0.8, 0.62, 1.0, 0.7];
  static const _charts = [$chart1, $chart2, $chart3, $chart4, $chart5];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      type: .transparency,
      child: Padding(
        padding: const .all(16),
        child: Column(
          crossAxisAlignment: .start,
          spacing: 12,
          children: [
            Text('Good morning', style: text.headlineMedium, maxLines: 1),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const .all(14),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    spacing: 10,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Visits',
                              style: text.titleMedium,
                              maxLines: 1,
                            ),
                          ),
                          const AmilBadge(label: 'New'),
                        ],
                      ),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: .end,
                          spacing: 8,
                          children: [
                            for (final (index, height) in _bars.indexed)
                              Expanded(
                                child: FractionallySizedBox(
                                  heightFactor: height,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: _charts[index].resolve(context),
                                      borderRadius: .vertical(
                                        top: $radiusSm.resolve(context),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Row(
                        spacing: 8,
                        children: [
                          FilledButton(
                            onPressed: () {},
                            child: const Text('Confirm'),
                          ),
                          OutlinedButton(
                            onPressed: () {},
                            child: const Text('Cancel'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
