import 'dart:math' as math;

import 'package:flutter/material.dart';

class SearchableDropdownOption<T> {
  final T value;
  final String title;
  final String? subtitle;
  final InlineSpan? richSubtitle;
  final Map<String, String> filterValues;

  const SearchableDropdownOption({
    required this.value,
    required this.title,
    this.subtitle,
    this.richSubtitle,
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
  final bool cascadeFilters;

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
    this.cascadeFilters = false,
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

  List<SearchableDropdownFilterOption> _availableFilterOptions({
    required int filterIndex,
    required Map<String, String> selectedFilters,
  }) {
    final filter = widget.filters[filterIndex];
    if (!widget.cascadeFilters) return filter.options;

    final availableValues = widget.options
        .where((option) {
          for (var index = 0; index < filterIndex; index++) {
            final parent = widget.filters[index];
            final selected = selectedFilters[parent.key];
            if (selected != null &&
                option.filterValues[parent.key] != selected) {
              return false;
            }
          }
          return true;
        })
        .map((option) => option.filterValues[filter.key])
        .whereType<String>()
        .toSet();

    return filter.options
        .where((option) => availableValues.contains(option.value))
        .toList();
  }

  Future<void> _openPicker(FormFieldState<T> field) async {
    final optionScrollController = ScrollController();
    final result = await showDialog<T>(
      context: context,
      builder: (dialogContext) {
        var query = '';
        var didScrollToSelectedOption = false;
        final selectedOptionKey = GlobalKey();
        final selectedFilters = <String, String>{};
        final screenSize = MediaQuery.sizeOf(dialogContext);
        final dialogWidth = math
            .min(
              widget.filters.isEmpty ? 560.0 : 1000.0,
              screenSize.width - 48,
            )
            .toDouble();
        final dialogHeight = math
            .min(
              widget.filters.isEmpty ? 420.0 : 850.0,
              screenSize.height - 48,
            )
            .toDouble();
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
            if (!didScrollToSelectedOption &&
                filtered.any((option) => option.value == widget.value)) {
              didScrollToSelectedOption = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                final selectedContext = selectedOptionKey.currentContext;
                if (selectedContext != null) {
                  Scrollable.ensureVisible(
                    selectedContext,
                    alignment: 0.5,
                    duration: Duration.zero,
                  );
                } else if (optionScrollController.hasClients) {
                  final selectedIndex = filtered.indexWhere(
                    (option) => option.value == widget.value,
                  );
                  final position = optionScrollController.position;
                  final progress = filtered.length <= 1
                      ? 0.0
                      : selectedIndex / (filtered.length - 1);
                  optionScrollController.jumpTo(
                    position.maxScrollExtent * progress,
                  );
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    final selectedContext = selectedOptionKey.currentContext;
                    if (selectedContext != null) {
                      Scrollable.ensureVisible(
                        selectedContext,
                        alignment: 0.5,
                        duration: Duration.zero,
                      );
                    }
                  });
                }
              });
            }
            final filterWidth = dialogWidth < 620
                ? dialogWidth - 40
                : (dialogWidth - 52) / 2;
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Dialog(
                insetPadding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: dialogWidth,
                  height: dialogHeight,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'انتخاب ${widget.labelText}',
                          style: Theme.of(context).textTheme.titleLarge,
                          textAlign: TextAlign.right,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          autofocus: true,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.search),
                            labelText: 'جستجو',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) =>
                              setDialogState(() => query = value.trim()),
                        ),
                        if (widget.filters.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              for (final entry in
                                  widget.filters.asMap().entries)
                                SizedBox(
                                  width: filterWidth,
                                  child: _buildFilterSelector(
                                    context,
                                    filter: entry.value,
                                    options: _availableFilterOptions(
                                      filterIndex: entry.key,
                                      selectedFilters: selectedFilters,
                                    ),
                                    value: selectedFilters[
                                      entry.value.key
                                    ],
                                    onChanged: (value) {
                                      setDialogState(() {
                                        if (widget.cascadeFilters) {
                                          for (final child in widget.filters
                                              .skip(entry.key + 1)) {
                                            selectedFilters.remove(child.key);
                                          }
                                        }
                                        final key = entry.value.key;
                                        if (value == null) {
                                          selectedFilters.remove(key);
                                        } else {
                                          selectedFilters[key] = value;
                                        }
                                      });
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        Expanded(
                          child: filtered.isEmpty
                              ? const Center(
                                  child: Text('گزینه‌ای پیدا نشد.'),
                                )
                              : ListView.builder(
                                  controller: optionScrollController,
                                  scrollCacheExtent:
                                      ScrollCacheExtent.pixels(dialogHeight),
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    final option = filtered[index];
                                    final selected =
                                        option.value == widget.value;
                                    return ListTile(
                                      key: selected ? selectedOptionKey : null,
                                      tileColor: _itemColor(
                                        context,
                                        index,
                                        selected,
                                      ),
                                      title: Text(
                                        option.title,
                                        textAlign: TextAlign.right,
                                      ),
                                      subtitle: option.richSubtitle != null
                                          ? Text.rich(
                                              option.richSubtitle!,
                                              textAlign: TextAlign.right,
                                            )
                                          : option.subtitle == null
                                          ? null
                                          : Text(
                                              option.subtitle!,
                                              textAlign: TextAlign.right,
                                            ),
                                      selected: selected,
                                      onTap: () => Navigator.pop(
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
              ),
            );
          },
        );
      },
    );
    optionScrollController.dispose();
    if (result != null) {
      field.didChange(result);
      widget.onChanged(result);
    }
  }

  Widget _buildFilterSelector(
    BuildContext context, {
    required SearchableDropdownFilter filter,
    required List<SearchableDropdownFilterOption> options,
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    final selectedOption = filter.options.where(
      (option) => option.value == value,
    );
    final selectedTitle = selectedOption.isEmpty
        ? filter.allLabel
        : selectedOption.first.title;

    return InputDecorator(
      decoration: InputDecoration(
        labelText: filter.label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
      child: InkWell(
        onTap: () async {
          final screenSize = MediaQuery.sizeOf(context);
          final dialogWidth = math
              .min(620.0, screenSize.width - 48)
              .toDouble();
          final dialogHeight = math
              .min(700.0, screenSize.height - 48)
              .toDouble();
          final selected = await showDialog<String>(
            context: context,
            builder: (filterContext) => Directionality(
              textDirection: TextDirection.rtl,
              child: Dialog(
                insetPadding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: dialogWidth,
                  height: dialogHeight,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          filter.label,
                          style: Theme.of(filterContext).textTheme.titleLarge,
                          textAlign: TextAlign.right,
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          children: [
                            _buildFilterOptionTile(
                              filterContext,
                              title: filter.allLabel,
                              selected: value == null,
                              onTap: () =>
                                  Navigator.pop(filterContext, ''),
                            ),
                            for (final option in options)
                              _buildFilterOptionTile(
                                filterContext,
                                title: option.title,
                                selected: option.value == value,
                                onTap: () => Navigator.pop(
                                  filterContext,
                                  option.value,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          if (selected != null) {
            onChanged(selected.isEmpty ? null : selected);
          }
        },
        child: Row(
          children: [
            Expanded(
              child: Text(
                selectedTitle,
                textAlign: TextAlign.right,
                softWrap: true,
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterOptionTile(
    BuildContext context, {
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      selected: selected,
      title: Text(
        title,
        textAlign: TextAlign.right,
        softWrap: true,
      ),
      onTap: onTap,
    );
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
