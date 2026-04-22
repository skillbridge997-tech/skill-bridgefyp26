import 'package:flutter/material.dart';

class SessionsTab extends StatelessWidget {
  const SessionsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Sessions'),
      ),
      body: const Center(
        child: Text(
          'Sessions Screen',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}