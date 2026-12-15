import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mix/mix.dart';

import 'character.dart';
import 'components/glass.dart';
import 'corner_input_border.dart';
import 'oklch.dart';
import 'tokens.g.dart';

/// Tema dos widgets nativos do Flutter, montado com os mesmos tokens do Mix.
ThemeData nativeTheme(
  Map<MixToken<Object>, Object> tokens,
  Brightness brightness, {
  required double outlineContrast,
  AmilSurface surface = .solid,
  TargetPlatform? platform,
  AmilCorner corner = .rounded,
  AmilFill fill = .solid,
  AmilBackground? background,
  double? iconWeight,
}) {
  Color color(ColorToken token) => tokens[token]! as Color;
  TextStyle text(TextStyleToken token) => tokens[token]! as TextStyle;
  double space(SpaceToken token) => tokens[token]! as double;
  Radius radius(RadiusToken token) => tokens[token]! as Radius;
  final borderWidth = tokens[$borderWidth] as double? ?? 1;
  final controlWidth = max(1.0, borderWidth);
  BorderSide container(Color color) =>
      borderWidth == 0 ? .none : BorderSide(color: color, width: borderWidth);

  /// A sombra dura é um token de sombra sem desfoque.
  BoxShadow? hard(BoxShadowToken token) => (tokens[token]! as List<BoxShadow>)
      .where((shadow) => shadow.blurRadius == 0 && shadow.offset != .zero)
      .firstOrNull;
  OutlinedBorder raised(OutlinedBorder shape, BoxShadowToken token) =>
      switch (hard(token)) {
        final shadow? => HardShadowBorder(shape, shadow.offset, shadow.color),
        null => shape,
      };

  OutlinedBorder shape(RadiusToken token, {BorderSide side = .none}) =>
      corner.border(.all(radius(token)), side);

  /// Menu, diálogo e folha. No estilo de vidro, cantos maiores e contínuos.
  OutlinedBorder overlay(RadiusToken token, {bool bottom = true}) {
    final glass = surface == .glass;
    final round = glass ? radius(token) * 1.5 : radius(token);
    final corners = BorderRadius.vertical(
      top: round,
      bottom: bottom ? round : .zero,
    );
    final side = container(color($border));
    return glass
        ? RoundedSuperellipseBorder(borderRadius: corners, side: side)
        : corner.border(corners, side);
  }

  final control = tokens[$control]! as double;
  final body = text($bodyDefault);
  final primary = color($primary);

  final scheme = ColorScheme(
    brightness: brightness,
    primary: primary,
    onPrimary: color($primaryForeground),
    primaryContainer: color($primarySoft),
    onPrimaryContainer: color($primarySoftForeground),
    secondary: color($mutedForeground),
    onSecondary: color($card),
    secondaryContainer: color($secondary),
    onSecondaryContainer: color($secondaryForeground),
    error: color($destructive),
    onError: color($destructiveForeground),
    errorContainer: color($destructiveSoft),
    onErrorContainer: color($destructiveSoftForeground),
    surface: color($background),
    onSurface: color($foreground),
    onSurfaceVariant: color($mutedForeground),
    surfaceContainerLowest: color($card),
    surfaceContainerLow: color($card),
    surfaceContainer: color($popover),
    surfaceContainerHigh: color($popover),
    surfaceContainerHighest: color($muted),
    outline: color($input),
    outlineVariant: color($border),
    inverseSurface: color($foreground),
    onInverseSurface: color($background),
    scrim: color($scrim),
    surfaceTint: const Color(0x00000000),
  );

  /// O Material desenha a própria sombra a partir de uma altura. Usa a distância
  /// da sombra do token, até 24, o teto da escala do Material.
  /// O brilho não tem distância, então usa o desfoque.
  double lift(BoxShadowToken token) => min(
    24,
    [
      0.0,
      for (final shadow in tokens[token]! as List<BoxShadow>)
        if (shadow.blurRadius > 0)
          shadow.offset.dy == 0 ? shadow.blurRadius / 2 : shadow.offset.dy,
    ].reduce(max),
  );
  final glow = (tokens[$shadowMd]! as List<BoxShadow>)
      .where((shadow) => shadow.blurRadius > 0 && shadow.offset == .zero)
      .firstOrNull
      ?.color
      .withValues(alpha: 1);

  ButtonStyle button({
    BorderSide? side,
    Color? foreground,
    bool raise = false,
  }) => ButtonStyle(
    minimumSize: .all(Size(control, control)),
    padding: .all(.symmetric(horizontal: space($space4))),
    shape: .resolveWith((states) {
      final face = shape($radiusMd);
      // Ao apertar, o botão encosta na própria sombra.
      return raise &&
              !states.contains(WidgetState.pressed) &&
              !states.contains(WidgetState.disabled)
          ? raised(face, $shadowSm)
          : raise && hard($shadowSm) != null
          ? HardShadowBorder(face, .zero, const Color(0x00000000))
          : face;
    }),
    textStyle: .all(text($label)),
    iconSize: .all(18),
    elevation: .all(0),
    side: side == null ? null : .all(side),
    foregroundColor: foreground == null
        ? null
        : .resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? scheme.onSurfaceVariant
                : foreground,
          ),
    tapTargetSize: .shrinkWrap,
    visualDensity: .standard,
  );

  // Uma marca clara demais some no fundo, então o botão ganha contorno.
  final faint = [
    $background,
    $card,
    $popover,
  ].any((surface) => contrastRatio(primary, color(surface)) < outlineContrast);
  final controlBorder = color($primaryBorder);

  // Mais que meia altura deformaria o campo de várias linhas.
  final fieldRadius = BorderRadius.circular(
    min(radius($radiusMd).x, control / 2),
  );
  OutlineInputBorder field(Color color, [double extra = 0]) {
    final side = BorderSide(color: color, width: controlWidth + extra);
    return corner == .rounded
        ? OutlineInputBorder(borderRadius: fieldRadius, borderSide: side)
        : CornerInputBorder(
            corner: corner,
            borderRadius: fieldRadius,
            borderSide: side,
          );
  }

  final inputs = InputDecorationThemeData(
    filled: true,
    fillColor: scheme.surfaceContainerLowest,
    isDense: true,
    constraints: BoxConstraints(minHeight: control),
    // Sem o limite, a seta do DropdownMenu passa da altura do campo.
    suffixIconConstraints: BoxConstraints(
      minWidth: control,
      maxHeight: control,
    ),
    contentPadding: .symmetric(
      horizontal: space($space3),
      vertical: (control - (body.fontSize! * body.height!)) / 2,
    ),
    hintStyle: body.copyWith(color: scheme.onSurfaceVariant),
    labelStyle: body.copyWith(color: scheme.onSurfaceVariant),
    helperStyle: text($caption).copyWith(color: scheme.onSurfaceVariant),
    errorStyle: text($caption).copyWith(color: scheme.error),
    border: field(scheme.outline),
    enabledBorder: field(scheme.outline),
    disabledBorder: field(scheme.outlineVariant),
    focusedBorder: field(color($ring), 1),
    errorBorder: field(scheme.error),
    focusedErrorBorder: field(scheme.error, 1),
  );
  final menu = MenuStyle(
    elevation: .all(lift($shadowMd)),
    backgroundColor: .all(scheme.surfaceContainer),
    shape: .all(raised(overlay($radiusLg), $shadowMd)),
    shadowColor: glow == null ? null : .all(glow),
  );

  return ThemeData(
    platform: platform,
    colorScheme: scheme,
    extensions: [AmilSurfaceStyle(surface, corner)],
    scaffoldBackgroundColor: background == null
        ? scheme.surface
        : const Color(0x00000000),
    pageTransitionsTheme: background == null
        ? null
        : PageTransitionsTheme(
            builders: {
              for (final MapEntry(:key, :value)
                  in const PageTransitionsTheme().builders.entries)
                key: _BackgroundTransitions(
                  value,
                  (child) => BackgroundPaint(
                    color: scheme.surface,
                    brightness: brightness,
                    background: background,
                    child: child,
                  ),
                ),
            },
          ),
    iconTheme: IconThemeData(
      color: scheme.onSurface,
      size: 20,
      weight: iconWeight,
    ),
    visualDensity: .standard,
    textTheme: TextTheme(
      displayLarge: text($display),
      displayMedium: text($display),
      displaySmall: text($display),
      headlineLarge: text($display),
      headlineMedium: text($title),
      headlineSmall: text($title),
      titleLarge: text($heading),
      titleMedium: text($subheading),
      titleSmall: text($label),
      // O TextField nativo escreve em bodyLarge.
      bodyLarge: body,
      bodyMedium: body,
      bodySmall: text($caption),
      labelLarge: text($label),
      labelMedium: text($caption),
      labelSmall: text($micro),
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface),
    filledButtonTheme: FilledButtonThemeData(
      style:
          button(
            raise: true,
            side: faint || borderWidth > 1
                ? BorderSide(color: controlBorder, width: controlWidth)
                : null,
          ).copyWith(
            backgroundBuilder: fill == .solid
                ? null
                : (context, states, child) => _GradientFill(
                    primary: primary,
                    foreground: scheme.onPrimary,
                    shape: shape($radiusMd),
                    child: child,
                  ),
          ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: button(foreground: scheme.onSurface),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: button(
        raise: true,
        side: BorderSide(color: scheme.outline, width: controlWidth),
        foreground: scheme.onSurface,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: button(foreground: color($link)),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        minimumSize: .all(Size.square(control)),
        // Com a folga fixa de 8, a seta do DropdownMenu sai do centro em campo
        // baixo: o botão dela tem 8 a menos que o campo.
        padding: .all(.all(min(8, max(0, (control - 32) / 2)))),
        shape: .all(shape($radiusMd)),
        tapTargetSize: .shrinkWrap,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: .all(Size(0, control)),
        shape: .all(shape($radiusMd)),
        // O peso marca o ativo mesmo quando a cor quase não aparece.
        textStyle: .resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? text($label).copyWith(fontWeight: .w700)
              : text($label),
        ),
        side: .all(BorderSide(color: scheme.outline, width: controlWidth)),
        backgroundColor: .resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primaryContainer
              : null,
        ),
        foregroundColor: .resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimaryContainer
              : scheme.onSurface,
        ),
      ),
    ),
    inputDecorationTheme: inputs,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: color($ring),
      selectionColor: color($ring).withValues(alpha: 0.3),
      selectionHandleColor: color($ring),
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      elevation: lift($shadowSm),
      shadowColor: glow,
      margin: .zero,
      shape: raised(
        shape($radiusXl, side: container(scheme.outlineVariant)),
        $shadowMd,
      ),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: body,
      inputDecorationTheme: inputs,
      menuStyle: menu,
    ),
    checkboxTheme: CheckboxThemeData(
      side: WidgetStateBorderSide.resolveWith(
        (states) => BorderSide(
          width: 1.5,
          color: states.contains(WidgetState.error)
              ? scheme.error
              : states.contains(WidgetState.selected) &&
                    !states.contains(WidgetState.disabled)
              ? controlBorder
              : scheme.outline,
        ),
      ),
      // Com raio maior a caixa vira um círculo e se confunde com um radio.
      shape: RoundedRectangleBorder(
        borderRadius: .circular(radius($radiusSm).x.clamp(0, 6)),
      ),
    ),
    switchTheme: SwitchThemeData(
      trackOutlineColor: .resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? controlBorder
            : scheme.outline,
      ),
    ),
    chipTheme: ChipThemeData(
      shape: shape(
        $radiusMd,
        side: BorderSide(color: scheme.outlineVariant, width: controlWidth),
      ),
      labelStyle: text($label).copyWith(color: scheme.onSurface),
      selectedColor: scheme.primaryContainer,
    ),
    radioTheme: RadioThemeData(
      fillColor: .resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? scheme.outline
            : states.contains(WidgetState.selected)
            ? controlBorder
            : scheme.outline,
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: controlBorder,
      thumbColor: controlBorder,
      inactiveTrackColor: scheme.surfaceContainerHighest,
      valueIndicatorColor: scheme.inverseSurface,
      valueIndicatorTextStyle: text($label)
          .copyWith(color: scheme.onInverseSurface),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: controlBorder,
      linearTrackColor: scheme.surfaceContainerHighest,
    ),
    // O padrão usa a cor principal, que some quando ela é parecida com o fundo.
    expansionTileTheme: ExpansionTileThemeData(
      iconColor: scheme.onSurface,
      collapsedIconColor: scheme.onSurfaceVariant,
      textColor: scheme.onSurface,
      collapsedTextColor: scheme.onSurface,
    ),
    listTileTheme: ListTileThemeData(
      minTileHeight: control,
      contentPadding: .symmetric(horizontal: space($space4)),
      shape: shape($radiusMd),
      titleTextStyle: text($label).copyWith(color: scheme.onSurface),
      subtitleTextStyle: text($caption)
          .copyWith(color: scheme.onSurfaceVariant),
      selectedColor: scheme.onPrimaryContainer,
      selectedTileColor: scheme.primaryContainer,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainer,
      elevation: lift($shadowLg),
      barrierColor: scheme.scrim,
      shadowColor: glow,
      shape: raised(overlay($radiusXl), $shadowLg),
      titleTextStyle: text($heading).copyWith(color: scheme.onSurface),
      contentTextStyle: body.copyWith(color: scheme.onSurface),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      elevation: lift($shadowLg),
      modalElevation: lift($shadowLg),
      backgroundColor: scheme.surfaceContainer,
      modalBarrierColor: scheme.scrim,
      shape: corner.border(.vertical(top: radius($radiusXl))),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 64,
      elevation: 0,
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.primaryContainer,
      iconTheme: .resolveWith(
        (states) => IconThemeData(
          size: 24,
          color: states.contains(WidgetState.selected)
              ? scheme.onPrimaryContainer
              : scheme.onSurfaceVariant,
        ),
      ),
      labelTextStyle: .resolveWith(
        (states) => text($caption).copyWith(
          fontWeight: states.contains(WidgetState.selected) ? .w600 : .w500,
          color: states.contains(WidgetState.selected)
              ? scheme.onSurface
              : scheme.onSurfaceVariant,
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      elevation: lift($shadowMd),
      color: scheme.surfaceContainer,
      shadowColor: glow,
      shape: raised(overlay($radiusLg), $shadowMd),
      textStyle: body.copyWith(color: scheme.onSurface),
    ),
    menuTheme: MenuThemeData(style: menu),
    tabBarTheme: TabBarThemeData(
      labelStyle: text($label),
      unselectedLabelStyle: text($label),
      labelColor: color($link),
      indicatorColor: color($link),
      unselectedLabelColor: scheme.onSurfaceVariant,
      dividerColor: scheme.outlineVariant,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: .all(radius($radiusSm)),
      ),
      textStyle: text($caption).copyWith(color: scheme.onInverseSurface),
    ),
    snackBarTheme: SnackBarThemeData(
      elevation: lift($shadowMd),
      behavior: .floating,
      shape: shape($radiusLg),
      contentTextStyle: body.copyWith(color: scheme.onInverseSurface),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
      space: 1,
      thickness: 1,
    ),
  );
}

