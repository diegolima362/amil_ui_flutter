import 'dart:math';

import 'package:amil_ui/amil_ui.dart';
import 'package:amil_ui/creator.dart';
import 'package:amil_ui/themes.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mix/mix.dart';

import '../../catalog/code_block.dart';
import '../../catalog/color_picker.dart';
import '../../catalog/fonts.dart';
import '../../catalog/settings.dart';
import '../../catalog/swatches.dart';
import '../../catalog/theme_code.dart';

String _capitalize(String text) => text[0].toUpperCase() + text.substring(1);

/// As cores de um tema com a forma e a letra de outro.
void _shuffle(CatalogSettings settings) {
  final random = Random();
  AmilPreset pick() => amilPresets[1 + random.nextInt(amilPresets.length - 1)];
  settings.combine(colors: pick(), character: pick());
}

void _showCode(BuildContext context, CatalogSettings settings) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your design system'),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: context.space(3),
              children: [
                const Text('1. Use it at the top of the app'),
                const CodeBlock(usageCode),
                const Divider(),
                const Text('2. Save every token in lib/app_theme.dart'),
                CodeBlock(themeFile(settings)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );

/// Ações e botão que abre os controles, para quando não há painel ao lado.
class CreateToolbar extends StatelessWidget {
  const CreateToolbar({super.key});

  void _customize(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    // Por cima da barra de navegação do app.
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    // Sem escurecer, para a prévia mostrar a mudança.
    barrierColor: Colors.transparent,
    // Quem pinta o fundo é o AmilGlass, que muda de estilo com a folha aberta.
    backgroundColor: Colors.transparent,
    elevation: 0,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.6,
    ),
    builder: (context) => AmilGlass(
      borderRadius: BorderRadius.vertical(
        top: $radiusXl.resolve(context) * 1.5,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _DragHandle(),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom:
                    MediaQuery.viewInsetsOf(context).bottom +
                    MediaQuery.paddingOf(context).bottom,
              ),
              child: const CreateControls(),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final settings = CatalogSettings.of(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.space(4),
          context.space(2),
          context.space(4),
          0,
        ),
        child: Row(
          spacing: context.space(2),
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _customize(context),
                icon: const Icon(Symbols.tune_rounded),
                label: const Text(
                  'Customize',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            IconButton.outlined(
              onPressed: () => _shuffle(settings),
              icon: const Icon(Symbols.shuffle_rounded),
              tooltip: 'Shuffle',
            ),
            IconButton.outlined(
              onPressed: settings.reset,
              icon: const Icon(Symbols.restart_alt_rounded),
              tooltip: 'Reset',
            ),
            IconButton.outlined(
              onPressed: () => _showCode(context, settings),
              icon: const Icon(Symbols.code_rounded),
              tooltip: 'Get code',
            ),
          ],
        ),
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Close',
    onTap: () => Navigator.pop(context),
    child: SizedBox(
      width: double.infinity,
      height: 48,
      child: Center(
        child: Container(
          width: 36,
          height: 4,
          decoration: ShapeDecoration(
            color: $mutedForeground.resolve(context),
            shape: const StadiumBorder(),
          ),
        ),
      ),
    ),
  );
}

class CreateActions extends StatelessWidget {
  const CreateActions({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = CatalogSettings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.space(2),
      children: [
        FilledButton.icon(
          onPressed: () => _showCode(context, settings),
          icon: const Icon(Symbols.code_rounded),
          label: const Text('Get code'),
        ),
        Row(
          spacing: context.space(2),
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _shuffle(settings),
                child: const Text('Shuffle', maxLines: 1),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                onPressed: settings.reset,
                child: const Text('Reset', maxLines: 1),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// As opções do tema, do geral para o detalhe. Cada grupo mostra o valor em uso
/// no cabeçalho.
class CreateControls extends StatelessWidget {
  const CreateControls({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = CatalogSettings.of(context);
    final brightness = Theme.of(context).brightness;
    final tokens = settings.theme.colors(
      brightness,
      systemHighContrast: MediaQuery.highContrastOf(context),
    );
    final issues = contrastIssues(tokens);
    final changed = settings.light.length + settings.dark.length;
    final preset = amilPresets.where(settings.matches).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Section(
          'Presets',
          icon: Symbols.auto_awesome_rounded,
          summary: preset?.name ?? 'Custom',
          initiallyExpanded: true,
          children: [
            Wrap(
              spacing: context.space(2),
              runSpacing: context.space(2),
              children: [
                for (final item in amilPresets)
                  ChoiceChip(
                    avatar: ColorDot(
                      item.theme.colors(brightness)[$primary]! as Color,
                    ),
                    showCheckmark: false,
                    label: Text(item.name),
                    selected: item == preset,
                    onSelected: (_) => settings.apply(item),
                  ),
              ],
            ),
            OutlinedButton.icon(
              onPressed: () {
                // No celular, os controles estão numa folha.
                if (ModalRoute.of(context) is PopupRoute) {
                  Navigator.pop(context);
                }
                GoRouter.of(context).go('/gallery');
              },
              icon: const Icon(Symbols.grid_view_rounded),
              label: const Text('Open gallery'),
            ),
          ],
        ),
        _Section(
          'Vibe',
          icon: Symbols.mood_rounded,
          summary: _capitalize(settings.vibe.name),
          initiallyExpanded: true,
          children: [_VibePicker(settings, brightness: brightness)],
        ),
        _Section(
          'Colors',
          icon: Symbols.palette_rounded,
          summary:
              '${hexOf(tokens[$primary]! as Color)}, '
              '${_capitalize(settings.palette.name)}',
          initiallyExpanded: true,
          children: [
            _ColorControl(
              label: 'Primary',
              token: $primary,
              tokens: tokens,
              onChanged: (color) => settings.update(() {
                settings.brand = color == defaultBrand ? null : color;
                settings.clearToken($primary);
              }),
            ),
            _ColorControl(
              label: 'Secondary',
              token: $secondary,
              tokens: tokens,
              onChanged: (color) => settings.update(() {
                settings.secondary = color;
                settings.clearToken($secondary);
              }),
              onReset: settings.secondary == null
                  ? null
                  : () => settings.update(() => settings.secondary = null),
              resetLabel: 'Derive from primary',
            ),
            _EnumMenu(
              label: 'Harmony',
              helper: 'Color of links and charts',
              values: AmilPalette.values,
              value: settings.palette,
              onChanged: (value) => settings.update(() {
                settings.palette = value;
                settings.clearPreset();
              }),
            ),
            // Os outros vibes trazem os próprios fundos.
            if (!settings.vibe.tintsSurfaces)
              _EnumMenu(
                label: 'Grays',
                helper: 'Tint of backgrounds and text',
                values: AmilBase.values,
                value: settings.base,
                onChanged: (value) => settings.update(() {
                  settings.base = value;
                  settings.clearPreset();
                }),
              ),
          ],
        ),
        _Section(
          'Typography',
          icon: Symbols.text_fields_rounded,
          summary: {
            settings.titleFont ?? settings.font,
            settings.subtitleFont ?? settings.font,
            settings.font,
          }.map((font) => font?.label ?? 'Public Sans').join(', '),
          children: [
            _FontMenu(
              label: 'Title',
              fallback: 'Same as body',
              value: settings.titleFont,
              onChanged: (font) =>
                  settings.update(() => settings.titleFont = font),
            ),
            _FontMenu(
              label: 'Subtitle',
              fallback: 'Same as body',
              value: settings.subtitleFont,
              onChanged: (font) =>
                  settings.update(() => settings.subtitleFont = font),
            ),
            _FontMenu(
              label: 'Body',
              fallback: 'Public Sans',
              value: settings.font,
              onChanged: (font) => settings.update(() => settings.font = font),
            ),
            _SliderControl(
              'Title size',
              value: settings.titleType.scale,
              min: 0.8,
              max: 1.6,
              divisions: 16,
              format: (value) => '${formatNumber(value)}×',
              onChanged: (value) => settings.update(
                () => settings.titleType = AmilType(
                  weight: settings.titleType.weight,
                  letterSpacing: settings.titleType.letterSpacing,
                  scale: value,
                ),
              ),
            ),
            _SliderControl(
              'Title weight',
              value: (settings.titleType.weight ?? 600).toDouble(),
              min: 100,
              max: 900,
              divisions: 8,
              format: formatNumber,
              onChanged: (value) => settings.update(
                () => settings.titleType = AmilType(
                  weight: value.round(),
                  letterSpacing: settings.titleType.letterSpacing,
                  scale: settings.titleType.scale,
                ),
              ),
            ),
            _SliderControl(
              'Title letter spacing',
              value: settings.titleType.letterSpacing ?? -0.015,
              min: -0.05,
              max: 0.1,
              divisions: 30,
              format: (value) => '${formatNumber(value * 100)}%',
              onChanged: (value) => settings.update(
                () => settings.titleType = AmilType(
                  weight: settings.titleType.weight,
                  letterSpacing: value,
                  scale: settings.titleType.scale,
                ),
              ),
            ),
          ],
        ),
        _Section(
          'Spacing and size',
          icon: Symbols.space_dashboard_rounded,
          summary:
              '${_capitalize(settings.density.name)}, '
              '${formatNumber(settings.spacing)} px, '
              '${switch (settings.touch) {
                null => 'auto size',
                true => 'touch',
                false => 'mouse',
              }}',
          children: [
            _Control(
              'Density',
              SegmentedButton<AmilDensity>(
                showSelectedIcon: false,
                segments: [
                  for (final density in AmilDensity.values)
                    ButtonSegment(
                      value: density,
                      label: Text(_capitalize(density.name)),
                    ),
                ],
                selected: {settings.density},
                onSelectionChanged: (selected) =>
                    settings.update(() => settings.density = selected.single),
              ),
              helper: 'Touch targets never go below 48 px',
            ),
            _Control(
              'Spacing, ${formatNumber(settings.spacing)} px',
              Slider(
                min: 3,
                max: 6,
                divisions: 6,
                value: settings.spacing,
                label: formatNumber(settings.spacing),
                semanticFormatterCallback: (value) =>
                    '${formatNumber(value)} px',
                onChanged: (value) =>
                    settings.update(() => settings.spacing = value),
              ),
            ),
            _Control(
              'Control size',
              SegmentedButton<bool?>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: null, label: Text('Auto')),
                  ButtonSegment(value: false, label: Text('Mouse')),
                  ButtonSegment(value: true, label: Text('Touch')),
                ],
                selected: {settings.touch},
                onSelectionChanged: (selected) =>
                    settings.update(() => settings.touch = selected.single),
              ),
              helper: 'Preview only. Your app follows the device.',
            ),
          ],
        ),
        _Section(
          'Shape',
          icon: Symbols.rounded_corner_rounded,
          summary:
              '${_capitalize(settings.surface.name)}, '
              '${settings.corner.name} ${formatNumber(settings.radius)}, '
              '${_elevationLabel(settings.elevation)}',
          children: [
            _Control(
              'Surface',
              SegmentedButton<AmilSurface>(
                showSelectedIcon: false,
                segments: [
                  for (final surface in AmilSurface.values)
                    ButtonSegment(
                      value: surface,
                      label: Text(_capitalize(surface.name)),
                    ),
                ],
                selected: {settings.surface},
                onSelectionChanged: (selected) =>
                    settings.update(() => settings.surface = selected.single),
              ),
              helper: 'Adaptive is glass on iOS, solid elsewhere',
            ),
            _Control(
              'Corners',
              SegmentedButton<AmilCorner>(
                showSelectedIcon: false,
                segments: [
                  for (final corner in AmilCorner.values)
                    ButtonSegment(
                      value: corner,
                      label: Text(_capitalize(corner.name)),
                    ),
                ],
                selected: {settings.corner},
                onSelectionChanged: (selected) =>
                    settings.update(() => settings.corner = selected.single),
              ),
            ),
            _SliderControl(
              'Radius',
              value: settings.radius,
              max: 16,
              divisions: 16,
              format: (value) => '${formatNumber(value)} px',
              onChanged: (value) =>
                  settings.update(() => settings.radius = value),
            ),
            _Control(
              'Buttons and fields',
              SegmentedButton<double?>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: null, label: Text('Same')),
                  ButtonSegment(value: 0, label: Text('Square')),
                  ButtonSegment(value: 999, label: Text('Pill')),
                ],
                // O raio próprio de um tema pronto fica sem opção marcada.
                emptySelectionAllowed: true,
                selected: {
                  if (const [null, 0.0, 999.0].contains(settings.controlRadius))
                    settings.controlRadius,
                },
                onSelectionChanged: (selected) => settings.update(
                  () => settings.controlRadius = selected.firstOrNull,
                ),
              ),
            ),
            _Control(
              'Button fill',
              SegmentedButton<AmilFill>(
                showSelectedIcon: false,
                segments: [
                  for (final fill in AmilFill.values)
                    ButtonSegment(
                      value: fill,
                      label: Text(_capitalize(fill.name)),
                    ),
                ],
                selected: {settings.buttonFill},
                onSelectionChanged: (selected) => settings.update(
                  () => settings.buttonFill = selected.single,
                ),
              ),
            ),
            _SliderControl(
              'Border',
              value: settings.borderWidth,
              max: 3,
              divisions: 6,
              format: (value) => '${formatNumber(value)} px',
              onChanged: (value) =>
                  settings.update(() => settings.borderWidth = value),
            ),
            _SliderControl(
              'Icon weight',
              value: settings.iconWeight ?? 400,
              min: 100,
              max: 700,
              divisions: 6,
              format: formatNumber,
              onChanged: (value) =>
                  settings.update(() => settings.iconWeight = value),
            ),
            _Control(
              'Shadow',
              SegmentedButton<AmilShadowStyle>(
                showSelectedIcon: false,
                segments: [
                  for (final style in AmilShadowStyle.values)
                    ButtonSegment(
                      value: style,
                      label: Text(_capitalize(style.name)),
                    ),
                ],
                selected: {settings.shadow.style},
                onSelectionChanged: (selected) => settings.update(() {
                  settings.shadow = switch (selected.single) {
                    AmilShadowStyle.soft => const AmilShadow.soft(),
                    AmilShadowStyle.hard => const AmilShadow.hard(),
                    AmilShadowStyle.glow => const AmilShadow.glow(),
                  };
                  if (settings.elevation == 0) settings.elevation = 1;
                }),
              ),
            ),
            _Control(
              'Elevation, ${_elevationLabel(settings.elevation)}',
              Slider(
                max: 4,
                divisions: 8,
                value: settings.elevation,
                label: _elevationLabel(settings.elevation),
                semanticFormatterCallback: _elevationLabel,
                onChanged: (value) =>
                    settings.update(() => settings.elevation = value),
              ),
            ),
          ],
        ),
        _Section(
          'Background',
          icon: Symbols.texture_rounded,
          summary: switch (settings.background) {
            null => 'Flat',
            final background => _capitalize(background.pattern.name),
          },
          children: [
            DropdownMenu<AmilPattern?>(
              expandedInsets: EdgeInsets.zero,
              requestFocusOnTap: false,
              label: const Text('Pattern'),
              helperText: 'Flat in high contrast',
              initialSelection: settings.background?.pattern,
              onSelected: (pattern) => settings.update(
                () => settings.background = pattern == null
                    ? null
                    : _background(settings, pattern),
              ),
              dropdownMenuEntries: [
                const DropdownMenuEntry(value: null, label: 'Flat'),
                for (final pattern in AmilPattern.values)
                  DropdownMenuEntry(
                    value: pattern,
                    label: _capitalize(pattern.name),
                  ),
              ],
            ),
            if (settings.background case final background?
                when background.pattern != AmilPattern.gradient)
              _SliderControl(
                'Spacing',
                value: background.size.clamp(8, 48),
                min: 8,
                max: 48,
                divisions: 10,
                format: (value) => '${formatNumber(value)} px',
                onChanged: (value) => settings.update(
                  () => settings.background = AmilBackground(
                    background.pattern,
                    light: background.light,
                    dark: background.dark,
                    size: value,
                    stroke: background.stroke,
                  ),
                ),
              ),
          ],
        ),
        _Section(
          'Contrast',
          icon: Symbols.contrast_rounded,
          summary: issues.isEmpty
              ? switch (settings.contrast) {
                  null => 'Follows the device',
                  AmilContrast.standard => 'Normal',
                  AmilContrast.high => 'High',
                }
              : '${issues.length} below minimum',
          warning: issues.isNotEmpty,
          children: [
            SegmentedButton<AmilContrast?>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: null, label: Text('Auto')),
                ButtonSegment(
                  value: AmilContrast.standard,
                  label: Text('Normal'),
                ),
                ButtonSegment(value: AmilContrast.high, label: Text('High')),
              ],
              selected: {settings.contrast},
              onSelectionChanged: (selected) =>
                  settings.update(() => settings.contrast = selected.single),
            ),
            for (final issue in issues.take(6)) ContrastNote(issue),
            if (issues.length > 6)
              Text(
                'And ${issues.length - 6} more.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        _Section(
          'Tokens',
          icon: Symbols.tune_rounded,
          summary: changed == 0 ? 'None changed' : '$changed changed',
          last: true,
          children: [TokenEditor(brightness: brightness, tokens: tokens)],
        ),
      ],
    );
  }
}

