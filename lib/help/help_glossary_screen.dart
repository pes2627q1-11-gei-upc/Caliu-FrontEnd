import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';
import 'help_glossary.dart';
import 'help_scaffold.dart';
import 'help_search_field.dart';

/// Glossari dels termes propis de Caliu (HU #422).
class HelpGlossaryScreen extends StatefulWidget {
  const HelpGlossaryScreen({super.key});

  @override
  State<HelpGlossaryScreen> createState() => _HelpGlossaryScreenState();
}

class _HelpGlossaryScreenState extends State<HelpGlossaryScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final terms = filterGlossary(helpGlossary(strings), _search.text);

    return HelpScaffold(
      title: strings.helpGlossaryTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HelpSearchField(
            key: const ValueKey('help-glossary-search'),
            controller: _search,
            hintText: strings.helpGlossarySearchHint,
            onChanged: (_) => setState(() {}),
          ),
          Expanded(
            child: terms.isEmpty
                ? HelpEmptyResults(
                    key: const ValueKey('help-glossary-empty'),
                    text: strings.helpGlossaryEmpty,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: terms.length,
                    separatorBuilder: (_, _) => const Divider(
                      height: 1,
                      color: CaliuColors.filterBorder,
                    ),
                    itemBuilder: (context, index) {
                      final term = terms[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              term.term,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: CaliuColors.maroonDeep,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              term.definition,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: CaliuColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
