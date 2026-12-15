import 'package:amil_ui/amil_ui.dart';
import 'package:amil_ui/creator.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'swatches.dart';
import 'settings.dart';
import 'theme_code.dart';

/// Lê `#RGB`, `#RRGGBB` ou `oklch(0.54 0.22 261)`. Nulo quando não entende.
Color? parseColor(String text) {
  final value = text.trim().toLowerCase();
  if (RegExp(r'^#?([0-9a-f]{3}|[0-9a-f]{6})$').hasMatch(value)) {
    var digits = value.replaceFirst('#', '');
    if (digits.length == 3) digits = digits.split('').map((d) => d + d).join();
    return Color(0xFF000000 | int.parse(digits, radix: 16));
  }
  final match = RegExp(
    r'^(?:oklch\()?\s*([\d.]+)(%?)[\s,]+([\d.]+)[\s,]+([\d.]+)\s*\)?$',
  ).firstMatch(value);
  if (match == null) return null;
  final [lightness, chroma, hue] = [
    for (final group in [1, 3, 4]) double.tryParse(match[group]!),
  ];
  if (lightness == null || chroma == null || hue == null) return null;
  final l = match[2] == '%' ? lightness / 100 : lightness;
  if (l > 1 || chroma > 0.5) return null;
  return Oklch.fromDegrees(l, chroma, hue).toColor();
}

String _oklchOf(Color color) {
  final value = Oklch.fromColor(color);
  return '${value.l.toStringAsFixed(3)} ${value.c.toStringAsFixed(3)} '
      '${value.degrees.toStringAsFixed(1)}';
}

/// Área de saturação e brilho, matiz, tom, hex, OKLCH e cores prontas.
class ColorPicker extends StatefulWidget {
  const ColorPicker({
    required this.value,
    required this.onChanged,
    this.contrast,
    super.key,
  });

  final Color value;
  final ValueChanged<Color> onChanged;

  /// O par mais fraco em que esta cor aparece.
  final ContrastIssue? contrast;

  @override
  State<ColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<ColorPicker> {
  // Guardados à parte da cor: no preto e no cinza ela perde o matiz.
  late HSVColor _hsv = HSVColor.fromColor(widget.value);
  late Oklch _tone = Oklch.fromColor(widget.value);

  late final _hex = TextEditingController(text: hexOf(widget.value));
  late final _oklch = TextEditingController(text: _oklchOf(widget.value));
  final _hexFocus = FocusNode();
  final _oklchFocus = FocusNode();
  String? _hexError;
  String? _oklchError;

  @override
  void didUpdateWidget(ColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == oldWidget.value) return;
    if (hexOf(_hsv.toColor()) != hexOf(widget.value)) {
      _hsv = HSVColor.fromColor(widget.value);
    }
    if (hexOf(_tone.toColor()) != hexOf(widget.value)) {
      _tone = Oklch.fromColor(widget.value);
    }
    // Não mexe no campo em que a pessoa está digitando.
    if (!_hexFocus.hasFocus) _hex.text = hexOf(widget.value);
    if (!_oklchFocus.hasFocus) _oklch.text = _oklchOf(widget.value);
  }

  @override
  void dispose() {
    _hex.dispose();
    _oklch.dispose();
    _hexFocus.dispose();
    _oklchFocus.dispose();
    super.dispose();
  }

  void _setHsv(HSVColor hsv) {
    _hsv = hsv;
    _emit(hsv.toColor());
  }

  void _setTone(double lightness) {
    _tone = Oklch(lightness, _tone.c, _tone.h);
    _emit(_tone.toColor());
  }

  void _emit(Color color) {
    _hexError = null;
    _oklchError = null;
    widget.onChanged(color);
  }

  void _remember() => CatalogSettings.of(context).remember(widget.value);

  void _type(String text, {required bool hex}) {
    final color = parseColor(text);
    setState(() {
      if (hex) {
        _hexError = color == null ? 'Use #0F766E' : null;
      } else {
        _oklchError = color == null ? 'Use 0.54 0.22 261' : null;
      }
    });
    if (color != null) widget.onChanged(color);
  }

