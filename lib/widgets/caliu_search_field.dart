import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';

/// Style shared by the Home SearchBar and the map TextField.
abstract final class CaliuSearchFieldStyle {
  static const backgroundColor = CaliuColors.chip;
  static const foregroundColor = CaliuColors.beige;
  static const borderSide = BorderSide(color: CaliuColors.red);
  static const borderRadius = BorderRadius.all(Radius.circular(16));
  static const textStyle = TextStyle(color: foregroundColor);
  static final hintStyle = textStyle.copyWith(
    color: foregroundColor.withValues(alpha: 0.7),
  );
  static const leading = Icon(Icons.search, color: foregroundColor);
  static const shape = RoundedRectangleBorder(borderRadius: borderRadius);
  static const _inputBorder = OutlineInputBorder(
    borderRadius: borderRadius,
    borderSide: borderSide,
  );

  static InputDecoration decoration({
    required String hintText,
    Widget? suffixIcon,
  }) => InputDecoration(
    hintText: hintText,
    hintStyle: hintStyle,
    filled: true,
    fillColor: backgroundColor,
    isDense: true,
    constraints: const BoxConstraints(minHeight: 56),
    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
    prefixIcon: leading,
    prefixIconConstraints: const BoxConstraints(minWidth: 40),
    suffixIcon: suffixIcon,
    suffixIconColor: foregroundColor,
    border: _inputBorder,
    enabledBorder: _inputBorder,
    focusedBorder: _inputBorder,
  );
}

/// Presentation of the options; the Autocomplete keeps the search and
/// selection.
class CaliuSearchSuggestions<T extends Object> extends StatelessWidget {
  const CaliuSearchSuggestions({
    super.key,
    required this.width,
    required this.options,
    required this.displayStringForOption,
    required this.onSelected,
  });

  final double width;
  final Iterable<T> options;
  final AutocompleteOptionToString<T> displayStringForOption;
  final AutocompleteOnSelected<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final highlightedIndex = AutocompleteHighlightedOption.of(context);
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(
        width: width,
        child: Material(
          color: CaliuColors.beige,
          surfaceTintColor: Colors.transparent,
          elevation: 4,
          borderRadius: CaliuSearchFieldStyle.borderRadius,
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var index = 0; index < options.length; index++)
                    Builder(
                      builder: (context) {
                        final option = options.elementAt(index);
                        final highlighted = index == highlightedIndex;
                        if (highlighted) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (context.mounted) {
                              Scrollable.ensureVisible(context, alignment: 0.5);
                            }
                          });
                        }
                        return Semantics(
                          button: true,
                          child: InkWell(
                            onTap: () => onSelected(option),
                            child: ColoredBox(
                              color: highlighted
                                  ? Theme.of(context).focusColor
                                  : Colors.transparent,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  displayStringForOption(option),
                                  style: const TextStyle(
                                    color: CaliuColors.maroonDeep,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
