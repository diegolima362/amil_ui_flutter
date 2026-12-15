import 'package:amil_ui/amil_ui.dart';
import 'package:material_ui/material_ui.dart';

class CardActions extends StatelessWidget {
  const CardActions({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Card(
      child: Padding(
        padding: EdgeInsets.all(context.space(5)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.space(4),
          children: [
            Text(
              'Invite to the team',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Email',
                hintText: 'name@company.com',
              ),
            ),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: context.space(2),
              runSpacing: context.space(2),
              children: [
                TextButton(onPressed: () {}, child: const Text('Cancel')),
                FilledButton(onPressed: () {}, child: const Text('Invite')),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
