import 'package:material_ui/material_ui.dart';

import 'character.dart';

/// `OutlineInputBorder` com os cantos de [corner], que o nativo só faz em arco.
class CornerInputBorder extends OutlineInputBorder {
  const CornerInputBorder({
    required this.corner,
    super.borderSide,
    super.borderRadius,
    super.gapPadding,
  });

  final AmilCorner corner;

  OutlinedBorder get _shape => corner.border(borderRadius, borderSide);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _shape.getOuterPath(rect, textDirection: textDirection);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _shape.getInnerPath(rect, textDirection: textDirection);

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) => canvas.drawPath(getOuterPath(rect), paint);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) {
    canvas.save();
    if (gapStart != null && gapExtent > 0 && gapPercentage > 0) {
      // Abre espaço para o rótulo na borda de cima.
      final extent = (gapExtent + gapPadding * 2) * gapPercentage;
      final start = textDirection == TextDirection.rtl
          ? gapStart + gapPadding - extent
          : gapStart - gapPadding;
      canvas.clipRect(
        Rect.fromLTWH(
          rect.left + start,
          rect.top - borderSide.width,
          extent,
          borderSide.width * 3,
        ),
        clipOp: .difference,
      );
    }
    _shape.paint(canvas, rect, textDirection: textDirection);
    canvas.restore();
  }

  @override
  CornerInputBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => CornerInputBorder(
    corner: corner,
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
    gapPadding: gapPadding ?? this.gapPadding,
  );

  @override
  CornerInputBorder scale(double t) => CornerInputBorder(
    corner: corner,
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
    gapPadding: gapPadding * t,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is CornerInputBorder && a.corner == corner
      ? _lerp(a, this, t)
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is CornerInputBorder && b.corner == corner
      ? _lerp(this, b, t)
      : super.lerpTo(b, t);

  static CornerInputBorder _lerp(
    CornerInputBorder a,
    CornerInputBorder b,
    double t,
  ) => CornerInputBorder(
    corner: b.corner,
    borderSide: BorderSide.lerp(a.borderSide, b.borderSide, t),
    borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t)!,
    gapPadding: b.gapPadding,
  );

  @override
  bool operator ==(Object other) =>
      other is CornerInputBorder && other.corner == corner && super == other;

  @override
  int get hashCode => Object.hash(super.hashCode, corner);
}
