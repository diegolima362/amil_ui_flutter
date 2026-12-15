import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme, ThemeData;
import 'package:mix/mix.dart';

import 'adaptive_size.dart';
import 'amil_theme.dart';
import 'character.dart';
import 'native_theme.dart';
import 'theme_preview.dart';
import 'tokens.g.dart';

/// Entrega o tema do design system para a árvore abaixo: `Theme` para os widgets
/// nativos do Flutter e `MixScope` para os estilos do Mix.
///
/// Use no `builder` do app, para que diálogos e rotas também recebam os tokens.
class AmilScope extends StatelessWidget {
  const AmilScope({
    required this.child,
    this.theme = const AmilTheme(),
    this.brightness,
    this.touch,
    this.platform,
    this.customize,
    this.followsPreview = true,
    super.key,
  });

  /// Tokens e configurações do app.
  final AmilTheme theme;

  /// Claro ou escuro. Sem valor, segue o sistema.
  final Brightness? brightness;

  /// Controles e texto maiores para toque. Sem valor, segue a plataforma.
  final bool? touch;

  /// Plataforma que os widgets imitam. Sem valor, é a do aparelho.
  final TargetPlatform? platform;

  /// Última palavra sobre o `ThemeData` nativo, como as cores próprias do app em
  /// um `ThemeExtension` ou a forma de um widget.
  ///
  /// Para somar extensões, parta de `theme.extensions.values`, porque
  /// `copyWith` troca a lista inteira.
  final ThemeData Function(ThemeData theme)? customize;

  /// Falso mantém [theme] enquanto outro tema está em teste no app.
  final bool followsPreview;

  final Widget child;

  static bool _isTouch(TargetPlatform platform) => switch (platform) {
    .android || .iOS || .fuchsia => true,
    .linux || .macOS || .windows => false,
  };

  @override
  Widget build(BuildContext context) => kReleaseMode || !followsPreview
      ? _build(context, theme)
      : ValueListenableBuilder(
          valueListenable: amilThemePreview,
          builder: (context, preview, _) => _build(context, preview ?? theme),
        );

  Widget _build(BuildContext context, AmilTheme theme) {
    final brightness =
        this.brightness ?? MediaQuery.platformBrightnessOf(context);
    final platform = this.platform ?? defaultTargetPlatform;
    final touch = this.touch ?? _isTouch(platform);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final systemHighContrast = MediaQuery.highContrastOf(context);
    final high =
        theme.contrast == .high ||
        (theme.contrast == null && systemHighContrast);

    final tokens = {
      ...theme.shared,
      ...theme.colors(brightness, systemHighContrast: systemHighContrast),
    };

    final resolved = <MixToken<Object>, Object>{
      $bodyDefault: tokens[touch ? $bodyLg : $body]!,
      $control: tokens[touch ? $controlLg : $controlMd]!,
      $gutter:
          AdaptiveSize.of(context).gutter *
          theme.spacing *
          theme.density.space /
          4,
      $durationFast: reduceMotion ? Duration.zero : Durations.fast,
      $durationOverlay: reduceMotion ? Duration.zero : Durations.overlay,
      ...tokens,
      if (high) $borderWidth: max(1.0, theme.borderWidth),
    };

    final background = high ? null : theme.background;
    final content = DefaultTextStyle(
      style: (resolved[$bodyDefault]! as TextStyle).copyWith(
        color: resolved[$foreground]! as Color,
      ),
      child: IconTheme(
        data: IconThemeData(
          color: resolved[$foreground]! as Color,
          size: 20,
          weight: theme.iconWeight,
        ),
        child: child,
      ),
    );

    final native = nativeTheme(
      resolved,
      brightness,
      outlineContrast: high ? 4.5 : 3,
      platform: platform,
      corner: theme.corner,
      fill: high ? .solid : theme.buttonFill,
      background: background,
      iconWeight: theme.iconWeight,
      surface: switch (theme.surface) {
        _ when high => .solid,
        .adaptive => platform == .iOS ? .glass : .solid,
        final surface => surface,
      },
    );

    return MixScope(
      tokens: resolved,
      child: Theme(
        data: customize?.call(native) ?? native,
        // As páginas pintam o próprio fundo. Este cobre o app sem rotas do
        // Material.
        child: BackgroundPaint(
          color: resolved[$background]! as Color,
          brightness: brightness,
          background: background,
          child: content,
        ),
      ),
    );
  }
}
