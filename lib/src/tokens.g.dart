// Gerado de tool/tokens.json. Não edite: rode dart run tool/generate_tokens.dart.
// dart format off

import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

const fontFamily = 'Public Sans';

const $background = ColorToken('background');
const $foreground = ColorToken('foreground');
const $card = ColorToken('card');
const $popover = ColorToken('popover');
const $sidebar = ColorToken('sidebar');
const $muted = ColorToken('muted');
const $mutedForeground = ColorToken('muted-foreground');
const $accent = ColorToken('accent');
const $secondary = ColorToken('secondary');
const $secondaryForeground = ColorToken('secondary-foreground');
const $border = ColorToken('border');
const $input = ColorToken('input');
const $primary = ColorToken('primary');
const $primaryBorder = ColorToken('primary-border');
const $primaryHover = ColorToken('primary-hover');
const $primaryForeground = ColorToken('primary-foreground');
const $primarySoft = ColorToken('primary-soft');
const $primarySoftForeground = ColorToken('primary-soft-foreground');
const $link = ColorToken('link');
const $ring = ColorToken('ring');
const $destructive = ColorToken('destructive');
const $destructiveForeground = ColorToken('destructive-foreground');
const $destructiveSoft = ColorToken('destructive-soft');
const $destructiveSoftForeground = ColorToken('destructive-soft-foreground');
const $success = ColorToken('success');
const $successForeground = ColorToken('success-foreground');
const $successSoft = ColorToken('success-soft');
const $successSoftForeground = ColorToken('success-soft-foreground');
const $warning = ColorToken('warning');
const $warningForeground = ColorToken('warning-foreground');
const $warningSoft = ColorToken('warning-soft');
const $warningSoftForeground = ColorToken('warning-soft-foreground');
const $info = ColorToken('info');
const $infoForeground = ColorToken('info-foreground');
const $infoSoft = ColorToken('info-soft');
const $infoSoftForeground = ColorToken('info-soft-foreground');
const $scrim = ColorToken('scrim');
const $chart1 = ColorToken('chart-1');
const $chart2 = ColorToken('chart-2');
const $chart3 = ColorToken('chart-3');
const $chart4 = ColorToken('chart-4');
const $chart5 = ColorToken('chart-5');
const $tagSlate = ColorToken('tag-slate');
const $tagRed = ColorToken('tag-red');
const $tagOrange = ColorToken('tag-orange');
const $tagYellow = ColorToken('tag-yellow');
const $tagGreen = ColorToken('tag-green');
const $tagTeal = ColorToken('tag-teal');
const $tagBlue = ColorToken('tag-blue');
const $tagViolet = ColorToken('tag-violet');
const $tagPink = ColorToken('tag-pink');

const $display = TextStyleToken('display');
const $title = TextStyleToken('title');
const $heading = TextStyleToken('heading');
const $subheading = TextStyleToken('subheading');
const $bodyLg = TextStyleToken('body-lg');
const $body = TextStyleToken('body');
const $label = TextStyleToken('label');
const $caption = TextStyleToken('caption');
const $micro = TextStyleToken('micro');

/// `body` com mouse e `body-lg` em telas de toque.
const $bodyDefault = TextStyleToken('body-default');

const $space1 = SpaceToken('space-1');
const $space2 = SpaceToken('space-2');
const $space3 = SpaceToken('space-3');
const $space4 = SpaceToken('space-4');
const $space5 = SpaceToken('space-5');
const $space6 = SpaceToken('space-6');
const $space8 = SpaceToken('space-8');
const $space10 = SpaceToken('space-10');
const $space12 = SpaceToken('space-12');
const $space16 = SpaceToken('space-16');

/// Margem lateral da página. Muda com a largura da tela.
const $gutter = SpaceToken('gutter');

