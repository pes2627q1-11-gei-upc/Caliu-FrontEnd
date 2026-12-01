import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';

/// Missatge quan es prova de crear el compte sense acceptar els termes.
const termsRequiredMessage =
    'Has d’acceptar els termes d’ús i la política de privacitat per crear el compte.';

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
    VoidCallback? onOpenTerms,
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

class _TermsAcceptanceView extends StatelessWidget {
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

  /// Obre el text dels termes (tasca #298). Si és null, es mostren sense
  /// enllaç.
  final VoidCallback? onOpenTerms;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    final textStyle = TextStyle(
      color: hasError ? CaliuColors.red : CaliuColors.textMuted,
      height: 1.35,
    );
    final linkStyle = TextStyle(
      color: CaliuColors.maroon,
      fontWeight: FontWeight.w600,
      decoration: onOpenTerms != null ? TextDecoration.underline : null,
    );
    TextSpan link(String text) => TextSpan(
      text: text,
      style: linkStyle,
      recognizer: onOpenTerms == null
          ? null
          : (TapGestureRecognizer()..onTap = onOpenTerms),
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
                onChanged: enabled ? onChanged : null,
                activeColor: CaliuColors.maroon,
                isError: hasError,
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: enabled ? () => onChanged(!accepted) : null,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text.rich(
                      TextSpan(
                        style: textStyle,
                        children: [
                          const TextSpan(text: 'He llegit i accepto els '),
                          link('termes d’ús'),
                          const TextSpan(text: ' i la '),
                          link('política de privacitat'),
                          const TextSpan(text: '.'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (errorText case final message?)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 4),
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: CaliuColors.red),
            ),
          ),
      ],
    );
  }
}
