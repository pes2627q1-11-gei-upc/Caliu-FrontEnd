import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';
import '../widgets/caliu_search_field.dart';
import 'help_accordion.dart';
import 'help_faq.dart';
import 'help_scaffold.dart';

/// Preguntes freqüents amb cerca i categories (HU #416).
class HelpFaqScreen extends StatefulWidget {
  const HelpFaqScreen({super.key, this.initialFaqId});

  /// Pregunta que surt oberta en entrar (p. ex. des d'un error de check-in).
  final String? initialFaqId;

  @override
  State<HelpFaqScreen> createState() => _HelpFaqScreenState();
}

class _HelpFaqScreenState extends State<HelpFaqScreen> {
  final _search = TextEditingController();
  FaqCategory? _category;
  late String? _openId = widget.initialFaqId;
  final _initialKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.initialFaqId == null) return;
    // La pregunta demanada pot ser a baix de tot: es porta a la vista.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _initialKey.currentContext;
      if (target != null && target.mounted) {
        Scrollable.ensureVisible(target, alignment: 0.1);
      }
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setCategory(FaqCategory? category) {
    setState(() {
      _category = category;
      _openId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final faqs = filterFaqs(helpFaqs(strings), _category, _search.text);

    return HelpScaffold(
      title: strings.helpFaqsTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              key: const ValueKey('help-faq-search'),
              controller: _search,
              style: CaliuSearchFieldStyle.textStyle,
              cursorColor: CaliuSearchFieldStyle.foregroundColor,
              decoration: CaliuSearchFieldStyle.decoration(
                hintText: strings.helpFaqSearchHint,
              ),
              onChanged: (_) => setState(() => _openId = null),
            ),
          ),
          SizedBox(
            height: 48,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _CategoryChip(
                    label: strings.helpFaqCategoryAll,
                    selected: _category == null,
                    onTap: () => _setCategory(null),
                  ),
                  for (final category in FaqCategory.values)
                    _CategoryChip(
                      label: faqCategoryLabel(strings, category),
                      selected: _category == category,
                      onTap: () => _setCategory(category),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: faqs.isEmpty
                ? Center(
                    key: const ValueKey('help-faq-empty'),
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        strings.helpFaqEmpty,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: CaliuColors.textMuted),
                      ),
                    ),
                  )
                // No és lazy (són poques preguntes) perquè es pugui portar a
                // la vista la pregunta inicial.
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final faq in faqs)
                          HelpAccordionItem(
                            key: faq.id == widget.initialFaqId
                                ? _initialKey
                                : ValueKey('help-faq-${faq.id}'),
                            title: faq.question,
                            expanded: _openId == faq.id,
                            onToggle: () => setState(
                              () => _openId = _openId == faq.id ? null : faq.id,
                            ),
                            child: Text(
                              faq.answer,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.45,
                                color: CaliuColors.textMuted,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: CaliuColors.chip,
        backgroundColor: CaliuColors.beigeCard,
        side: BorderSide(
          color: selected ? CaliuColors.chip : CaliuColors.filterBorder,
        ),
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : CaliuColors.chip,
        ),
      ),
    );
  }
}
