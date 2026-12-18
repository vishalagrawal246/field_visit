import 'package:flutter/material.dart';

import '../models/visit.dart';

class SyncSummaryCard extends StatelessWidget {
  const SyncSummaryCard({super.key, required this.visits});

  final List<Visit> visits;

  @override
  Widget build(BuildContext context) {
    final synced = visits.where((visit) => visit.isSynced).length;
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: const Color(0xff315c48),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'A good day starts\none stop at a time.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    height: 1.18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.3,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '$synced of ${visits.length} visits synced',
                  style: const TextStyle(
                    color: Color(0xffd0e1d5),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 57,
            height: 57,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.storefront_outlined,
              color: Colors.white,
              size: 29,
            ),
          ),
        ],
      ),
    );
  }
}
