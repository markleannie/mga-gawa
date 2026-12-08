import 'package:flutter/material.dart';

class ResumeEmptyTabState extends StatelessWidget {
  final String message;

  const ResumeEmptyTabState({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(padding: const EdgeInsets.all(24), child: Text(message)),
    );
  }
}