  @override
  Widget build(BuildContext context) {
    final recent = CatalogSettings.of(context).recent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.space(3),
      children: [
        _Area(hsv: _hsv, onChanged: _setHsv, onEnd: _remember),
        _GradientSlider(
          label: 'Hue',
          max: 360,
          value: _hsv.hue,
          colors: [
            for (var hue = 0; hue <= 360; hue += 60)
              HSVColor.fromAHSV(1, hue % 360, 1, 1).toColor(),
          ],
          format: (value) => '${value.round()}°',
          // 360° é o mesmo que 0°.
          onChanged: (hue) => _setHsv(_hsv.withHue(hue.clamp(0, 359.9))),
          onEnd: _remember,
        ),
        _GradientSlider(
          label: 'Tone',
          max: 1,
          value: _tone.l.clamp(0, 1),
          colors: [
            for (var step = 0; step <= 8; step++)
              Oklch(step / 8, _tone.c, _tone.h).toColor(),
          ],
          format: (value) => '${(value * 100).round()}%',
          onChanged: _setTone,
          onEnd: _remember,
        ),
        TextField(
          controller: _hex,
          focusNode: _hexFocus,
          autocorrect: false,
          decoration: InputDecoration(labelText: 'Hex', errorText: _hexError),
          onChanged: (text) => _type(text, hex: true),
          onSubmitted: (_) => _remember(),
        ),
        TextField(
          controller: _oklch,
          focusNode: _oklchFocus,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: 'OKLCH',
            errorText: _oklchError,
          ),
          onChanged: (text) => _type(text, hex: false),
          onSubmitted: (_) => _remember(),
        ),
        _Swatches(
          colors: {
            ...swatches,
            for (final color in recent)
              if (!swatches.containsValue(color)) hexOf(color): color,
          },
          selected: widget.value,
          onPick: (color) {
            _emit(color);
            _remember();
          },
        ),
        if (widget.contrast case final contrast?) ContrastNote(contrast),
      ],
    );
  }
}

/// Contraste do par, com ícone para quem não distingue as cores.
class ContrastNote extends StatelessWidget {
  const ContrastNote(this.pair, {super.key});

  final ContrastIssue pair;

