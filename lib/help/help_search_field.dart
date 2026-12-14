import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';
import '../widgets/caliu_search_field.dart';

/// Cercador de les seccions d'ajuda (preguntes freqüents i glossari).
class HelpSearchField extends StatelessWidget {
  const HelpSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: controller,
        style: CaliuSearchFieldStyle.textStyle,
        cursorColor: CaliuSearchFieldStyle.foregroundColor,
        decoration: CaliuSearchFieldStyle.decoration(hintText: hintText),
        onChanged: onChanged,
      ),
    );
  }
}

/// Missatge centrat quan una cerca de l'ajuda no troba res.
class HelpEmptyResults extends StatelessWidget {
  const HelpEmptyResults({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: CaliuColors.textMuted),
        ),
      ),
    );
  }
}
