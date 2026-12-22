import 'package:flutter/material.dart';

class SearchableDropdownOption<T> {
  final T value;
  final String title;
  final String? subtitle;
  final Map<String, String> filterValues;

  const SearchableDropdownOption({
    required this.value,
    required this.title,
    this.subtitle,
    this.filterValues = const {},
  });
}

class SearchableDropdownFilterOption {
  final String value;
  final String title;

  const SearchableDropdownFilterOption({
    required this.value,
    required this.title,
  });
}

class SearchableDropdownFilter {
  final String key;
  final String label;
  final String allLabel;
  final List<SearchableDropdownFilterOption> options;

  const SearchableDropdownFilter({
    required this.key,
    required this.label,
    required this.allLabel,
    required this.options,
  });
}

class SearchableDropdownFormField<T> extends StatefulWidget {
  final String labelText;
  final T? value;
  final List<SearchableDropdownOption<T>> options;
  final List<SearchableDropdownFilter> filters;
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;
  final bool isExpanded;
  final bool alternatingItemColors;

  const SearchableDropdownFormField({
    super.key,
    required this.labelText,
    required this.value,
    required this.options,
    required this.onChanged,
    this.filters = const [],
    this.validator,
    this.isExpanded = true,
    this.alternatingItemColors = false,
  });

  @override
  State<SearchableDropdownFormField<T>> createState() =>
      _SearchableDropdownFormFieldState<T>();
}

class _SearchableDropdownFormFieldState<T>
    extends State<SearchableDropdownFormField<T>> {
  Color? _itemColor(BuildContext context, int index, bool selected) {
    if (!widget.alternatingItemColors) return null;
    final colorScheme = Theme.of(context).colorScheme;
    if (selected) return colorScheme.primaryContainer;
    return index.isEven
        ? colorScheme.surfaceContainerLow
        : colorScheme.surfaceContainerHighest;
  }

  String _selectedTitle() {
    for (final option in widget.options) {
      if (option.value == widget.value) return option.title;
    }
    return '';
  }

  Future<void> _openPicker(FormFieldState<T> field) async {
    final result = await showDialog<T>(
      context: context,
      builder: (dialogContext) {
        var query = '';
        final selectedFilters = <String, String>{};
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final filtered =
                widget.options.where((option) {
                  final text =
                      '${option.title} ${option.subtitle ?? ''}'.toLowerCase();
                  return text.contains(query.toLowerCase()) &&
                      widget.filters.every((filter) {
                        final selected = selectedFilters[filter.key];
                        return selected == null ||
                            option.filterValues[filter.key] == selected;
                      });
                }).toList();
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                title: Text('انتخاب ${widget.labelText}'),
                content: SizedBox(
                  width: 560,
                  height: MediaQuery.sizeOf(context).height * 0.7,
                  child: Column(
                    children: [
                      TextField(
                        autofocus: true,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          labelText: 'جستجو',
                          border: OutlineInputBorder(),
                        ),
                        onChanged:
                            (value) =>
                                setDialogState(() => query = value.trim()),
                      ),
                      if (widget.filters.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final filter in widget.filters)
                              SizedBox(
                                width: 170,
                                child: DropdownButtonFormField<String>(
                                  initialValue:
                                      selectedFilters[filter.key] ?? '',
                                  decoration: InputDecoration(
                                    labelText: filter.label,
                                    border: const OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                  items: [
                                    DropdownMenuItem(
                                      value: '',
                                      child: Text(filter.allLabel),
                                    ),
                                    ...filter.options.map(
                                      (option) => DropdownMenuItem(
                                        value: option.value,
                                        child: Text(
                                          option.title,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    setDialogState(() {
                                      if (value == null || value.isEmpty) {
                                        selectedFilters.remove(filter.key);
                                      } else {
                                        selectedFilters[filter.key] = value;
                                      }
                                    });
                                  },
                                ),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final option = filtered[index];
                            final selected = option.value == widget.value;
                            return ListTile(
                              tileColor: _itemColor(context, index, selected),
                              title: Text(
                                option.title,
                                textAlign: TextAlign.right,
                              ),
                              subtitle:
                                  option.subtitle == null
                                      ? null
                                      : Text(
                                        option.subtitle!,
                                        textAlign: TextAlign.right,
                                      ),
                              selected: selected,
                              onTap:
                                  () => Navigator.pop(
                                    dialogContext,
                                    option.value,
                                  ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    if (result != null) {
      field.didChange(result);
      widget.onChanged(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      key: ValueKey<T?>(widget.value),
      initialValue: widget.value,
      validator: widget.validator,
      builder: (field) {
        return InputDecorator(
          decoration: InputDecoration(
            labelText: widget.labelText,
            border: const OutlineInputBorder(),
            errorText: field.errorText,
          ),
          isEmpty: widget.value == null,
          child: InkWell(
            onTap: () => _openPicker(field),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      _selectedTitle(),
                      textAlign: TextAlign.right,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        );
      },
    );
  }
}
