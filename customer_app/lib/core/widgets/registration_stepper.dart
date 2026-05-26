import 'package:flutter/material.dart';

class RegistrationStepper extends StatelessWidget {
  final int currentStep;

  const RegistrationStepper({
    super.key,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          _buildStep(1, 'Account', currentStep >= 1),
          _buildLine(currentStep > 1),
          _buildStep(2, 'Details', currentStep >= 2),
          _buildLine(currentStep > 2),
          _buildStep(3, 'Business', currentStep >= 3),
          _buildLine(currentStep > 3),
          _buildStep(4, 'Approval', currentStep >= 4),
        ],
      ),
    );
  }

  Widget _buildStep(int step, String label, bool isActive) {
    bool isCompleted = isActive && step < currentStep;
    bool isCurrent = step == currentStep;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? const Color(0xFF158026) : const Color(0xFF6B7280),
            border: Border.all(
              color: isActive ? const Color(0xFF158026) : const Color(0xFF6B7280),
              width: 1,
            ),
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : Text(
                    '$step',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: isActive ? const Color(0xFF158026) : const Color(0xFF6B7280),
            fontSize: 12,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildLine(bool isCompleted) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 22), // Align with circles
        color: isCompleted ? const Color(0xFF158026) : const Color(0xFFD1D5DB),
      ),
    );
  }
}
