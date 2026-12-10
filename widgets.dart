import 'package:flutter/material.dart';

import 'constants.dart';
import 'services.dart';

class MemberAvatar extends StatelessWidget {
  final String? path;
  final String initial;
  final double radius;

  const MemberAvatar({
    super.key,
    required this.path,
    required this.initial,
    this.radius = 22,
  });

  Widget _fallback() => CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFFF2EAD9),
        child: Text(
          initial.isNotEmpty ? initial[0].toUpperCase() : '?',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
            fontSize: radius * 0.8,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (path == null || path!.isEmpty) return _fallback();
    return FutureBuilder<String?>(
      future: photoUrl(path!),
      builder: (context, snap) {
        final url = snap.data;
        if (url == null) return _fallback();
        return CircleAvatar(
          radius: radius,
          backgroundColor: const Color(0xFFF2EAD9),
          backgroundImage: NetworkImage(url),
        );
      },
    );
  }
}

void showMsg(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text), backgroundColor: error ? Colors.redAccent : navy),
  );
}
