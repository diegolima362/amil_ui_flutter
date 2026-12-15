import 'package:flutter/widgets.dart';

import '../catalog/page_frame.dart';
import 'foundations/breakpoints.dart';
import 'foundations/colors.dart';
import 'foundations/shapes.dart';
import 'foundations/typography.dart';

class FoundationsPage extends StatelessWidget {
  const FoundationsPage({super.key});

  @override
  Widget build(BuildContext context) => const PageFrame(
    maxWidth: 1200,
    title: 'Foundations',
    description:
        'The tokens every component uses. Values follow the theme, color '
        'and radius picked in Create.',
    children: [
      Section(
        title: 'Colors',
        description:
            'Choose by role. Text needs 4.5:1 contrast. Control outlines '
            'and markers need 3:1, measured on the card.',
        child: ColorSamples(),
      ),
      Section(
        title: 'Typography',
        description: 'Public Sans. Size and line height in pixels.',
        child: TypographySamples(),
      ),
      Section(
        title: 'Spacing',
        description:
            r'Multiples of 4 px. $gutter is the page margin and changes with '
            'the screen width.',
        child: SpacingSamples(),
      ),
      Section(
        title: 'Radius',
        description: r'They all change with $radiusMd, except $radiusFull.',
        child: RadiusSamples(),
      ),
      Section(
        title: 'Shadows',
        description: 'The higher the surface, the larger the shadow.',
        child: ShadowSamples(),
      ),
      Section(
        title: 'Breakpoints',
        description: 'Start with the phone. The range in use is highlighted.',
        child: BreakpointSamples(),
      ),
    ],
  );
}