/// Desenho na cor principal, fraco o bastante para ler texto por cima.
AmilBackground _background(CatalogSettings settings, AmilPattern pattern) {
  final gradient = pattern == AmilPattern.gradient;
  List<Color> colors(Brightness brightness) {
    final tokens = settings.theme.colors(brightness);
    final background = tokens[$background]! as Color;
    final primary = tokens[$primary]! as Color;
    return gradient
        ? [background, Color.lerp(background, primary, 0.12)!]
        : [primary.withValues(alpha: 0.12)];
  }

  return AmilBackground(
    pattern,
    light: colors(Brightness.light),
    dark: colors(Brightness.dark),
    stroke: pattern == AmilPattern.dots ? 4 : 1,
  );
}

String _elevationLabel(double value) =>
    value == 0 ? 'flat' : '${formatNumber(value)}× shadow';

enum _TokenGroup {
  surfaces('Surfaces'),
  text('Text'),
  actions('Primary and secondary'),
  borders('Borders and focus'),
  status('Status'),
  charts('Charts and tags');

  const _TokenGroup(this.label);

  final String label;

  static _TokenGroup of(ColorToken token) => switch (token.name) {
    'foreground' || 'muted-foreground' || 'link' => text,
    'border' || 'input' || 'ring' || 'primary-border' => borders,
    final name when name.startsWith(RegExp('primary|secondary')) => actions,
    final name
        when name.startsWith(RegExp('destructive|success|warning|info')) =>
      status,
    final name when name.startsWith(RegExp('chart|tag')) => charts,
    _ => surfaces,
  };
}

