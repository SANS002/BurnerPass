import 'package:flutter/material.dart';

class StatusCard extends StatelessWidget {
  final bool isAccessible;
  final DateTime? expiresAt;

  const StatusCard({
    super.key,
    required this.isAccessible,
    this.expiresAt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1D293B),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isAccessible ? Icons.check_circle : Icons.cancel,
                color: isAccessible ? Colors.greenAccent : Colors.redAccent,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isAccessible
                      ? 'Secret is available'
                      : 'Secret is unavailable',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isAccessible ? Colors.greenAccent : Colors.redAccent,
                  ),
                ),
              ),
            ],
          ),
          if (expiresAt != null) ...[
            const SizedBox(height: 15),
            const Text(
              'Expires at:',
              style: TextStyle(
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              expiresAt!.toLocal().toString(),
              style: const TextStyle(
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
