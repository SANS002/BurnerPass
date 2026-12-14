import 'package:flutter/material.dart';

class ExpirySelector extends StatelessWidget {
  final int selectedTtl;
  final ValueChanged<int> onChanged;

  const ExpirySelector({
    super.key,
    required this.selectedTtl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Expiration time',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          value: selectedTtl,
          dropdownColor: const Color(0xFF1D293B),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF1D293B),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          items: const [
            DropdownMenuItem(
              value: 1,
              child: Text('1 hour'),
            ),
            DropdownMenuItem(
              value: 24,
              child: Text('24 hours'),
            ),
            DropdownMenuItem(
              value: 72,
              child: Text('3 days'),
            ),
            DropdownMenuItem(
              value: 168,
              child: Text('7 days'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              onChanged(value);
            }
          },
        ),
      ],
    );
  }
}