/// Troca um token de cada vez, só no tema que está na prévia.
class TokenEditor extends StatefulWidget {
  const TokenEditor({
    required this.brightness,
    required this.tokens,
    super.key,
  });

  final Brightness brightness;
  final Map<MixToken<Object>, Object> tokens;

  @override
  State<TokenEditor> createState() => _TokenEditorState();
}

class _TokenEditorState extends State<TokenEditor> {
  ColorToken _token = $background;

  @override
  Widget build(BuildContext context) {
    final settings = CatalogSettings.of(context);
    final TokenEditor(:brightness, :tokens) = widget;
    final overrides = settings.overrides(brightness);
    final group = _TokenGroup.of(_token);
    final inGroup = colorTokens
        .where((token) => _TokenGroup.of(token) == group)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.space(4),
      children: [
        _Control(
          'Theme to edit',
          SegmentedButton<Brightness>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: Brightness.light, label: Text('Light')),
              ButtonSegment(value: Brightness.dark, label: Text('Dark')),
            ],
            selected: {brightness},
            onSelectionChanged: (selected) =>
                settings.update(() => settings.brightness = selected.single),
          ),
        ),
        DropdownMenu<_TokenGroup>(
          expandedInsets: EdgeInsets.zero,
          requestFocusOnTap: false,
          label: const Text('Group'),
          initialSelection: group,
          onSelected: (group) => setState(
            () => _token = colorTokens.firstWhere(
              (token) => _TokenGroup.of(token) == group,
            ),
          ),
          dropdownMenuEntries: [
            for (final group in _TokenGroup.values)
              DropdownMenuEntry(value: group, label: group.label),
          ],
        ),
        DropdownMenu<ColorToken>(
          key: ValueKey(group),
          expandedInsets: EdgeInsets.zero,
          requestFocusOnTap: false,
          menuHeight: 320,
          label: const Text('Token'),
          initialSelection: _token,
          leadingIcon: Center(
            widthFactor: 1,
            child: ColorDot(tokens[_token]! as Color),
          ),
          onSelected: (token) => setState(() => _token = token!),
          dropdownMenuEntries: [
            for (final token in inGroup)
              DropdownMenuEntry(
                value: token,
                label: token.name,
                leadingIcon: ColorDot(tokens[token]! as Color),
                trailingIcon: overrides.containsKey(token)
                    ? const Icon(Symbols.edit_rounded, semanticLabel: 'Changed')
                    : null,
              ),
          ],
        ),
        ColorPicker(
          key: ValueKey((_token, brightness)),
          value: tokens[_token]! as Color,
          contrast: worstContrast(_token, tokens),
          onChanged: (color) =>
              settings.update(() => overrides[_token] = color),
        ),
        if (overrides.containsKey(_token))
          OutlinedButton(
            onPressed: () => settings.update(() => overrides.remove(_token)),
            child: Text('Reset ${_token.name}'),
          ),
      ],
    );
  }
}

