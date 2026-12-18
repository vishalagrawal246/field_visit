import 'package:flutter/material.dart';

import '../models/visit.dart';

class VisitCard extends StatelessWidget {
  const VisitCard({
    super.key,
    required this.visit,
    required this.onRetry,
  });

  final Visit visit;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay.fromDateTime(visit.visitedAt).format(context);
    final color = visit.isSynced
        ? const Color(0xff315c48)
        : const Color(0xffa36408);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 14, 13, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xffedf2ed),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.storefront_outlined,
                color: Color(0xff315c48),
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          visit.shopName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Text(
                        time,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xff7b7f78),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    visit.outcome.label,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xff535a53),
                    ),
                  ),
                  if (visit.note.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    Text(
                      visit.note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xff7b7f78),
                      ),
                    ),
                  ],
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Icon(
                        visit.isSynced ? Icons.cloud_done : Icons.cloud_off,
                        size: 14,
                        color: color,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          visit.isSynced
                              ? 'Synced'
                              : 'Saved on phone · Waiting to sync',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (!visit.isSynced) ...[
                        const Spacer(),
                        InkWell(
                          onTap: onRetry,
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            child: Text(
                              'Retry',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xff315c48),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
