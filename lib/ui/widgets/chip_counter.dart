import 'package:flutter/material.dart';

/// An integer that rolls to its new value instead of jumping.
class ChipCounter extends StatelessWidget {
  const ChipCounter({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 450),
  });

  final int value;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOut,
      builder: (context, current, _) =>
          Text('${current.round()}', style: style),
    );
  }
}