String _describe(AmilVibe vibe) => switch (vibe) {
  AmilVibe.balanced => 'Gray surfaces, color on actions',
  AmilVibe.quiet => 'Only the main action has color',
  AmilVibe.tinted => 'A hint of your color everywhere',
  AmilVibe.pastel => 'Soft colored surfaces, neighboring hues',
  AmilVibe.vivid => 'Clean surfaces, strong color, black in dark',
  AmilVibe.drenched => 'Your color fills the background',
  AmilVibe.earthy => 'Sand, clay and olive around your color',
};

/// Cada vibe numa miniatura, com a cor principal em uso.
class _VibePicker extends StatelessWidget {
  const _VibePicker(this.settings, {required this.brightness});

  final CatalogSettings settings;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) => Column(
    spacing: context.space(2),
    children: [
      for (final vibe in AmilVibe.values)
        _VibeTile(
          vibe,
          colors: AmilTheme(
            brand: settings.brand,
            base: settings.base,
            vibe: vibe,
          ).colors(brightness),
          selected: vibe == settings.vibe,
          onTap: () => settings.update(() {
            settings.vibe = vibe;
            settings.clearPreset();
          }),
        ),
    ],
  );
}

class _VibeTile extends StatelessWidget {
  const _VibeTile(
    this.vibe, {
    required this.colors,
    required this.selected,
    required this.onTap,
  });

