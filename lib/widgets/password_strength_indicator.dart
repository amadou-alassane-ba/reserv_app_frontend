import 'package:flutter/material.dart';

class PasswordStrengthIndicator extends StatelessWidget {
  final String password;

  const PasswordStrengthIndicator({super.key, required this.password});

  int getStrength() {
    if (password.isEmpty) return 0;
    if (password.length < 6) return 1;
    if (password.length < 10) return 2;
    return 3;
  }

  Color getColor() {
    switch (getStrength()) {
      case 0:
        return Colors.grey;
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String getText() {
    switch (getStrength()) {
      case 0:
        return '';
      case 1:
        return 'Weak';
      case 2:
        return 'Medium';
      case 3:
        return 'Strong';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: getStrength(),
          child: Container(
            height: 6,
            color: getColor(),
          ),
        ),
        Expanded(
          flex: 3 - getStrength(),
          child: Container(height: 6, color: Colors.grey[300]),
        ),
        const SizedBox(width: 8),
        Text(getText(), style: TextStyle(color: getColor(), fontWeight: FontWeight.bold)),
      ],
    );
  }
}