  @override
  Widget build(BuildContext context) {
    final passes = pair.ratio >= pair.minimum;
    final color = (passes ? $success : $destructive).resolve(context);
    // Para baixo, para 4,49 não aparecer como 4,5.
    String format(double ratio) =>
        ((ratio * 10).floor() / 10).toStringAsFixed(1);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: context.space(2),
      children: [
        Icon(
          passes ? Symbols.check_circle_rounded : Symbols.warning_rounded,
          size: 18,
          color: color,
        ),
        Expanded(
          child: Text(
            '${pair.foreground.name} on ${pair.surface.name}: '
            '${format(pair.ratio)}:1'
            '${passes ? '' : ', needs ${format(pair.minimum)}:1'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _Area extends StatefulWidget {
  const _Area({
    required this.hsv,
    required this.onChanged,
    required this.onEnd,
  });

  final HSVColor hsv;
  final ValueChanged<HSVColor> onChanged;
  final VoidCallback onEnd;

  @override
  State<_Area> createState() => _AreaState();
}

class _AreaState extends State<_Area> {
  static const _height = 150.0;

  bool _focused = false;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final (x, y) = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => (-1, 0),
      LogicalKeyboardKey.arrowRight => (1, 0),
      LogicalKeyboardKey.arrowUp => (0, 1),
      LogicalKeyboardKey.arrowDown => (0, -1),
      _ => (0, 0),
    };
    if (x == 0 && y == 0) return KeyEventResult.ignored;
    if (event is KeyUpEvent) {
      widget.onEnd();
    } else {
      final step = HardwareKeyboard.instance.isShiftPressed ? 0.1 : 0.02;
      widget.onChanged(
        widget.hsv
            .withSaturation((widget.hsv.saturation + x * step).clamp(0, 1))
            .withValue((widget.hsv.value + y * step).clamp(0, 1)),
      );
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final _Area(:hsv, :onChanged, :onEnd) = widget;
      void move(Offset position) => onChanged(
        hsv
            .withSaturation((position.dx / width).clamp(0, 1))
            .withValue(1 - (position.dy / _height).clamp(0, 1)),
      );
      return Semantics(
        label: 'Saturation and brightness',
        value:
            '${(hsv.saturation * 100).round()}% saturation, '
            '${(hsv.value * 100).round()}% brightness',
        hint: 'Use the arrow keys, or the hex field below',
        child: Focus(
          onKeyEvent: _onKey,
          onFocusChange: (focused) => setState(() => _focused = focused),
          child: GestureDetector(
            excludeFromSemantics: true,
            onTapDown: (details) => move(details.localPosition),
            onTapUp: (_) => onEnd(),
            // Os dois eixos, para não perder o gesto para a rolagem do painel.
            onHorizontalDragUpdate: (details) => move(details.localPosition),
            onHorizontalDragEnd: (_) => onEnd(),
            onVerticalDragUpdate: (details) => move(details.localPosition),
            onVerticalDragEnd: (_) => onEnd(),
            child: SizedBox(
              height: _height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(
                          $radiusMd.resolve(context),
                        ),
                        gradient: LinearGradient(
                          colors: [
                            Colors.white,
                            HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(
                          $radiusMd.resolve(context),
                        ),
                        border: Border.all(
                          width: _focused ? 3 : 1,
                          color: (_focused ? $ring : $input).resolve(context),
                        ),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Colors.black],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: hsv.saturation * width - 11,
                    top: (1 - hsv.value) * _height - 11,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hsv.toColor(),
                        // Branco por dentro e preto por fora, visível em toda cor.
                        border: Border.all(width: 3, color: Colors.white),
                        boxShadow: const [
                          BoxShadow(color: Colors.black, spreadRadius: 1),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _GradientSlider extends StatelessWidget {
  const _GradientSlider({
    required this.label,
    required this.max,
    required this.value,
    required this.colors,
    required this.format,
    required this.onChanged,
    required this.onEnd,
  });

  final String label;
  final double max;
  final double value;
  final List<Color> colors;
  final String Function(double value) format;
  final ValueChanged<double> onChanged;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        '$label, ${format(value)}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 12,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: $input.resolve(context)),
              gradient: LinearGradient(colors: colors),
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: Colors.transparent,
              inactiveTrackColor: Colors.transparent,
              thumbColor: $foreground.resolve(context),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            child: Semantics(
              label: label,
              child: Slider(
                max: max,
                value: value,
                semanticFormatterCallback: format,
                onChanged: onChanged,
                onChangeEnd: (_) => onEnd(),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

class _Swatches extends StatelessWidget {
  const _Swatches({
    required this.colors,
    required this.selected,
    required this.onPick,
  });

  final Map<String, Color> colors;
  final Color selected;
  final ValueChanged<Color> onPick;

  @override
  Widget build(BuildContext context) {
    final size = $control.resolve(context);
    return Wrap(
      children: [
        for (final MapEntry(key: name, value: color) in colors.entries)
          Tooltip(
            message: name,
            child: Semantics(
              button: true,
              selected: color == selected,
              child: InkResponse(
                onTap: () => onPick(color),
                radius: size / 2,
                child: SizedBox.square(
                  dimension: size,
                  child: Center(
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                        border: Border.all(color: $input.resolve(context)),
                      ),
                      child: color == selected
                          ? Icon(
                              Symbols.check_rounded,
                              size: 18,
                              color: contrastRatio(Colors.white, color) >= 4.5
                                  ? Colors.white
                                  : Colors.black,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Amostra com contorno, para aparecer também sobre fundo da mesma cor.
class ColorDot extends StatelessWidget {
  const ColorDot(this.color, {this.size = 20, super.key});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      border: Border.all(color: $input.resolve(context)),
    ),
  );
}
