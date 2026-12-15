import 'package:material_ui/material_ui.dart';

class TextFieldStates extends StatelessWidget {
  const TextFieldStates({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        TextField(
          obscureText: true,
          decoration: InputDecoration(
            labelText: 'Password',
            helperText: 'Use at least 8 characters.',
          ),
        ),
        TextField(
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Card number',
            errorText: 'Enter the 16 digits on the card.',
          ),
        ),
        TextField(
          enabled: false,
          decoration: InputDecoration(
            labelText: 'Member ID',
            helperText: 'Created after you sign up.',
          ),
        ),
      ],
    ),
  );
}
