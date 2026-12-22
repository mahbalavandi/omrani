import 'package:flutter/material.dart';

class SearchableDropdownOption<T> {
  final T value;
  final String title;
  final String? subtitle;

  const SearchableDropdownOption({
    required this.value,
    required this.title,
    this.subtitle,
  });
}

class SearchableDropdownFormField<T> extends StatefulWidget {
  final String labelText;
  final T? value;
  final List<SearchableDropdownOption<T>> options;
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;
  final bool isExpanded;

  const SearchableDropdownFormField({
    super.key,
    required this.labelText,
    required this.value,
    required this.options,
    required this.onChanged,
    this.validator,
    this.isExpanded = true,
  });

  @override
  State<SearchableDropdownFormField<T>> createState() =>
      _SearchableDropdownFormFieldState<T>();
}

class _SearchableDropdownFormFieldState<T>
    extends State<SearchableDropdownFormField<T>> {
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
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final filtered =
                widget.options.where((option) {
                  final text =
                      '${option.title} ${option.subtitle ?? ''}'.toLowerCase();
                  return text.contains(query.toLowerCase());
                }).toList();
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                title: Text('انتخاب ${widget.labelText}'),
                content: SizedBox(
                  width: 480,
                  height: 420,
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
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final option = filtered[index];
                            return ListTile(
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
                              selected: option.value == widget.value,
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
