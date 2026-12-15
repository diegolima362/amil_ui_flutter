import 'package:amil_ui/amil_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'sample_grid.dart';

class TypographySamples extends StatelessWidget {
  const TypographySamples({super.key});

  static final _styles = {
    $display: 'Page title',
    $title: 'Area title',
    $heading: 'Section and card title',
    $subheading: 'Section subtitle',
    $bodyLg: 'Body text on touch screens',
    $body: 'Body text with a mouse',
    $label: 'Button and field label',
    $caption: 'Help text, caption and badge',
    $micro: 'Counter and axis label',
  };

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: $space5.resolve(context),
        children: [
          for (final MapEntry(key: token, value: use) in _styles.entries)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: $space1.resolve(context),
              children: [
                Text(use, style: token.resolve(context)),
                Text(
                  '${tokenName(token)}, ${_metrics(token.resolve(context))}',
                  style: mutedCaption(context),
                ),
              ],
            ),
        ],
      ),
    ),
  );

  static String _metrics(TextStyle style) {
    final size = style.fontSize!;
    final line = size * style.height!;
    return '${size.round()}/${line.round()} px, weight ${style.fontWeight!.value}';
  }
}
