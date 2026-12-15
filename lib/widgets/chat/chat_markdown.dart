import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/caliu_colors.dart';

/// Text of an assistant answer with Markdown format (issue #385):
/// bold, italics, lists, headings and links.
///
/// - The text can be selected and copied: the [SelectionArea] allows
///   selecting from one paragraph to another (with the package's `selectable`,
///   each block would be a separate selection).
/// - Single line breaks are kept (`softLineBreak`), as when
///   plain text was shown.
/// - Links open outside the app and only if they are `http`/`https`.
/// - Images are not loaded: the alternative text is shown, so as not to
///   download external content the assistant should not send.
class ChatMarkdown extends StatelessWidget {
  const ChatMarkdown(this.data, {super.key, this.style, this.onOpenLink});

  final String data;

  /// Style of the normal text. By default, that of the assistant bubble.
  final TextStyle? style;

  /// How to open a link. By default, [launchUrl] outside the app; tests
  /// pass a fake one.
  final Future<void> Function(Uri uri)? onOpenLink;

  static const _defaultStyle = TextStyle(
    color: CaliuColors.maroonDeep,
    fontSize: 15,
    height: 1.35,
  );

  /// Only absolute web links are opened: no `javascript:`, `tel:`,
  /// `file:`, `intent:` or relative paths.
  static Uri? safeLink(String? href) {
    if (href == null) return null;
    final uri = Uri.tryParse(href.trim());
    if (uri == null || uri.host.isEmpty) return null;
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
    final styleSheet = MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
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
