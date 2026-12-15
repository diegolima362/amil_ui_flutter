import 'dart:math';

import 'package:amil_ui/amil_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

/// Nome do token no código Dart: `primary-soft` vira `$primarySoft`.
String tokenName(MixToken<Object> token) {
  final [first, ...rest] = token.name.split('-');
  return '\$$first${rest.map((part) => part[0].toUpperCase() + part.substring(1)).join()}';
}

TextStyle mutedCaption(BuildContext context) => $caption
    .resolve(context)
    .copyWith(color: $mutedForeground.resolve(context));

/// Grade que põe quantas colunas couberem, com células da mesma altura na linha.
class SampleGrid extends StatelessWidget {
  const SampleGrid({required this.children, this.minWidth = 200, super.key});

  final double minWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final gap = $space3.resolve(context);
      final cell = MediaQuery.textScalerOf(context).scale(minWidth);
      final columns = max(1, (constraints.maxWidth + gap) ~/ (cell + gap));
      return Column(
        spacing: gap,
        children: [
          for (var start = 0; start < children.length; start += columns)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: [
                  for (var i = start; i < start + columns; i++)
                    Expanded(
                      child: i < children.length
                          ? children[i]
                          : const SizedBox(),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}
