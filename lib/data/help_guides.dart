import 'package:flutter/widgets.dart';

/// Un pas d'una guia d'ús de l'Ajuda (H.U #412).
class HelpGuideStep {
  const HelpGuideStep({required this.title, required this.description});

  /// Títol curt. A les guies de processos, amb el verb en imperatiu.
  final String title;

  /// Una frase que diu on és l'acció a l'app.
  final String description;
}

/// Una guia d'ús de l'Ajuda (H.U #412): icona, títol, subtítol d'una línia i
/// els passos.
class HelpGuide {
  const HelpGuide({
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.steps,
    this.ordered = true,
  });

  /// Identificador estable, independent de l'idioma.
  final String id;
  final IconData icon;
  final String title;
  final String subtitle;
  final List<HelpGuideStep> steps;

  /// Guia de procés (passos numerats 1..n) o de conceptes (passos amb punt).
  final bool ordered;
}
