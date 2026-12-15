import 'package:material_ui/material_ui.dart';

class SliderBasic extends StatefulWidget {
  const SliderBasic({super.key});

  @override
  State<SliderBasic> createState() => _SliderBasicState();
}

class _SliderBasicState extends State<SliderBasic> {
  double _volume = 40;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Slider(
      max: 100,
      value: _volume,
      label: '${_volume.round()}%',
      semanticFormatterCallback: (volume) => '${volume.round()}%',
      onChanged: (volume) => setState(() => _volume = volume),
    ),
  );
}