const $radiusXs = RadiusToken('radius-xs');
const $radiusSm = RadiusToken('radius-sm');
const $radiusMd = RadiusToken('radius-md');
const $radiusLg = RadiusToken('radius-lg');
const $radiusXl = RadiusToken('radius-xl');
const $radius2xl = RadiusToken('radius-2xl');
const $radiusFull = RadiusToken('radius-full');

const $controlSm = DoubleToken('control-sm');
const $controlMd = DoubleToken('control-md');
const $controlLg = DoubleToken('control-lg');
const $touchTarget = DoubleToken('touch-target');

/// Altura padrão de controle: `control-md` com mouse e `control-lg` no toque.
const $control = DoubleToken('control');

const $shadowSm = BoxShadowToken('shadow-sm');
const $shadowMd = BoxShadowToken('shadow-md');
const $shadowLg = BoxShadowToken('shadow-lg');

const $durationFast = DurationToken('duration-fast');
const $durationOverlay = DurationToken('duration-overlay');

abstract final class Breakpoints {
  static const double sm = 640;
  static const double md = 768;
  static const double lg = 1024;
  static const double xl = 1280;
  static const double xxl = 1536;
}

abstract final class Gutters {
  static const double compact = 16;
  static const double medium = 24;
  static const double expanded = 32;
}

abstract final class Durations {
  static const fast = Duration(milliseconds: 150);
  static const overlay = Duration(milliseconds: 200);
}

abstract final class Easings {
  static const out = Cubic(0.23, 1, 0.32, 1);
  static const inOut = Cubic(0.77, 0, 0.175, 1);
}

/// Todas as cores, na ordem de `tool/tokens.json`.
const colorTokens = [
  $background,
  $foreground,
  $card,
  $popover,
  $sidebar,
  $muted,
  $mutedForeground,
  $accent,
  $secondary,
  $secondaryForeground,
  $border,
  $input,
  $primary,
  $primaryBorder,
  $primaryHover,
  $primaryForeground,
  $primarySoft,
  $primarySoftForeground,
  $link,
  $ring,
  $destructive,
  $destructiveForeground,
  $destructiveSoft,
  $destructiveSoftForeground,
  $success,
  $successForeground,
  $successSoft,
  $successSoftForeground,
  $warning,
  $warningForeground,
  $warningSoft,
  $warningSoftForeground,
  $info,
  $infoForeground,
  $infoSoft,
  $infoSoftForeground,
  $scrim,
  $chart1,
  $chart2,
  $chart3,
  $chart4,
  $chart5,
  $tagSlate,
  $tagRed,
  $tagOrange,
  $tagYellow,
  $tagGreen,
  $tagTeal,
  $tagBlue,
  $tagViolet,
  $tagPink,
];

final Map<MixToken<Object>, Object> sharedTokens = {
  $display: const TextStyle(
    fontFamily: 'packages/amil_ui/$fontFamily',
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: -0.56,
  ),
  $title: const TextStyle(
    fontFamily: 'packages/amil_ui/$fontFamily',
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: -0.36,
  ),
  $heading: const TextStyle(
    fontFamily: 'packages/amil_ui/$fontFamily',
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: -0.09,
  ),
  $subheading: const TextStyle(
    fontFamily: 'packages/amil_ui/$fontFamily',
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
    letterSpacing: 0.0,
  ),
  $bodyLg: const TextStyle(
    fontFamily: 'packages/amil_ui/$fontFamily',
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    letterSpacing: 0.0,
  ),
  $body: const TextStyle(
    fontFamily: 'packages/amil_ui/$fontFamily',
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    letterSpacing: 0.0,
  ),
  $label: const TextStyle(
    fontFamily: 'packages/amil_ui/$fontFamily',
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
    letterSpacing: 0.0,
  ),
  $caption: const TextStyle(
    fontFamily: 'packages/amil_ui/$fontFamily',
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    letterSpacing: 0.0,
  ),
  $micro: const TextStyle(
    fontFamily: 'packages/amil_ui/$fontFamily',
    fontSize: 11,
    height: 16 / 11,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
    letterSpacing: 0.22,
  ),
  $space1: 4.0,
  $space2: 8.0,
  $space3: 12.0,
  $space4: 16.0,
  $space5: 20.0,
  $space6: 24.0,
  $space8: 32.0,
  $space10: 40.0,
  $space12: 48.0,
  $space16: 64.0,
  $radiusXs: const Radius.circular(4),
  $radiusSm: const Radius.circular(6),
  $radiusMd: const Radius.circular(8),
  $radiusLg: const Radius.circular(12),
  $radiusXl: const Radius.circular(16),
  $radius2xl: const Radius.circular(24),
  $radiusFull: const Radius.circular(999),
  $controlSm: 32.0,
  $controlMd: 40.0,
  $controlLg: 48.0,
  $touchTarget: 48.0,
};

