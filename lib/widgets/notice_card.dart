import 'package:flutter/material.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.secondaryContainer,
    child: Padding(padding: const EdgeInsets.all(16), child: Text(message)),
  );
}
