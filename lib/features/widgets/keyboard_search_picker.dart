import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SearchPickerItem<T> {
  final T value;
  final String title;
  final String? subtitle;

  const SearchPickerItem({
    required this.value,
    required this.title,
    this.subtitle,
  });
}

class KeyboardSearchPicker<T> extends StatefulWidget {
  final String labelText;
  final List<SearchPickerItem<T>> items;
  final T? selectedValue;
  final ValueChanged<T?> onSelected;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;

  const KeyboardSearchPicker({
    super.key,
    required this.labelText,
    required this.items,
    required this.selectedValue,
    required this.onSelected,
    this.validator,
    this.textInputAction = TextInputAction.next,
  });

  @override
  State<KeyboardSearchPicker<T>> createState() =>
      _KeyboardSearchPickerState<T>();
}

class _KeyboardSearchPickerState<T> extends State<KeyboardSearchPicker<T>> {
  TextEditingController? _autocompleteCtrl;

  @override
  void didUpdateWidget(covariant KeyboardSearchPicker<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedValue != widget.selectedValue &&
        _autocompleteCtrl != null) {
      final matched = _findByValue(widget.selectedValue);
      final newText = matched?.title ?? '';
      if (_autocompleteCtrl!.text != newText) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _autocompleteCtrl != null) {
            _autocompleteCtrl!.text = newText;
          }
        });
      }
    }
  }

  SearchPickerItem<T>? _findByValue(T? val) {
    if (val == null) return null;
    for (final item in widget.items) {
      if (item.value == val) return item;
    }
    return null;
  }

  String _displayStringForOption(SearchPickerItem<T> option) => option.title;

  Iterable<SearchPickerItem<T>> _optionsBuilder(
    TextEditingValue textEditingValue,
  ) {
    final query = textEditingValue.text.trim().toLowerCase();
    if (query.isEmpty) {
      return widget.items;
    }
    return widget.items.where((item) {
      final titleMatch = item.title.toLowerCase().contains(query);
      final subtitleMatch = (item.subtitle ?? '').toLowerCase().contains(query);
      return titleMatch || subtitleMatch;
    });
  }

  @override
  Widget build(BuildContext context) {
    final initialTitle = _findByValue(widget.selectedValue)?.title ?? '';

    return RawAutocomplete<SearchPickerItem<T>>(
      displayStringForOption: _displayStringForOption,
      optionsBuilder: _optionsBuilder,
      onSelected: (SearchPickerItem<T> selection) {
        widget.onSelected(selection.value);
      },
      fieldViewBuilder:
          (
            BuildContext context,
            TextEditingController textEditingController,
            FocusNode focusNode,
            VoidCallback onFieldSubmitted,
          ) {
            _autocompleteCtrl = textEditingController;
            if (textEditingController.text.isEmpty && initialTitle.isNotEmpty) {
              textEditingController.text = initialTitle;
            }

            return TextFormField(
              controller: textEditingController,
              focusNode: focusNode,
              textInputAction: widget.textInputAction,
              validator: widget.validator,
              decoration: InputDecoration(
                labelText: widget.labelText,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: textEditingController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'پاک کردن',
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          textEditingController.clear();
                          widget.onSelected(null);
                          focusNode.requestFocus();
                        },
                      )
                    : null,
              ),
              onFieldSubmitted: (_) => onFieldSubmitted(),
            );
          },
      optionsViewBuilder:
          (
            BuildContext context,
            AutocompleteOnSelected<SearchPickerItem<T>> onSelected,
            Iterable<SearchPickerItem<T>> options,
          ) {
            final optionList = options.toList();

            return Align(
              alignment: Alignment.topRight,
              child: Material(
                elevation: 6,
                borderRadius: BorderRadius.circular(8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: 240,
                    maxWidth: 520,
                  ),
                  child: optionList.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text('موردی با این عبارت پیدا نشد.'),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemCount: optionList.length,
                          itemBuilder: (BuildContext context, int index) {
                            final option = optionList[index];
                            final isHighlighted =
                                AutocompleteHighlightedOption.of(context) ==
                                index;

                            return InkWell(
                              onTap: () => onSelected(option),
                              child: Container(
                                color: isHighlighted
                                    ? Theme.of(context)
                                          .colorScheme
                                          .primaryContainer
                                          .withValues(alpha: 0.5)
                                    : null,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      option.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (option.subtitle != null &&
                                        option.subtitle!.isNotEmpty)
                                      Text(
                                        option.subtitle!,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            );
          },
    );
  }
}