  final AmilVibe vibe;
  final Map<MixToken<Object>, Object> colors;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color color(ColorToken token) => colors[token]! as Color;
    Widget bar(ColorToken token, double height) => Expanded(
      child: Container(height: height, color: color(token)),
    );
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.all($radiusMd.resolve(context)),
          ),
          child: Ink(
            padding: EdgeInsets.all(context.space(2)),
            decoration: ShapeDecoration(
              color: selected ? theme.colorScheme.primaryContainer : null,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all($radiusMd.resolve(context)),
                side: BorderSide(
                  color: selected
                      ? $ring.resolve(context)
                      : theme.colorScheme.outlineVariant,
                ),
              ),
            ),
            child: Row(
              spacing: context.space(3),
              children: [
                Container(
                  width: 72,
                  height: 48,
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: color($background),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: color($border)),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: color($card),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Row(
                      spacing: 2,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        bar($primary, 22),
                        bar($primarySoft, 22),
                        bar($chart2, 12),
                        bar($chart3, 17),
                        bar($chart4, 9),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _capitalize(vibe.name),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: selected
                              ? theme.colorScheme.onPrimaryContainer
                              : null,
                        ),
                      ),
                      Text(
                        _describe(vibe),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: selected
                              ? theme.colorScheme.onPrimaryContainer
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SliderControl extends StatelessWidget {
  const _SliderControl(
    this.label, {
    required this.value,
    required this.max,
    required this.divisions,
    required this.format,
    required this.onChanged,
    this.min = 0,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String Function(double value) format;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => _Control(
    '$label, ${format(value)}',
    Slider(
      min: min,
      max: max,
      divisions: divisions,
      value: value.clamp(min, max),
      label: format(value),
      semanticFormatterCallback: format,
      onChanged: onChanged,
    ),
  );
}

class _ColorControl extends StatelessWidget {
  const _ColorControl({
    required this.label,
    required this.token,
    required this.tokens,
    required this.onChanged,
    this.onReset,
    this.resetLabel,
  });

  final String label;
  final ColorToken token;
  final Map<MixToken<Object>, Object> tokens;
  final ValueChanged<Color> onChanged;
  final VoidCallback? onReset;
  final String? resetLabel;

  @override
  Widget build(BuildContext context) {
    final color = tokens[token]! as Color;
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: _FullBleed(
        child: ExpansionTile(
          shape: const Border(),
          leading: ColorDot(color, size: 28),
          title: Text(label),
          subtitle: Text(hexOf(color)),
          childrenPadding: EdgeInsets.fromLTRB(
            context.space(3),
            context.space(1),
            context.space(3),
            context.space(3),
          ),
          children: [
            ColorPicker(
              value: color,
              contrast: worstContrast(token, tokens),
              onChanged: onChanged,
            ),
            if (onReset != null)
              TextButton(onPressed: onReset, child: Text(resetLabel!)),
          ],
        ),
      ),
    );
  }
}

class _EnumMenu<T extends Enum> extends StatelessWidget {
  const _EnumMenu({
    required this.label,
    required this.helper,
    required this.values,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String helper;
  final List<T> values;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => DropdownMenu<T>(
    expandedInsets: EdgeInsets.zero,
    requestFocusOnTap: false,
    label: Text(label),
    helperText: helper,
    initialSelection: value,
    onSelected: (value) => onChanged(value!),
    dropdownMenuEntries: [
      for (final value in values)
        DropdownMenuEntry(value: value, label: _capitalize(value.name)),
    ],
  );
}

class _FontMenu extends StatelessWidget {
  const _FontMenu({
    required this.label,
    required this.fallback,
    required this.value,
    required this.onChanged,
  });

  final String label;

  /// O que vale quando nenhuma fonte foi escolhida.
  final String fallback;
  final CatalogFont? value;
  final ValueChanged<CatalogFont?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownMenu<CatalogFont?>(
    expandedInsets: EdgeInsets.zero,
    requestFocusOnTap: false,
    menuHeight: 320,
    label: Text(label),
    initialSelection: value,
    onSelected: onChanged,
    dropdownMenuEntries: [
      DropdownMenuEntry(value: null, label: fallback),
      for (final font in CatalogFont.values)
        DropdownMenuEntry(value: font, label: font.label),
    ],
  );
}

class _FullBleed extends StatelessWidget {
  const _FullBleed({required this.child});

  final Widget child;

  /// Cantos retos, para o destaque ir até a borda. Quem recorta é o painel.
  @override
  Widget build(BuildContext context) =>
      ListTileTheme.merge(shape: const RoundedRectangleBorder(), child: child);
}

/// Grupo que abre e fecha, com divisória embaixo.
class _Section extends StatelessWidget {
  const _Section(
    this.title, {
    required this.icon,
    required this.summary,
    required this.children,
    this.initiallyExpanded = false,
    this.warning = false,
    this.last = false,
  });

  final String title;
  final IconData icon;

  /// O valor em uso, para ler o tema com os grupos fechados.
  final String summary;
  final bool initiallyExpanded;
  final bool warning;
  final bool last;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _FullBleed(
        child: ExpansionTile(
          leading: Icon(
            warning ? Symbols.warning_rounded : icon,
            color: warning ? $destructive.resolve(context) : null,
          ),
          title: Text(title, style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(summary),
          initiallyExpanded: initiallyExpanded,
          shape: const Border(),
          tilePadding: EdgeInsets.symmetric(horizontal: context.space(4)),
          childrenPadding: EdgeInsets.fromLTRB(
            context.space(4),
            context.space(2),
            context.space(4),
            context.space(5),
          ),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: context.space(4),
              children: children,
            ),
          ],
        ),
      ),
      if (!last) const Divider(),
    ],
  );
}

class _Control extends StatelessWidget {
  const _Control(this.label, this.child, {this.helper});

  final String label;
  final String? helper;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.space(2),
      children: [
        Text(label, style: text.titleSmall),
        child,
        if (helper case final helper?) Text(helper, style: text.bodySmall),
      ],
    );
  }
}