final Map<MixToken<Object>, Object> lightTokens = {
  $background: const Color(0xFFF3F6F9),
  $foreground: const Color(0xFF14191F),
  $card: const Color(0xFFFFFFFF),
  $popover: const Color(0xFFFFFFFF),
  $sidebar: const Color(0xFFFFFFFF),
  $muted: const Color(0xFFEAEDF1),
  $mutedForeground: const Color(0xFF575E68),
  $accent: const Color(0xFFE4E8ED),
  $secondary: const Color(0xFFDFE3E9),
  $secondaryForeground: const Color(0xFF14191F),
  $border: const Color(0xFFDCE0E5),
  $input: const Color(0xFF81878F),
  $primary: const Color(0xFF1663EB),
  $primaryBorder: const Color(0xFF1663EB),
  $primaryHover: const Color(0xFF1554CF),
  $primaryForeground: const Color(0xFFFAFAFA),
  $primarySoft: const Color(0xFFE5EFFF),
  $primarySoftForeground: const Color(0xFF0A46B9),
  $link: const Color(0xFF1957D2),
  $ring: const Color(0xFF337AEF),
  $destructive: const Color(0xFFCD171E),
  $destructiveForeground: const Color(0xFFFFFFFF),
  $destructiveSoft: const Color(0xFFFFE9E6),
  $destructiveSoftForeground: const Color(0xFF89211E),
  $success: const Color(0xFF167839),
  $successForeground: const Color(0xFFFFFFFF),
  $successSoft: const Color(0xFFD8F8E2),
  $successSoftForeground: const Color(0xFF164F2B),
  $warning: const Color(0xFF9E5700),
  $warningForeground: const Color(0xFFFFFFFF),
  $warningSoft: const Color(0xFFFFF1CF),
  $warningSoftForeground: const Color(0xFF75410B),
  $info: const Color(0xFF0267C7),
  $infoForeground: const Color(0xFFFFFFFF),
  $infoSoft: const Color(0xFFE2F0FF),
  $infoSoftForeground: const Color(0xFF124686),
  $scrim: const Color(0x6614191F),
  $chart1: const Color(0xFF91C5FF),
  $chart2: const Color(0xFF56A2FF),
  $chart3: const Color(0xFF3280FF),
  $chart4: const Color(0xFF165DFC),
  $chart5: const Color(0xFF1447E6),
  $tagSlate: const Color(0xFF637389),
  $tagRed: const Color(0xFFEA3C3F),
  $tagOrange: const Color(0xFFCF5D03),
  $tagYellow: const Color(0xFFA07A0C),
  $tagGreen: const Color(0xFF119245),
  $tagTeal: const Color(0xFF009183),
  $tagBlue: const Color(0xFF337AEF),
  $tagViolet: const Color(0xFF8D5DF8),
  $tagPink: const Color(0xFFE24092),
  $shadowSm: const [
    BoxShadow(color: Color(0x1414191F), offset: Offset(0, 1), blurRadius: 2),
  ],
  $shadowMd: const [
    BoxShadow(color: Color(0x1414191F), offset: Offset(0, 4), blurRadius: 16),
    BoxShadow(color: Color(0x0F14191F), offset: Offset(0, 1), blurRadius: 3),
  ],
  $shadowLg: const [
    BoxShadow(color: Color(0x2914191F), offset: Offset(0, 16), blurRadius: 40),
    BoxShadow(color: Color(0x0F14191F), offset: Offset(0, 2), blurRadius: 6),
  ],
};

