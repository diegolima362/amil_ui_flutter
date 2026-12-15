import 'package:amil_ui/amil_ui.dart';
import 'package:flutter/widgets.dart';

import 'sample_grid.dart';

class BreakpointSamples extends StatelessWidget {
  const BreakpointSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final current = AdaptiveSize.of(context);
    return SampleGrid(
      minWidth: 220,
      children: [
        for (final size in AdaptiveSize.values)
          _Range(size, current: size == current),
      ],
    );
  }
}

class _Range extends StatelessWidget {
  const _Range(this.size, {required this.current});

  final AdaptiveSize size;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final (name, range) = switch (size) {
      AdaptiveSize.compact => (
        'Phone',
        'up to ${Breakpoints.md.toInt() - 1} px',
      ),
      AdaptiveSize.medium => (
        'Tablet',
        '${Breakpoints.md.toInt()} to ${Breakpoints.lg.toInt() - 1} px',
      ),
      AdaptiveSize.expanded => (
        'Desktop',
        '${Breakpoints.lg.toInt()} px and up',
      ),
    };
    final color = (current ? $primarySoftForeground : $foreground).resolve(
      context,
    );
    final caption = $caption.resolve(context).copyWith(color: color);
    return Container(
      padding: EdgeInsets.all($space4.resolve(context)),
      decoration: BoxDecoration(
        color: (current ? $primarySoft : $card).resolve(context),
        borderRadius: BorderRadius.all($radiusLg.resolve(context)),
        border: Border.all(
          color: (current ? $primaryBorder : $border).resolve(context),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: $space1.resolve(context),
        children: [
          Text(
            name,
            style: $subheading.resolve(context).copyWith(color: color),
          ),
          Text(range, style: $body.resolve(context).copyWith(color: color)),
          Text('AdaptiveSize.${size.name}', style: caption),
          Text('${size.gutter.toInt()} px margin', style: caption),
          if (current)
            Text(
              'Current range, ${MediaQuery.sizeOf(context).width.round()} px',
              style: $label.resolve(context).copyWith(color: color),
            ),
        ],
      ),
    );
  }
}
