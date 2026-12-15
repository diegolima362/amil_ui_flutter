import 'package:material_ui/material_ui.dart';

class AccordionBasic extends StatelessWidget {
  const AccordionBasic({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExpansionTile(
          title: Text('How do I reschedule?'),
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Open the appointment and pick another time up to 24 hours before.',
              ),
            ),
          ],
        ),
        ExpansionTile(
          title: Text('Can I bring someone?'),
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Text('Yes, one person per appointment.'),
            ),
          ],
        ),
      ],
    ),
  );
}
