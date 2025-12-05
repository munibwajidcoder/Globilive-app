import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/widgets/custom_textform_field.dart';

class SectionWithChipsWidget extends StatelessWidget {
  final String title;
  final List<String> chips;
  final void Function(String) onAddChip;
  final void Function(String) onDeleteChip;

  const SectionWithChipsWidget({
    super.key,
    required this.title,
    required this.chips,
    required this.onAddChip,
    required this.onDeleteChip,
  });

  @override
  Widget build(BuildContext context) {
    final TextEditingController controller = TextEditingController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 5),
        CustomTextField(
          controller: controller,
          backgroundColor: AppColors.offWhite,
          suffixIcon: IconButton(
            icon: const Icon(Icons.send),
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                onAddChip(text);
                controller.clear();
              }
            },
          ),
          hintText: 'Add $title here',
        ),

        const SizedBox(height: 5),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: chips.map((chip) {
            return Chip(
              label: Text(chip),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () => onDeleteChip(chip),
            );
          }).toList(),
        ),
        const SizedBox(height: 9),
      ],
    );
  }
}
