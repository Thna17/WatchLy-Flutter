import 'package:flutter/material.dart';

class MovieLoadError extends StatelessWidget {
  const MovieLoadError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white70, fontSize: 14),
      ),
    );
  }
}
