import 'package:material_ui/material_ui.dart';

class SliderDivisions extends StatefulWidget {
  const SliderDivisions({super.key});

  @override
  State<SliderDivisions> createState() => _SliderDivisionsState();
}

class _SliderDivisionsState extends State<SliderDivisions> {
  double _distance = 10;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text('Maximum distance: ${_distance.round()} km'),
        Slider(
          min: 5,
          max: 50,
          divisions: 9,
          value: _distance,
          label: '${_distance.round()} km',
          onChanged: (distance) => setState(() => _distance = distance),
        ),
      ],
    ),
  );
}
