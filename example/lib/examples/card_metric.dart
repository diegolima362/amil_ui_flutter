import 'package:amil_ui/amil_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class CardMetric extends StatelessWidget {
  const CardMetric({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 280),
    child: Card(
      child: Padding(
        padding: EdgeInsets.all(context.space(5)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: context.space(2),
          children: [
            Text('Visits today', style: Theme.of(context).textTheme.titleSmall),
            Text('128', style: Theme.of(context).textTheme.displaySmall),
            const AmilBadge(
              label: '12% more than yesterday',
              tone: AmilTone.success,
              icon: Symbols.trending_up_rounded,
            ),
          ],
        ),
      ),
    ),
  );
}
