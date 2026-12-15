import 'package:amil_ui/amil_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mix/mix.dart';

import 'sample_grid.dart';

String _px(double value) =>
    '${value.toStringAsFixed(value % 1 == 0 ? 0 : 1)} px';

class SpacingSamples extends StatelessWidget {
  const SpacingSamples({super.key});

  static const _tokens = [
    $space1,
    $space2,
    $space3,
    $space4,
    $space5,
    $space6,
    $space8,
    $space10,
    $space12,
    $space16,
    $gutter,
  ];

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        spacing: $space3.resolve(context),
        children: [
          for (final token in _tokens)
            Row(
              spacing: $space3.resolve(context),
              children: [
                Expanded(
                  child: Text(tokenName(token), style: $label.resolve(context)),
                ),
                Text(_px(token.resolve(context)), style: mutedCaption(context)),
                SizedBox(
                  width: 64,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: token.resolve(context),
                      height: 16,
                      color: $primaryBorder.resolve(context),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    ),
  );
}

class RadiusSamples extends StatelessWidget {
  const RadiusSamples({super.key});

  static const _tokens = [
    $radiusXs,
    $radiusSm,
    $radiusMd,
    $radiusLg,
    $radiusXl,
    $radius2xl,
    $radiusFull,
  ];

  @override
  Widget build(BuildContext context) => SampleGrid(
    minWidth: 120,
    children: [
      for (final token in _tokens)
        _ShapeSample(
          token,
          detail: token == $radiusFull
              ? 'Circle and pill'
              : _px(token.resolve(context).x),
          decoration: BoxDecoration(
            color: $card.resolve(context),
            borderRadius: BorderRadius.all(token.resolve(context)),
            border: Border.all(color: $input.resolve(context)),
          ),
        ),
    ],
  );
}

class ShadowSamples extends StatelessWidget {
  const ShadowSamples({super.key});

  static final _tokens = {
    $shadowSm: 'Card',
    $shadowMd: 'Menu and navigation',
    $shadowLg: 'Dialog',
  };

  @override
  Widget build(BuildContext context) => SampleGrid(
    minWidth: 140,
    children: [
      for (final MapEntry(key: token, value: use) in _tokens.entries)
        Padding(
          padding: EdgeInsets.only(bottom: $space4.resolve(context)),
          child: _ShapeSample(
            token,
            detail: use,
            decoration: BoxDecoration(
              color: $popover.resolve(context),
              borderRadius: BorderRadius.all($radiusLg.resolve(context)),
              boxShadow: token.resolve(context),
            ),
          ),
        ),
    ],
  );
}

class _ShapeSample extends StatelessWidget {
  const _ShapeSample(
    this.token, {
    required this.detail,
    required this.decoration,
  });

  final MixToken<Object> token;
  final String detail;
  final BoxDecoration decoration;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: $space1.resolve(context),
    children: [
      Container(
        height: 72,
        margin: EdgeInsets.only(bottom: $space2.resolve(context)),
        decoration: decoration,
      ),
      Text(tokenName(token), style: $label.resolve(context)),
      Text(detail, style: mutedCaption(context)),
    ],
  );
}
