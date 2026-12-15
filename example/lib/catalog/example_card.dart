import 'package:amil_ui/amil_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'code_block.dart';
import 'entry.dart';
import 'page_frame.dart';

class ExampleCard extends StatefulWidget {
  const ExampleCard(this.example, {super.key});

  final Example example;

  @override
  State<ExampleCard> createState() => _ExampleCardState();
}

class _ExampleCardState extends State<ExampleCard> {
  bool _code = false;

  @override
  Widget build(BuildContext context) {
    final example = widget.example;
    return Section(
      title: example.title,
      description: example.description,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: $space3.resolve(context),
        children: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Preview')),
              ButtonSegment(value: true, label: Text('Code')),
            ],
            selected: {_code},
            onSelectionChanged: (selected) =>
                setState(() => _code = selected.single),
          ),
          Card(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all($gutter.resolve(context)),
              child: Stack(
                children: [
                  // A prévia continua montada para não perder o estado.
                  Visibility(
                    visible: !_code,
                    maintainState: true,
                    child: Center(heightFactor: 1, child: example.child),
                  ),
                  if (_code) ExampleCode(file: example.file),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
