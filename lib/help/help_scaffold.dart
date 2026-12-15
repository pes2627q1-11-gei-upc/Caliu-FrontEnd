import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';

/// Common structure of the help screens: beige background and maroon bar.
class HelpScaffold extends StatelessWidget {
  const HelpScaffold({super.key, required this.title, required this.body});

  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        backgroundColor: CaliuColors.maroonDeep,
        foregroundColor: Colors.white,
        title: Text(title),
      ),
      body: SafeArea(top: false, child: body),
    );
  }
}
