import 'package:flutter/material.dart';

class EmptyVisitsState extends StatelessWidget {
  const EmptyVisitsState({super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xffe9e9e1)),
        ),
        child: const Column(
          children: [
            Icon(Icons.route_outlined, color: Color(0xff718779), size: 32),
            SizedBox(height: 10),
            Text(
              'No stops logged yet',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4),
            Text(
              'Your visits will show up here, even offline.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Color(0xff73776f)),
            ),
          ],
        ),
      );
}
