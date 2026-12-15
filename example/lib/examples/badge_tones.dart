import 'package:amil_ui/amil_ui.dart';
import 'package:flutter/widgets.dart';

class BadgeTones extends StatelessWidget {
  const BadgeTones({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: const [
      AmilBadge(label: 'Draft'),
      AmilBadge(label: 'New', tone: AmilTone.primary),
      AmilBadge(label: 'Approved', tone: AmilTone.success),
      AmilBadge(label: 'Pending', tone: AmilTone.warning),
      AmilBadge(label: 'Rejected', tone: AmilTone.destructive),
      AmilBadge(label: 'In review', tone: AmilTone.info),
    ],
  );
}
