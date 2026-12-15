import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'data/help_guides.dart';
import 'theme/caliu_colors.dart';

/// Guies d'ús pas a pas de l'Ajuda (tasca #413, H.U #412).
///
/// Les guies funcionen com un acordió exclusiu: només n'hi ha una d'oberta
/// alhora i obrir-ne una tanca l'anterior. Les guies de processos numeren els
/// passos (1..n) i les de conceptes els marquen amb un punt.
class HelpGuidesScreen extends StatefulWidget {
  const HelpGuidesScreen({super.key, this.guides});

  /// Per als tests; per defecte, les 6 guies de [helpGuides] en l'idioma de
  /// l'app.
  final List<HelpGuide>? guides;

  @override
  State<HelpGuidesScreen> createState() => _HelpGuidesScreenState();
}

class _HelpGuidesScreenState extends State<HelpGuidesScreen> {
  /// Guia oberta, o null si estan totes tancades.
  String? _openId;

  void _toggle(String id) {
    setState(() => _openId = _openId == id ? null : id);
  }

  @override
  Widget build(BuildContext context) {
    final guides = widget.guides ?? helpGuides(AppLocalizations.of(context));
    return Scaffold(
      backgroundColor: CaliuColors.beige,
      appBar: AppBar(
        backgroundColor: CaliuColors.maroonDeep,
        foregroundColor: Colors.white,
        title: Text(AppLocalizations.of(context).helpGuidesTitle),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: guides.length,
        separatorBuilder: (_, _) =>
            const Divider(height: 1, color: CaliuColors.filterBorder),
        itemBuilder: (context, index) {
          final guide = guides[index];
          return _GuideTile(
            guide: guide,
            open: _openId == guide.id,
            onToggle: () => _toggle(guide.id),
          );
        },
      ),
    );
  }
}

class _GuideTile extends StatelessWidget {
  const _GuideTile({
    required this.guide,
    required this.open,
    required this.onToggle,
  });

  final HelpGuide guide;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: open,
          child: ListTile(
            key: ValueKey('help-guide-${guide.id}'),
            onTap: onToggle,
            leading: Icon(guide.icon, color: CaliuColors.red, size: 28),
            title: Text(
              guide.title,
              style: const TextStyle(
                color: CaliuColors.maroon,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              guide.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: CaliuColors.textMuted),
            ),
            trailing: Icon(
              open ? Icons.expand_less : Icons.expand_more,
              color: CaliuColors.maroon,
            ),
          ),
        ),
        if (open)
          Padding(
            key: ValueKey('help-guide-${guide.id}-steps'),
            padding: const EdgeInsets.fromLTRB(8, 0, 16, 12),
            child: Column(
              children: [
                for (var i = 0; i < guide.steps.length; i++)
                  _GuideStepRow(
                    step: guide.steps[i],
                    index: i,
                    count: guide.steps.length,
                    ordered: guide.ordered,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Color del marcador del pas [index] de [count]: de l'ambre del primer pas al
/// vermell de l'últim, per donar sensació de progrés.
Color helpGuideStepColor(int index, int count) {
  final t = count <= 1 ? 0.0 : index / (count - 1);
  return Color.lerp(CaliuColors.amber, CaliuColors.red, t)!;
}

class _GuideStepRow extends StatelessWidget {
  const _GuideStepRow({
    required this.step,
    required this.index,
    required this.count,
    required this.ordered,
  });

  final HelpGuideStep step;
  final int index;
  final int count;
  final bool ordered;

  @override
  Widget build(BuildContext context) {
    final color = helpGuideStepColor(index, count);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      // El número (o el punt) queda centrat amb tot el pas: títol i
      // descripció.
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Center(
              child: ordered
                  ? _StepNumber(number: index + 1, color: color)
                  : _StepDot(color: color),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: const TextStyle(
                    color: CaliuColors.maroon,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  step.description,
                  style: const TextStyle(
                    color: CaliuColors.textMuted,
                    fontSize: 14,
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

class _StepNumber extends StatelessWidget {
  const _StepNumber({required this.number, required this.color});

  final int number;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final dark = ThemeData.estimateBrightnessForColor(color) == Brightness.dark;
    return CircleAvatar(
      key: const ValueKey('help-guide-step-number'),
      radius: 14,
      backgroundColor: color,
      child: Text(
        '$number',
        style: TextStyle(
          color: dark ? Colors.white : CaliuColors.maroonDeep,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Alineat amb la primera línia del títol del pas.
      padding: const EdgeInsets.only(top: 6),
      child: ExcludeSemantics(
        child: Container(
          key: const ValueKey('help-guide-step-dot'),
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
