import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A fonte do sistema: San Francisco no iOS e no macOS, Roboto no Android.
///
/// Use em `AmilTheme(font: systemFont)` quando o app deve parecer nativo em cada
/// plataforma. As famílias são as mesmas que o Flutter usa por padrão.
TextStyle systemFont({TextStyle? textStyle}) {
  final style = textStyle ?? const TextStyle();
  final size = style.fontSize ?? 14;
  final title = size >= 20;
  final apple =
      defaultTargetPlatform == .iOS || defaultTargetPlatform == .macOS;
  return style.copyWith(
    // O espaçamento que a Apple usa nos textos, que o Flutter não aplica.
    letterSpacing: apple && !title
        ? switch (size) {
            <= 12 => 0,
            <= 14 => -0.15,
            <= 16 => -0.31,
            _ => -0.43,
          }
        : null,
    fontFamily: switch (defaultTargetPlatform) {
      .iOS => title ? 'CupertinoSystemDisplay' : 'CupertinoSystemText',
      .macOS => '.AppleSystemUIFont',
      .android || .fuchsia => 'Roboto',
      .linux => 'Ubuntu',
      .windows => 'Segoe UI',
    },
  );
}
