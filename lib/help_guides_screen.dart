import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'data/help_guides.dart';
import 'theme/caliu_colors.dart';

/// Step-by-step Help usage guides (task #413, H.U #412).
///
/// The guides work as an exclusive accordion: only one is open
/// at a time and opening one closes the previous one. Process guides number the
/// steps (1..n) and concept guides mark them with a bullet.
class HelpGuidesScreen extends StatefulWidget {
  const HelpGuidesScreen({super.key, this.guides});

  /// For tests; by default, the 6 guides of [helpGuides] in the language of
  /// the app.
  final List<HelpGuide>? guides;

  @override
  State<HelpGuidesScreen> createState() => _HelpGuidesScreenState();
}

class _HelpGuidesScreenState extends State<HelpGuidesScreen> {
  /// Open guide, or null if they are all closed.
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

/// Color of the marker of step [index] of [count]: from the amber of the first
/// step to the red of the last, to give a sense of progress.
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
      // The number (or the bullet) stays centered with the whole step: title
      // and description.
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

/// Large step number, in its color between yellow and red.
class _StepNumber extends StatelessWidget {
  const _StepNumber({required this.number, required this.color});

  final int number;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$number',
      key: const ValueKey('help-guide-step-number'),
      style: TextStyle(
        color: color,
        fontSize: 26,
        height: 1.1,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        key: const ValueKey('help-guide-step-dot'),
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
