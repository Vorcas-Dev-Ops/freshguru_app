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
  final List<String> vegetableAssets = [
    'assets/images/broclie.png',
    'assets/images/capcicum.png',
    'assets/images/tomato.png',
    'assets/images/brinjal.png'
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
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
          height: 160,
          width: 240,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final items = List.generate(vegetableAssets.length, (index) {
                final double offsetAngle = (index * -math.pi / 2) + math.pi / 2;
                final double currentAngle = (_controller.value * 2 * math.pi) + offsetAngle;
                
                double normalizedAngle = currentAngle % (2 * math.pi);
                if (normalizedAngle < 0) normalizedAngle += 2 * math.pi;
                
                final double sinA = math.sin(normalizedAngle);
                final double cosA = math.cos(normalizedAngle);
                
                final double x = 100.0 * cosA;
                final double y = -70.0 * sinA;
                
                return _VegetableItemData(
                  index: index,
                  assetPath: vegetableAssets[index],
                  x: x,
                  y: y,
                  sinA: sinA,
                );
              });
              
              items.sort((a, b) => a.sinA.compareTo(b.sinA));

              return Stack(
                alignment: Alignment.center,
                children: items.map((item) {
                  if (item.sinA < -0.1) return const SizedBox.shrink();
                  
                  final double scale = 0.5 + 0.5 * item.sinA;
                  final double opacity = (item.sinA * 2.5).clamp(0.0, 1.0);
                  
                  return Transform.translate(
                    offset: Offset(item.x, item.y + 40),
                    child: Transform.scale(
                      scale: scale,
                      child: Opacity(
                        opacity: opacity,
                        child: Image.asset(
                          item.assetPath,
                          width: 80,
                          height: 80,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
        if (widget.showText) ...[
          const SizedBox(height: 10),
          const Text(
            'Delivery partner',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
              color: Color(0xFF008000), 
            ),
          ),
        ]
      ],
    );
  }
}

class _VegetableItemData {
  final int index;
  final String assetPath;
  final double x;
  final double y;
  final double sinA;

  _VegetableItemData({
    required this.index,
    required this.assetPath,
    required this.x,
    required this.y,
    required this.sinA,
  });
}
