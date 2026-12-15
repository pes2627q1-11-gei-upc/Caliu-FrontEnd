import 'package:caliu/l10n/app_localizations.dart';
import 'package:caliu/l10n/app_messages.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';

/// Message code when trying to create the account without accepting the
/// terms. It is translated with [localizeMessage].
const termsRequiredMessage = 'i18n.registerTermsRequired';

/// Required checkbox to accept the terms of use and the privacy
/// policy at sign-up (H.U #29, task #297).
///
/// It is a [Form] field: if it is not checked, `validate()` fails and
/// [termsRequiredMessage] is shown, so the account cannot be created
/// without accepting them.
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

  /// Opens the terms text (task #298). If null, they are shown without a
  /// link.
  final VoidCallback? onOpenTerms;

  @override
  State<_TermsAcceptanceView> createState() => _TermsAcceptanceViewState();
}

class _TermsAcceptanceViewState extends State<_TermsAcceptanceView> {
  // One per link; released in dispose() (not created on every build).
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
    TextSpan link(String text, TapGestureRecognizer recognizer) => TextSpan(
      text: text,
      style: linkStyle,
      recognizer: onOpenTerms == null
          ? null
          : (recognizer..onTap = onOpenTerms),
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
                          link(strings.registerTermsOfUse, _termsLink),
                          TextSpan(text: strings.registerTermsAnd),
                          link(strings.registerPrivacyPolicy, _privacyLink),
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
