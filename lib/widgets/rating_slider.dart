
import 'package:flutter/material.dart';

class RatingSliderItem extends StatefulWidget {
  final double currentValue;
  final ValueChanged<double> onChanged;

  const RatingSliderItem({
    super.key,
    required this.currentValue,
    required this.onChanged,
  });

  @override
  _RatingSliderItemState createState() => _RatingSliderItemState();
}

class _RatingSliderItemState extends State<RatingSliderItem> {
  late double value;

  @override
  void initState() {
    super.initState();
    value = widget.currentValue;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Slider(
          value: value,
          min: 0,
          max: 5,
          divisions: 10,
          label: value.toString(),
          onChanged: (newValue) {
            setState(() => value = newValue);
            widget.onChanged(newValue);
          },
        ),
      ],
    );
  }
}

class DropdownSliderItem extends StatelessWidget {
  final double currentValue;
  final ValueChanged<double> onChanged;

  const DropdownSliderItem({
    super.key,
    required this.currentValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: RatingSliderItem(
        currentValue: currentValue,
        onChanged: onChanged,
      ),
    );
  }
}
