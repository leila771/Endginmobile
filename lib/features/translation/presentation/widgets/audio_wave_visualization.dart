import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class AudioWaveVisualization extends StatefulWidget {
  const AudioWaveVisualization({Key? key}) : super(key: key);

  @override
  State<AudioWaveVisualization> createState() => _AudioWaveVisualizationState();
}

class _AudioWaveVisualizationState extends State<AudioWaveVisualization>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(9, (index) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final normalizedIndex = (index - 4).abs() / 4;
              final baseHeight = 16.0 - (normalizedIndex * 12);
              final animationValue = _controller.value;

              double height;
              if (index == 4) {
                // Center bar - tallest
                height = 48 * (0.5 + 0.5 * animationValue);
              } else if (index == 3 || index == 5) {
                height = 40 * (0.6 + 0.4 * animationValue);
              } else if (index == 2 || index == 6) {
                height = 32 * (0.5 + 0.5 * animationValue);
              } else if (index == 1 || index == 7) {
                height = 24 * (0.6 + 0.4 * animationValue);
              } else {
                height = baseHeight * (0.7 + 0.3 * animationValue);
              }

              return Container(
                width: 6,
                height: height,
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(
                    1 - normalizedIndex * 0.6,
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