/// Pinta o fundo do app atrás de cada página, para a de baixo não aparecer
/// durante a troca.
class const _BackgroundTransitions(
  final PageTransitionsBuilder inner,
  final Widget Function(Widget child) paint,
) extends PageTransitionsBuilder {
  @override
  Duration get transitionDuration => inner.transitionDuration;

  @override
  Duration get reverseTransitionDuration => inner.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      inner.delegatedTransition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => inner.buildTransitions(
    route,
    context,
    animation,
    secondaryAnimation,
    paint(child),
  );
}

class const _GradientFill({
  required final Color primary,
  required final Color foreground,
  required final OutlinedBorder shape,
  required final Widget? child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final content = child ?? const SizedBox.shrink();
    // O botão tonal, o desabilitado e os de outra cor usam este mesmo tema.
    final fill = context.findAncestorWidgetOfExactType<Material>()?.color;
    if (fill != primary) return content;
    var top = primary;
    for (var amount = 0.28; amount > 0; amount -= 0.04) {
      top = Color.lerp(primary, const Color(0xFFFFFFFF), amount)!;
      if (contrastRatio(foreground, top) >= 4.6) break;
      top = primary;
    }
    return Ink(
      decoration: ShapeDecoration(
        shape: shape,
        gradient: LinearGradient(
          begin: .topCenter,
          end: .bottomCenter,
          colors: [top, primary],
        ),
      ),
      child: content,
    );
  }
}
