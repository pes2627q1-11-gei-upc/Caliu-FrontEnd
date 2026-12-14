import 'dart:async';

import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../data/gif_api.dart';
import '../../theme/caliu_colors.dart';

/// Obre el selector de GIFs i retorna el que s'ha triat, o null si es tanca
/// sense triar-ne cap.
Future<Gif?> showGifPicker(BuildContext context, {required GifApi api}) {
  return showModalBottomSheet<Gif>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: CaliuColors.maroonDeep,
    builder: (context) => SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: GifPicker(api: api),
    ),
  );
}

/// Selector de GIFs de KLIPY: camp de cerca i graella. Amb el camp buit es
/// mostren els GIFs en tendència. En arribar al final es carrega la pàgina
/// següent. Tocar un GIF tanca el selector i el retorna.
class GifPicker extends StatefulWidget {
  const GifPicker({
    super.key,
    required this.api,
    this.debounce = const Duration(milliseconds: 400),
  });

  final GifApi api;

  /// Espera des de l'última tecla abans de cercar.
  final Duration debounce;

  @override
  State<GifPicker> createState() => _GifPickerState();
}

class _GifPickerState extends State<GifPicker> {
  final TextEditingController _query = TextEditingController();
  final ScrollController _scroll = ScrollController();
  Timer? _debounce;

  List<Gif> _items = const [];
  String? _next;
  bool _loading = false;
  bool _loadingMore = false;
  bool _failed = false;

  /// Cada càrrega nova invalida les respostes de les anteriors (p. ex. si es
  /// continua escrivint mentre arriba la cerca anterior).
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<GifPage> _fetch({String? pos}) {
    final query = _query.text.trim();
    return query.isEmpty
        ? widget.api.trending(pos: pos)
        : widget.api.search(query, pos: pos);
  }

  Future<void> _load() async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _loadingMore = false;
      _failed = false;
    });
    try {
      final page = await _fetch();
      if (!mounted || generation != _generation) return;
      setState(() {
        _items = page.items;
        _next = page.next;
        _loading = false;
      });
      if (_scroll.hasClients) _scroll.jumpTo(0);
    } catch (_) {
      // KlipyGifApi ja ho converteix tot en GifApiException; es captura
      // qualsevol error perquè el selector no es quedi mai carregant.
      if (!mounted || generation != _generation) return;
      setState(() {
        _items = const [];
        _next = null;
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<void> _loadMore() async {
    final next = _next;
    if (next == null || _loading || _loadingMore) return;
    final generation = _generation;
    setState(() => _loadingMore = true);
    try {
      final page = await _fetch(pos: next);
      if (!mounted || generation != _generation) return;
      final known = {for (final gif in _items) gif.id};
      setState(() {
        _items = [
          ..._items,
          ...page.items.where((gif) => !known.contains(gif.id)),
        ];
        _next = page.next;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      // Es deixa la llista com estava; en tornar a baixar es reintenta.
      setState(() => _loadingMore = false);
    }
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 400) _loadMore();
  }

  void _onQueryChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(widget.debounce, _load);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: TextField(
              key: const ValueKey('gif-picker-search'),
              controller: _query,
              onChanged: _onQueryChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) {
                _debounce?.cancel();
                _load();
              },
              style: const TextStyle(color: Colors.white),
              cursorColor: Colors.white,
              decoration: InputDecoration(
                hintText: strings.eventChatGifSearchHint,
                hintStyle: const TextStyle(color: Colors.white60),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                filled: true,
                fillColor: CaliuColors.maroon,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(child: _results(strings)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              strings.eventChatGifAttribution,
              key: const ValueKey('gif-picker-attribution'),
              style: const TextStyle(fontSize: 11, color: Colors.white60),
            ),
          ),
        ],
      ),
    );
  }

  Widget _results(AppLocalizations strings) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: CaliuColors.red),
      );
    }
    if (_failed) {
      return Center(
        key: const ValueKey('gif-picker-error'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, color: Colors.white70, size: 36),
            const SizedBox(height: 8),
            Text(
              strings.eventChatGifError,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            TextButton(
              key: const ValueKey('gif-picker-retry'),
              onPressed: _load,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: Text(strings.eventChatRetry),
            ),
          ],
        ),
      );
    }
    if (_items.isEmpty) {
      return Center(
        key: const ValueKey('gif-picker-empty'),
        child: Text(
          strings.eventChatGifEmpty,
          style: const TextStyle(color: Colors.white70),
        ),
      );
    }
    return GridView.builder(
      key: const ValueKey('gif-picker-grid'),
      controller: _scroll,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.4,
      ),
      itemCount: _items.length + (_loadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _items.length) {
          return const Center(
            child: CircularProgressIndicator(color: CaliuColors.red),
          );
        }
        final gif = _items[index];
        return _GifTile(
          key: ValueKey('gif-picker-item-${gif.id}'),
          gif: gif,
          onTap: () => Navigator.of(context).pop(gif),
        );
      },
    );
  }
}

class _GifTile extends StatelessWidget {
  const _GifTile({super.key, required this.gif, required this.onTap});

  final Gif gif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: gif.description.isEmpty
          ? AppLocalizations.of(context).eventChatGifLabel
          : gif.description,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Material(
          color: CaliuColors.maroon,
          child: InkWell(
            onTap: onTap,
            child: Image.network(
              gif.previewUrl,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Icon(Icons.broken_image_outlined, color: Colors.white38),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
