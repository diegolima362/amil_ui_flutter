import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class TooltipBasic extends StatelessWidget {
  const TooltipBasic({super.key});

  @override
  Widget build(BuildContext context) => Tooltip(
    message: 'Download as PDF',
    child: IconButton(
      onPressed: () {},
      icon: const Icon(Symbols.download_rounded),
    ),
  );
}
