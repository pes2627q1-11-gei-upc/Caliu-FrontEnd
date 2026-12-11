import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/caliu_colors.dart';

/// Text d'una resposta de l'assistent amb format Markdown (issue #385):
/// negreta, cursiva, llistes, títols i enllaços.
///
/// - El text es pot seleccionar i copiar: el [SelectionArea] permet
///   seleccionar d'un paràgraf a un altre (amb `selectable` del paquet,
///   cada bloc seria una selecció separada).
/// - Els salts de línia simples es conserven (`softLineBreak`), com quan es
///   mostrava el text pla.
/// - Els enllaços s'obren fora de l'app i només si són `http`/`https`.
/// - Les imatges no es carreguen: es mostra el text alternatiu, per no
///   descarregar continguts externs que l'assistent no hauria d'enviar.
class ChatMarkdown extends StatelessWidget {
  const ChatMarkdown(this.data, {super.key, this.style, this.onOpenLink});

  final String data;

  /// Estil del text normal. Per defecte, el de la bombolla de l'assistent.
  final TextStyle? style;

  /// Com obrir un enllaç. Per defecte, [launchUrl] fora de l'app; els tests
  /// en passen un de fals.
  final Future<void> Function(Uri uri)? onOpenLink;

  static const _defaultStyle = TextStyle(
    color: CaliuColors.maroonDeep,
    fontSize: 15,
    height: 1.35,
  );

  /// Només s'obren enllaços web absoluts: res de `javascript:`, `tel:`,
  /// `file:`, `intent:` ni rutes relatives.
  static Uri? safeLink(String? href) {
    if (href == null) return null;
    final uri = Uri.tryParse(href.trim());
    if (uri == null || !uri.hasAuthority) return null;
    final scheme = uri.scheme.toLowerCase();
    return scheme == 'http' || scheme == 'https' ? uri : null;
  }

  static Future<void> _launch(Uri uri) async {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final base = style ?? _defaultStyle;
    final heading = base.copyWith(fontWeight: FontWeight.w700);
    final styleSheet = MarkdownStyleSheet.fromTheme(Theme.of(context))
        .copyWith(
          p: base,
          a: base.copyWith(
            color: CaliuColors.maroonAccent,
            decoration: TextDecoration.underline,
            decorationColor: CaliuColors.maroonAccent,
          ),
          strong: const TextStyle(fontWeight: FontWeight.w700),
          em: const TextStyle(fontStyle: FontStyle.italic),
          h1: heading.copyWith(fontSize: 19),
          h2: heading.copyWith(fontSize: 17),
          h3: heading.copyWith(fontSize: 16),
          h4: heading,
          h5: heading,
          h6: heading,
          listBullet: base,
          blockquote: base.copyWith(color: CaliuColors.textMuted),
          blockquoteDecoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: CaliuColors.maroon.withValues(alpha: 0.25),
                width: 3,
              ),
            ),
          ),
          code: base.copyWith(
            fontFamily: 'monospace',
            fontSize: (base.fontSize ?? 15) - 1,
            backgroundColor: CaliuColors.beige,
          ),
          codeblockDecoration: BoxDecoration(
            color: CaliuColors.beige,
            borderRadius: BorderRadius.circular(6),
          ),
          tableHead: heading,
          tableBody: base,
          blockSpacing: 8,
        );

    return SelectionArea(
      child: MarkdownBody(
        data: data,
        styleSheet: styleSheet,
        softLineBreak: true,
        onTapLink: (text, href, title) {
          final uri = safeLink(href);
          if (uri == null) return;
          (onOpenLink ?? _launch)(uri);
        },
        imageBuilder: (uri, title, alt) =>
            Text(alt ?? title ?? '', style: base),
      ),
    );
  }
}
