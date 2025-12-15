import 'package:flutter/material.dart';

class DropdownMultiSelectList extends StatelessWidget {
  final List<String> subItems;
  final Set<String> selectedSet;
  final ValueChanged<Set<String>> onChanged;

  const DropdownMultiSelectList({
    super.key,
    required this.subItems,
    required this.selectedSet,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: subItems.map((subItem) {
        final bool isSelected = selectedSet.contains(subItem);
        return InkWell(
          onTap: () {
            final updated = Set<String>.from(selectedSet);
            if (isSelected) {
              updated.remove(subItem);
            } else {
              updated.add(subItem);
            }
            onChanged(updated);
          },
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: isSelected ? Colors.orange : const Color(0xFFEBE7E1),
              border: Border.all(color: Colors.black87, width: 1.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              subItem,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
