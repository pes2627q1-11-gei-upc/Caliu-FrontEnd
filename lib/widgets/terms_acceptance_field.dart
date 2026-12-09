import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../terms_screen.dart';
import '../theme/caliu_colors.dart';

/// Codi del missatge quan es prova de crear el compte sense acceptar els
/// termes. Es tradueix amb [localizeMessage].
const termsRequiredMessage = 'i18n.registerTermsRequired';

/// Casella obligatòria d'acceptació dels termes d'ús i la política de
/// privacitat al registre (H.U #29, tasca #297).
///
/// És un camp del [Form]: si no està marcada, `validate()` falla i es
/// mostra [termsRequiredMessage], de manera que no es pot crear el compte
/// sense acceptar-los.
class TermsAcceptanceField extends FormField<bool> {
  TermsAcceptanceField({
    super.key,
    super.onSaved,
    ValueChanged<bool>? onChanged,
    ValueChanged<TermsSection>? onOpenTerms,
    super.enabled,
  }) : super(
         initialValue: false,
         validator: (accepted) =>
             accepted == true ? null : termsRequiredMessage,
         builder: (field) {
           void toggle(bool? value) {
             final accepted = value ?? false;
             field.didChange(accepted);
             onChanged?.call(accepted);
           }

           return _TermsAcceptanceView(
             accepted: field.value ?? false,
             errorText: field.errorText,
             enabled: field.widget.enabled,
             onChanged: toggle,
             onOpenTerms: onOpenTerms,
           );
         },
       );
}

class _TermsAcceptanceView extends StatefulWidget {
  const _TermsAcceptanceView({
    required this.accepted,
    required this.errorText,
    required this.enabled,
    required this.onChanged,
    required this.onOpenTerms,
  });

  final bool accepted;
  final String? errorText;
  final bool enabled;
  final ValueChanged<bool?> onChanged;

  /// Obre el document de l'enllaç tocat a [TermsScreen] (tasca #298). Si és
  /// null, es mostren sense enllaç.
  final ValueChanged<TermsSection>? onOpenTerms;

  @override
  State<_TermsAcceptanceView> createState() => _TermsAcceptanceViewState();
}

class _TermsAcceptanceViewState extends State<_TermsAcceptanceView> {
  // Un per enllaç; s'alliberen a dispose() (no es creen a cada build).
  final _termsLink = TapGestureRecognizer();
  final _privacyLink = TapGestureRecognizer();

  @override
  void dispose() {
    _termsLink.dispose();
    _privacyLink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final onOpenTerms = widget.onOpenTerms;
    final accepted = widget.accepted;
    final hasError = widget.errorText != null;
    final textStyle = TextStyle(
      color: hasError ? CaliuColors.red : CaliuColors.textMuted,
      height: 1.35,
    );
    final linkStyle = TextStyle(
      color: CaliuColors.maroon,
      fontWeight: FontWeight.w600,
      decoration: onOpenTerms != null ? TextDecoration.underline : null,
    );
    TextSpan link(
      String text,
      TapGestureRecognizer recognizer,
      TermsSection section,
    ) => TextSpan(
      text: text,
      style: linkStyle,
      recognizer: onOpenTerms == null
          ? null
          : (recognizer..onTap = () => onOpenTerms(section)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MergeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                key: const ValueKey('register-terms'),
                value: accepted,
                onChanged: widget.enabled ? widget.onChanged : null,
                activeColor: CaliuColors.maroon,
                isError: hasError,
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.enabled
                      ? () => widget.onChanged(!accepted)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text.rich(
                      TextSpan(
                        style: textStyle,
                        children: [
                          TextSpan(text: strings.registerTermsPrefix),
                          link(
                            strings.registerTermsOfUse,
                            _termsLink,
                            TermsSection.termsOfUse,
                          ),
                          TextSpan(text: strings.registerTermsAnd),
                          link(
                            strings.registerPrivacyPolicy,
                            _privacyLink,
                            TermsSection.privacyPolicy,
                          ),
                          TextSpan(text: strings.registerTermsSuffix),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.errorText case final message?)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 4),
            child: Text(
              localizeMessage(strings, message),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: CaliuColors.red),
            ),
          ),
      ],
    );
  }
}
