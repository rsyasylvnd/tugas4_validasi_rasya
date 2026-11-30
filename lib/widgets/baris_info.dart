import 'package:flutter/material.dart';

class BarisInfo extends StatelessWidget {
  final String label;
  final String nilai;

  const BarisInfo({
    super.key,
    required this.label,
    required this.nilai,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(nilai),
          ),
        ],
      ),
    );
  }
}