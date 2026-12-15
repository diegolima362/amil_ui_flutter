import 'package:material_ui/material_ui.dart';

class SliderDisabled extends StatelessWidget {
  const SliderDisabled({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: const Slider(value: 0.7, onChanged: null),
  );
}
