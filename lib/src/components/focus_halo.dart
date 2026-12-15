import 'package:flutter/widgets.dart';

import '../tokens.g.dart';

class const FocusHalo({
  required final bool focused,
  required final double radius,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: .circular(radius),
      boxShadow: focused
          ? [BoxShadow(color: $ring.resolve(context), spreadRadius: 2)]
          : null,
    ),
    child: child,
  );
}
