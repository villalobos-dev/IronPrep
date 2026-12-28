import 'package:flutter/material.dart';

import '../theme/app_sizes.dart';

/// A page with a title and text only.
class InfoScreen extends StatelessWidget {
  const InfoScreen({required this.title, required this.text, super.key});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.gap),
        child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
      ),
    );
  }
}
