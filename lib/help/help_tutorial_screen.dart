import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';
import 'help_scaffold.dart';
import 'help_tutorial.dart';

/// Quick 5-step Caliu tutorial (HU #426). The state is local: it is not
/// saved anywhere.
class HelpTutorialScreen extends StatefulWidget {
  const HelpTutorialScreen({super.key});

  @override
  State<HelpTutorialScreen> createState() => _HelpTutorialScreenState();
}

class _HelpTutorialScreenState extends State<HelpTutorialScreen> {
  int _index = 0;
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final steps = helpTutorial(strings);

    return HelpScaffold(
      title: strings.helpTutorialTitle,
      body: _done
          ? _TutorialDone(
              onRestart: () => setState(() {
                _index = 0;
                _done = false;
              }),
            )
          : _TutorialPage(
              step: steps[_index],
              index: _index,
              count: steps.length,
              onPrevious: _index == 0 ? null : () => setState(() => _index--),
              onNext: () => setState(() {
                if (_index == steps.length - 1) {
                  _done = true;
                } else {
                  _index++;
                }
              }),
            ),
    );
  }
}

class _TutorialPage extends StatelessWidget {
  const _TutorialPage({
    required this.step,
    required this.index,
    required this.count,
    required this.onPrevious,
    required this.onNext,
  });

  final TutorialStep step;
  final int index;
  final int count;
  final VoidCallback? onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final last = index == count - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            strings.helpTutorialStepCounter(index + 1, count),
            style: const TextStyle(fontSize: 14, color: CaliuColors.textMuted),
          ),
          const SizedBox(height: 8),
          _ProgressBar(index: index, count: count),
          // The content takes all the remaining space: the buttons do not move
          // from one step to another.
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: SingleChildScrollView(
                key: ValueKey('help-tutorial-step-$index'),
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    Icon(step.icon, size: 48, color: CaliuColors.red),
                    const SizedBox(height: 12),
                    Text(
                      step.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: CaliuColors.maroonDeep,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      step.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.45,
                        color: CaliuColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _Tips(title: strings.helpTutorialTips, tips: step.tips),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              IconButton.outlined(
                key: const ValueKey('help-tutorial-previous'),
                tooltip: strings.helpTutorialPrevious,
                onPressed: onPrevious,
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  key: const ValueKey('help-tutorial-next'),
                  onPressed: onNext,
                  style: FilledButton.styleFrom(
                    backgroundColor: CaliuColors.red,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: Icon(last ? Icons.check : Icons.arrow_forward),
                  label: Text(
                    last
                        ? strings.helpTutorialFinish
                        : strings.helpTutorialNext,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Progress bar with one segment per step; done ones and the current one,
/// filled.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: Container(
              key: ValueKey('help-tutorial-segment-$i'),
              height: 6,
              margin: EdgeInsets.only(right: i == count - 1 ? 0 : 4),
              decoration: BoxDecoration(
                color: i <= index ? CaliuColors.red : Colors.transparent,
                border: Border.all(
                  color: i <= index
                      ? CaliuColors.red
                      : CaliuColors.filterBorder,
                ),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
      ],
    );
  }
}

class _Tips extends StatelessWidget {
  const _Tips({required this.title, required this.tips});

  final String title;
  final List<String> tips;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CaliuColors.beigeCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: CaliuColors.maroon,
            ),
          ),
          const SizedBox(height: 6),
          for (final tip in tips)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '• $tip',
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: CaliuColors.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TutorialDone extends StatelessWidget {
  const _TutorialDone({required this.onRestart});

  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Center(
      key: const ValueKey('help-tutorial-done'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, size: 64, color: Colors.green),
            const SizedBox(height: 16),
            Text(
              strings.helpTutorialDoneTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: CaliuColors.maroonDeep,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              strings.helpTutorialDoneBody,
              textAlign: TextAlign.center,
              style: const TextStyle(color: CaliuColors.textMuted),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              key: const ValueKey('help-tutorial-restart'),
              onPressed: onRestart,
              icon: const Icon(Icons.replay),
              label: Text(strings.helpTutorialRestart),
              style: OutlinedButton.styleFrom(
                foregroundColor: CaliuColors.red,
                side: const BorderSide(color: CaliuColors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
