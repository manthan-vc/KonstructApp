// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

class CustomDropdown<T, C extends GetxController> extends StatelessWidget {
  final String hintText;
  final RxList<T> items;
  final Rx<T?> selectedItem;
  final void Function(T?)? onChanged;
  final String Function(T) getLabel;
  final double? width;
  final double? menuHeight;
  final InputDecorationTheme? inputDecorationTheme;

  const CustomDropdown({
    super.key,
    required this.hintText,
    required this.items,
    required this.selectedItem,
    required this.getLabel,
    this.onChanged,
    this.width,
    this.menuHeight,
    this.inputDecorationTheme,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final calculatedWidth = width ??
            (constraints.hasBoundedWidth ? constraints.maxWidth : null);
        return Obx(() {
          final current = selectedItem.value;
          T? validSelection;
          if (current != null && items.isNotEmpty) {
            final idx = items.indexWhere((item) =>
                item == current || getLabel(item) == getLabel(current));
            if (idx != -1) {
              validSelection = items[idx];
            }
          }

          return DropdownMenu<T>(
            key: ValueKey(
                '${validSelection != null ? getLabel(validSelection) : "none"}_${items.length}'),
            initialSelection: validSelection,
            width: calculatedWidth,
            hintText: hintText,
            menuHeight: menuHeight ?? 250,
            inputDecorationTheme: inputDecorationTheme ??
                InputDecorationTheme(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
            onSelected: (T? selected) {
              selectedItem.value = selected;
              if (onChanged != null) {
                onChanged!(selected);
              }
            },
            dropdownMenuEntries: items
                .map(
                  (item) => DropdownMenuEntry<T>(
                    value: item,
                    label: getLabel(item),
                  ),
                )
                .toList(),
          );
        });
      },
    );
  }
}
