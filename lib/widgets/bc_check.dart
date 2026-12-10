import 'package:flutter/material.dart';
import 'package:batik_celaket/core/theme.dart';

class BcCheck extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const BcCheck({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: value ? BC.gold : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: value ? BC.gold : const Color(0xFFD5C7A8), width: 1.6),
        ),
        child: value ? const Icon(Icons.check, size: 18, color: BC.brown) : null,
      ),
    );
  }
}