final Map<MixToken<Object>, Object> darkTokens = {
  $background: const Color(0xFF131519),
  $foreground: const Color(0xFFF2F4F6),
  $card: const Color(0xFF1B1E22),
  $popover: const Color(0xFF202327),
  $sidebar: const Color(0xFF171A1D),
  $muted: const Color(0xFF24282D),
  $mutedForeground: const Color(0xFFAAB0B8),
  $accent: const Color(0xFF292D32),
  $secondary: const Color(0xFF2E3237),
  $secondaryForeground: const Color(0xFFF2F4F6),
  $border: const Color(0xFF313439),
  $input: const Color(0xFF7B8187),
  $primary: const Color(0xFF1663EB),
  $primaryBorder: const Color(0xFF216AED),
  $primaryHover: const Color(0xFF1554CF),
  $primaryForeground: const Color(0xFFFAFAFA),
  $primarySoft: const Color(0xFF223557),
  $primarySoftForeground: const Color(0xFFC9E0FF),
  $link: const Color(0xFF7DB4FC),
  $ring: const Color(0xFF609EFA),
  $destructive: const Color(0xFFFD7273),
  $destructiveForeground: const Color(0xFF250E0E),
  $destructiveSoft: const Color(0xFF462220),
  $destructiveSoftForeground: const Color(0xFFFDB5B2),
  $success: const Color(0xFF61CB7C),
  $successForeground: const Color(0xFF071B0C),
  $successSoft: const Color(0xFF14301C),
  $successSoftForeground: const Color(0xFF80DBA2),
  $warning: const Color(0xFFF2AF48),
  $warningForeground: const Color(0xFF201301),
  $warningSoft: const Color(0xFF3F280A),
  $warningSoftForeground: const Color(0xFFFBCD68),
  $info: const Color(0xFF59AAF8),
  $infoForeground: const Color(0xFF071727),
  $infoSoft: const Color(0xFF152F4B),
  $infoSoftForeground: const Color(0xFFBCDBFF),
  $scrim: const Color(0x99000000),
  $chart1: const Color(0xFF91C5FF),
  $chart2: const Color(0xFF4B94EB),
  $chart3: const Color(0xFF3280FF),
  $chart4: const Color(0xFF165DFC),
  $chart5: const Color(0xFF1447E6),
  $tagSlate: const Color(0xFF8091A8),
  $tagRed: const Color(0xFFFE5553),
  $tagOrange: const Color(0xFFF87103),
  $tagYellow: const Color(0xFFEBB517),
  $tagGreen: const Color(0xFF20C45F),
  $tagTeal: const Color(0xFF1DB6A5),
  $tagBlue: const Color(0xFF4B8EFE),
  $tagViolet: const Color(0xFF9C78FD),
  $tagPink: const Color(0xFFF452A1),
  $shadowSm: const [
    BoxShadow(color: Color(0x66000000), offset: Offset(0, 1), blurRadius: 2),
  ],
  $shadowMd: const [
    BoxShadow(color: Color(0x73000000), offset: Offset(0, 4), blurRadius: 16),
    BoxShadow(color: Color(0x4D000000), offset: Offset(0, 1), blurRadius: 3),
  ],
  $shadowLg: const [
    BoxShadow(color: Color(0x99000000), offset: Offset(0, 16), blurRadius: 40),
    BoxShadow(color: Color(0x4D000000), offset: Offset(0, 2), blurRadius: 6),
  ],
};
