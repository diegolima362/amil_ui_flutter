import 'package:amil_ui/amil_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';

class BadgeIcon extends StatelessWidget {
  const BadgeIcon({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: const [
      AmilBadge(
        label: 'Paid',
        tone: AmilTone.success,
        icon: Symbols.check_circle_rounded,
      ),
      AmilBadge(
        label: 'Due tomorrow',
        tone: AmilTone.warning,
        icon: Symbols.schedule_rounded,
      ),
      AmilBadge(
        label: 'Overdue',
        tone: AmilTone.destructive,
        icon: Symbols.error_rounded,
      ),
    ],
  );
}
