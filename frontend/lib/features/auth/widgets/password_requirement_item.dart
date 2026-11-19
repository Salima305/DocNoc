import 'package:flutter/material.dart';

class PasswordRequirementItem extends StatelessWidget {
  final String text;
  final bool isSatisfied;

  const PasswordRequirementItem({
    super.key,
    required this.text,
    required this.isSatisfied,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          isSatisfied ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 16,
          color: isSatisfied ? Colors.green : Colors.grey,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: isSatisfied ? Colors.green : Colors.grey,
          ),
        ),
      ],
    );
  }
}
