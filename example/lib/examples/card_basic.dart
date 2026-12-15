import 'package:amil_ui/amil_ui.dart';
import 'package:material_ui/material_ui.dart';

class CardBasic extends StatelessWidget {
  const CardBasic({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Card(
      child: Padding(
        padding: EdgeInsets.all(context.space(5)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: context.space(2),
          children: [
            Text(
              'Next appointment',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Text('Dr. Helena Prado, cardiology'),
            const Text('Thursday, May 14, at 9:30. Arrive 15 minutes early.'),
          ],
        ),
      ),
    ),
  );
}
