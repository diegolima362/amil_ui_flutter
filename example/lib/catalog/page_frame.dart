import 'package:amil_ui/amil_ui.dart';
import 'package:flutter/widgets.dart';

/// Página rolável com título. O texto fica em largura de leitura e o conteúdo
/// usa até [maxWidth].
class PageFrame extends StatelessWidget {
  const PageFrame({
    required this.title,
    required this.children,
    this.description,
    this.leading,
    this.maxWidth = 820,
    super.key,
  });

  final String title;
  final String? description;
  final Widget? leading;
  final double maxWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final gutter = $gutter.resolve(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        gutter,
        $space6.resolve(context) + padding.top,
        gutter,
        $space6.resolve(context) + padding.bottom,
      ),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: $space8.resolve(context),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: $space2.resolve(context),
                children: [
                  ?leading,
                  Semantics(
                    header: true,
                    child: Text(title, style: $display.resolve(context)),
                  ),
                  if (description case final description?)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Text(
                        description,
                        style: $bodyLg
                            .resolve(context)
                            .copyWith(color: $mutedForeground.resolve(context)),
                      ),
                    ),
                ],
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class Section extends StatelessWidget {
  const Section({
    required this.title,
    required this.child,
    this.description,
    super.key,
  });

  final String title;
  final String? description;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: $space3.resolve(context),
    children: [
      Semantics(
        header: true,
        child: Text(title, style: $heading.resolve(context)),
      ),
      if (description case final description?)
        Text(
          description,
          style: $body
              .resolve(context)
              .copyWith(color: $mutedForeground.resolve(context)),
        ),
      child,
    ],
  );
}
