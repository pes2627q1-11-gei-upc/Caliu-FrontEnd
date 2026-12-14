import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/caliu_colors.dart';
import 'help_facts.dart';
import 'help_scaffold.dart';

/// Obre un enllaç fora de l'app. Retorna false si no s'ha pogut obrir.
typedef HelpLinkLauncher = Future<bool> Function(Uri uri);

Future<bool> _launchExternal(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Plataforma per al missatge de suport: android, iOS, web…
String helpPlatformName({bool isWeb = kIsWeb, TargetPlatform? platform}) =>
    isWeb ? 'web' : (platform ?? defaultTargetPlatform).name;

/// Correu de suport amb l'assumpte i el cos preparats. Si hi ha [username],
/// el cos ja diu qui escriu.
Uri supportEmailUri({
  required AppLocalizations strings,
  required String language,
  required String platform,
  String? username,
}) {
  final name = username?.trim();
  final body = [
    strings.helpContactMailGreeting,
    '',
    '',
    '—',
    if (name != null && name.isNotEmpty) strings.helpContactMailUser(name),
    strings.helpContactMailDevice(language, platform),
  ].join('\n');
  return Uri(
    scheme: 'mailto',
    path: HelpFacts.supportEmail,
    // Es codifica a mà perquè els espais surtin com a %20 i no com a «+».
    query:
        'subject=${Uri.encodeComponent(strings.helpContactMailSubject)}'
        '&body=${Uri.encodeComponent(body)}',
  );
}

/// Contacte i suport (HU #430).
class HelpContactScreen extends StatelessWidget {
  const HelpContactScreen({
    super.key,
    this.username,
    this.launcher = _launchExternal,
    this.platform,
  });

  /// Nom d'usuari de la sessió, si n'hi ha.
  final String? username;

  final HelpLinkLauncher launcher;

  /// Per defecte, la plataforma on s'executa l'app.
  final String? platform;

  Future<void> _writeEmail(BuildContext context) async {
    final strings = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final uri = supportEmailUri(
      strings: strings,
      language: Localizations.localeOf(context).languageCode,
      platform: platform ?? helpPlatformName(),
      username: username,
    );
    var opened = false;
    try {
      opened = await launcher(uri);
    } on PlatformException {
      opened = false;
    }
    if (opened) return;
    // Sense app de correu (o al navegador): es copia l'adreça.
    await Clipboard.setData(const ClipboardData(text: HelpFacts.supportEmail));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(strings.helpContactCopied(HelpFacts.supportEmail)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return HelpScaffold(
      title: strings.helpContactTitle,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          Text(
            strings.helpContactHeading,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: CaliuColors.maroonDeep,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            strings.helpContactIntro,
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              color: CaliuColors.textMuted,
            ),
          ),
          const SizedBox(height: 20),
          // Targeta clicable: amb vora. El bloc informatiu, sense.
          Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            color: CaliuColors.beigeCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: CaliuColors.filterBorder),
            ),
            child: ListTile(
              key: const ValueKey('help-contact-email'),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: const Icon(Icons.mail_outline, color: CaliuColors.red),
              title: Text(
                strings.helpContactEmailLabel,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(HelpFacts.supportEmail),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => _writeEmail(context),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            key: const ValueKey('help-contact-info'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CaliuColors.filterField.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.helpContactResponse,
                  style: const TextStyle(color: CaliuColors.maroon),
                ),
                const SizedBox(height: 10),
                Text(
                  strings.helpContactTipTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: CaliuColors.maroon,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  strings.helpContactTip,
                  style: const TextStyle(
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
