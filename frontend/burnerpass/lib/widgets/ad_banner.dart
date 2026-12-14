import 'package:flutter/material.dart';

class AdBanner extends StatelessWidget {
  const AdBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 100,
      decoration: BoxDecoration(
        color: const Color(0xFF1D293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF405069),
        ),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'ADVERTISEMENT',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 10,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: 8),
          Icon(
            Icons.image_outlined,
            color: Colors.white38,
            size: 25,
          ),
          Text(
            'Ad space reserved',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
