import 'package:flutter/material.dart';
import 'package:student_tutor_app/utils/constants.dart';

class MultiSelectChipField extends StatelessWidget {
  final List<String> items;
  final String title;
  final String buttonText;
  final List<String> initialValue;
  final Function(List<String>) onConfirm;
  final String? Function(List<String>?)? validator;

  const MultiSelectChipField({
    super.key,
    required this.items,
    required this.title,
    this.buttonText = 'Select',
    required this.initialValue,
    required this.onConfirm,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return FormField<List<String>>(
      initialValue: initialValue,
      validator: (value) {
        if (validator != null) {
          return validator!(value);
        }
        return null;
      },
      builder: (formFieldState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () async {
                final selectedValues = await showModalBottomSheet<List<String>>(
                  isScrollControlled: true,
                  context: context,
                  builder: (ctx) {
                    return _MultiSelectBottomSheet(
                      items: items,
                      initialValue: initialValue,
                      title: title,
                      buttonText: buttonText,
                    );
                  },
                );
                if (selectedValues != null) {
                  onConfirm(selectedValues);
                  formFieldState.didChange(selectedValues);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: kDefaultPadding,
                  vertical: kDefaultPadding,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                  border: formFieldState.hasError
                      ? Border.all(color: kErrorColor, width: 1)
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: initialValue.isEmpty
                          ? Text(title, style: const TextStyle(color: kTextLightColor, fontSize: 16))
                          : Wrap(
                        spacing: 8.0,
                        runSpacing: 4.0,
                        children: initialValue
                            .map((item) => Chip(
                          label: Text(item),
                          backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
                          labelStyle: const TextStyle(color: kPrimaryColor),
                        ))
                            .toList(),
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down, color: kTextLightColor),
                  ],
                ),
              ),
            ),
            if (formFieldState.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 12.0),
                child: Text(
                  formFieldState.errorText!,
                  style: const TextStyle(color: kErrorColor, fontSize: 12),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MultiSelectBottomSheet extends StatefulWidget {
  final List<String> items;
  final List<String> initialValue;
  final String title;
  final String buttonText;

  const _MultiSelectBottomSheet({
    required this.items,
    required this.initialValue,
    required this.title,
    required this.buttonText,
  });

  @override
  State<_MultiSelectBottomSheet> createState() => _MultiSelectBottomSheetState();
}

class _MultiSelectBottomSheetState extends State<_MultiSelectBottomSheet> {
  late List<String> selectedItems;

  @override
  void initState() {
    super.initState();
    selectedItems = List.from(widget.initialValue);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(kDefaultPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: widget.items.map((item) {
                final isSelected = selectedItems.contains(item);
                return CheckboxListTile(
                  title: Text(item),
                  value: isSelected,
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        selectedItems.add(item);
                      } else {
                        selectedItems.remove(item);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(selectedItems),
                child: Text(widget.buttonText),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
