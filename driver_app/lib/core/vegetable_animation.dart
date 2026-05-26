import 'package:flutter/material.dart';
import 'dart:math' as math;

class VegetableAnimation extends StatefulWidget {
  final bool showText;
  
  const VegetableAnimation({super.key, this.showText = true});

  @override
  State<VegetableAnimation> createState() => _VegetableAnimationState();
}

class _VegetableAnimationState extends State<VegetableAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<String> vegetables = ['🥦', '🍆', '🍅', '🫑'];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 120,
          width: 120,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: List.generate(vegetables.length, (index) {
                  // Calculate the angle for each vegetable so they are evenly spaced
                  final double offsetAngle = index * (2 * math.pi / vegetables.length);
                  // The current rotation based on the animation controller
                  final double currentAngle = (_controller.value * 2 * math.pi) + offsetAngle;
                  const double radius = 40.0;
                  
                  return Transform.translate(
                    offset: Offset(
                      radius * math.cos(currentAngle),
                      radius * math.sin(currentAngle),
                    ),
                    child: Text(
                      vegetables[index],
                      style: const TextStyle(fontSize: 32),
                    ),
                  );
                }),
              );
            },
          ),
        ),
        if (widget.showText) ...[
          const SizedBox(height: 30),
          const Text(
            'Delivery partner',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
              color: Color(0xFF008000), // A pleasant green color matching the mockup
            ),
          ),
        ]
      ],
    );
  }
}
