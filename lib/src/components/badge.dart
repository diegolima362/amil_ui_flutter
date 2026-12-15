import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import '../tokens.g.dart';

enum AmilTone { neutral, primary, success, warning, destructive, info }

class const AmilBadge({
  required final String label,
  final AmilTone tone = .neutral,
  final IconData? icon,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      .neutral => ($muted, $foreground),
      .primary => ($primarySoft, $primarySoftForeground),
      .success => ($successSoft, $successSoftForeground),
      .warning => ($warningSoft, $warningSoftForeground),
      .destructive => ($destructiveSoft, $destructiveSoftForeground),
      .info => ($infoSoft, $infoSoftForeground),
    };
    final color = foreground.resolve(context);
    return Box(
      style: BoxStyler()
          .color(background())
          .borderRadius(.all($radiusFull()))
          .padding(.symmetric(horizontal: 10, vertical: $space1())),
      child: Row(
        mainAxisSize: .min,
        spacing: $space1.resolve(context),
        children: [
          if (icon case final icon?) Icon(icon, size: 14, color: color),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: .ellipsis,
              style: $caption
                  .resolve(context)
                  .copyWith(
                    color: color,
                    fontWeight: .w500,
                    fontVariations: const [FontVariation('wght', 500)],
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
