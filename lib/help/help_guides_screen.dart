import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';
import 'help_accordion.dart';
import 'help_guides.dart';
import 'help_scaffold.dart';

/// Guies d'ús pas a pas (HU #412). Només n'hi ha una d'oberta alhora.
class HelpGuidesScreen extends StatefulWidget {
  const HelpGuidesScreen({super.key});

  @override
  State<HelpGuidesScreen> createState() => _HelpGuidesScreenState();
}

class _HelpGuidesScreenState extends State<HelpGuidesScreen> {
  String? _openId;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return HelpScaffold(
      title: strings.helpGuidesTitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final guide in helpGuides(strings))
              HelpAccordionItem(
                key: ValueKey('help-guide-${guide.id}'),
                leading: Icon(guide.icon, color: CaliuColors.red),
                title: guide.title,
                subtitle: guide.subtitle,
                expanded: _openId == guide.id,
                onToggle: () => setState(
                  () => _openId = _openId == guide.id ? null : guide.id,
                ),
                child: Column(
                  children: [
                    for (final (index, step) in guide.steps.indexed)
                      _GuideStep(
                        step: step,
                        marker: guide.ordered ? '${index + 1}' : '•',
                        color: guideStepColor(index, guide.steps.length),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GuideStep extends StatelessWidget {
  const _GuideStep({
    required this.step,
    required this.marker,
    required this.color,
  });

  final HelpGuideStep step;
  final String marker;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      // El número queda centrat amb tot el pas (títol i descripció).
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              marker,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                height: 1.1,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: CaliuColors.maroonDeep,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  step.description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: CaliuColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
