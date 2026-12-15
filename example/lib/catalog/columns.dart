import 'dart:math';

import 'package:flutter/widgets.dart';

/// Distribui [children] em quantas colunas de [minWidth] couberem no espaço
/// que o pai oferece.
class Columns extends StatelessWidget {
  const Columns({
    required this.minWidth,
    required this.children,
    this.maxColumns = 6,
    this.spacing = 20,
    super.key,
  });

  final double minWidth;
  final int maxColumns;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // Texto maior pede coluna mais larga.
      final width =
          minWidth * max(1, MediaQuery.textScalerOf(context).scale(1));
      final fit = (constraints.maxWidth + spacing) ~/ (width + spacing);
      final columns = fit.clamp(
        1,
        min<int>(maxColumns, max(1, children.length)),
      );
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing,
        children: [
          for (var column = 0; column < columns; column++)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: spacing,
                children: [
                  for (var i = column; i < children.length; i += columns)
                    children[i],
                ],
              ),
            ),
        ],
      );
    },
  );
}
