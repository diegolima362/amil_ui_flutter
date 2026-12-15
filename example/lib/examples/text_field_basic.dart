import 'package:material_ui/material_ui.dart';

class TextFieldBasic extends StatelessWidget {
  const TextFieldBasic({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: const TextField(
      keyboardType: TextInputType.emailAddress,
      autofillHints: [AutofillHints.email],
      decoration: InputDecoration(
        labelText: 'Email',
        hintText: 'name@example.com',
        helperText: 'We will send the confirmation here.',
      ),
    ),
  );
}
