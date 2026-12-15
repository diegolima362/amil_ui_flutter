import 'package:amil_ui/amil_ui.dart';
import 'package:material_ui/material_ui.dart';

class TextFieldForm extends StatefulWidget {
  const TextFieldForm({super.key});

  @override
  State<TextFieldForm> createState() => _TextFieldFormState();
}

class _TextFieldFormState extends State<TextFieldForm> {
  final _form = GlobalKey<FormState>();

  void _save() {
    if (!_form.currentState!.validate()) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Details saved.')));
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.space(4),
        children: [
          TextFormField(
            decoration: const InputDecoration(labelText: 'Name'),
            textInputAction: TextInputAction.next,
            validator: (name) =>
                name!.trim().isEmpty ? 'Enter your name.' : null,
          ),
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'name@example.com',
            ),
            keyboardType: TextInputType.emailAddress,
            validator: (email) =>
                RegExp(r'^\S+@\S+\.\S+$').hasMatch(email!.trim())
                ? null
                : 'Enter a valid email.',
          ),
          DropdownMenuFormField<String>(
            expandedInsets: EdgeInsets.zero,
            requestFocusOnTap: false,
            label: const Text('Subject'),
            validator: (subject) =>
                subject == null ? 'Choose a subject.' : null,
            dropdownMenuEntries: const [
              DropdownMenuEntry(value: 'question', label: 'Question'),
              DropdownMenuEntry(value: 'complaint', label: 'Complaint'),
              DropdownMenuEntry(value: 'praise', label: 'Praise'),
            ],
          ),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    ),
  );
}
