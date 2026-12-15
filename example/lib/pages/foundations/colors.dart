import 'package:amil_ui/amil_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import 'contrast.dart';
import 'sample_grid.dart';

class ColorSamples extends StatelessWidget {
  const ColorSamples({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: $space6.resolve(context),
    children: const [
      _Group('Surfaces', [
        _Text($background, $foreground, 'Page background'),
        _Text($card, $foreground, 'Card on the page'),
        _Text($popover, $foreground, 'Menu and dialog'),
        _Text($sidebar, $foreground, 'Side panel'),
        _Text($muted, $mutedForeground, 'Supporting and disabled area'),
        _Text($accent, $foreground, 'Hover only'),
        _Text($secondary, $foreground, 'Secondary button'),
      ]),
      _Group('Brand', [
        _Text($primary, $primaryForeground, 'Main action'),
        _Text($primaryHover, $primaryForeground, 'Main action on hover'),
        _Text($primarySoft, $primarySoftForeground, 'Selected item'),
        _Text($card, $link, 'Brand text and links', name: $link),
      ]),
      _Group('Status', [
        _Text($success, $successForeground, 'Success'),
        _Text($successSoft, $successSoftForeground, 'Success, soft background'),
        _Text($warning, $warningForeground, 'Warning'),
        _Text($warningSoft, $warningSoftForeground, 'Warning, soft background'),
        _Text($destructive, $destructiveForeground, 'Error and delete'),
        _Text(
          $destructiveSoft,
          $destructiveSoftForeground,
          'Error, soft background',
        ),
        _Text($info, $infoForeground, 'Information'),
        _Text($infoSoft, $infoSoftForeground, 'Information, soft background'),
      ]),
      _Group('Outlines', [
        _Outline($input, 'Field border', minimum: 3),
        _Outline($ring, 'Focus', minimum: 3),
        _Outline($primaryBorder, 'Primary outline', minimum: 3),
        _Outline($border, 'Divider, no minimum'),
      ]),
      _Group('Tags', [
        _Dot($tagSlate, minimum: 3),
        _Dot($tagRed, minimum: 3),
        _Dot($tagOrange, minimum: 3),
        _Dot($tagYellow, minimum: 3),
        _Dot($tagGreen, minimum: 3),
        _Dot($tagTeal, minimum: 3),
        _Dot($tagBlue, minimum: 3),
        _Dot($tagViolet, minimum: 3),
        _Dot($tagPink, minimum: 3),
      ]),
      _Group('Charts', [
        _Dot($chart1),
        _Dot($chart2),
        _Dot($chart3),
        _Dot($chart4),
        _Dot($chart5),
      ]),
    ],
  );
}

class _Group extends StatelessWidget {
  const _Group(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: $space3.resolve(context),
    children: [
      Semantics(
        header: true,
        child: Text(title, style: $subheading.resolve(context)),
      ),
      SampleGrid(children: children),
    ],
  );
}

String _contrastLabel(Color a, Color b, double? minimum) {
  final ratio = contrastRatio(a, b);
  final text = 'Contrast ${formatRatio(ratio)}';
  return minimum != null && ratio < minimum
      ? '$text, below ${formatRatio(minimum)}'
      : text;
}

/// Fundo com o texto que vai sobre ele.
class _Text extends StatelessWidget {
  const _Text(this.surface, this.text, this.use, {this.name});

  final ColorToken surface;
  final ColorToken text;
  final String use;

  /// Token em destaque. Sem valor, é [surface].
  final ColorToken? name;

  @override
  Widget build(BuildContext context) {
    final background = surface.resolve(context);
    final color = text.resolve(context);
    final caption = $caption.resolve(context).copyWith(color: color);
    final title = name ?? surface;
    return _Frame(
      color: background,
      children: [
        Text(
          tokenName(title),
          style: $label.resolve(context).copyWith(color: color),
        ),
        Text(use, style: caption),
        Text(
          title == text
              ? 'On ${tokenName(surface)}'
              : 'Text ${tokenName(text)}',
          style: caption,
        ),
        Text(_contrastLabel(color, background, 4.5), style: caption),
      ],
    );
  }
}

class _Outline extends StatelessWidget {
  const _Outline(this.token, this.use, {this.minimum});

  final ColorToken token;
  final String use;
  final double? minimum;

  @override
  Widget build(BuildContext context) {
    final color = token.resolve(context);
    final card = $card.resolve(context);
    return _Frame(
      color: card,
      border: Border.all(color: color, width: 2),
      children: [
        Text(tokenName(token), style: $label.resolve(context)),
        Text(use, style: mutedCaption(context)),
        Text(
          _contrastLabel(color, card, minimum),
          style: mutedCaption(context),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.token, {this.minimum});

  final ColorToken token;
  final double? minimum;

  @override
  Widget build(BuildContext context) {
    final color = token.resolve(context);
    final card = $card.resolve(context);
    return _Frame(
      color: card,
      children: [
        Row(
          spacing: $space2.resolve(context),
          children: [
            SizedBox.square(
              dimension: 16,
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              ),
            ),
            Expanded(
              child: Text(tokenName(token), style: $label.resolve(context)),
            ),
          ],
        ),
        Text(
          _contrastLabel(color, card, minimum),
          style: mutedCaption(context),
        ),
      ],
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.color, required this.children, this.border});

  final Color color;
  final BoxBorder? border;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all($space3.resolve(context)),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.all($radiusLg.resolve(context)),
      border: border ?? Border.all(color: $border.resolve(context)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: $space1.resolve(context),
      children: children,
    ),
  );
}
