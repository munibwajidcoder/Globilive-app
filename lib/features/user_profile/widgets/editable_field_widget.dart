import 'package:flutter/material.dart';

class EditableFieldWidget extends StatelessWidget {
  final String label;
  final String value;
  final Function(String)? onValueSubmitted;

  const EditableFieldWidget({
    super.key,
    required this.label,
    required this.value,
    this.onValueSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 100,
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    final newValue = await _showEditDialog(
                      context,
                      label,
                      value,
                    );
                    if (newValue != null && onValueSubmitted != null) {
                      onValueSubmitted!(newValue);
                    }
                  },
                  child: Text(
                    value,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
          const Divider(thickness: 1, height: 20, indent: 100),
        ],
      ),
    );
  }

  Future<String?> _showEditDialog(
    BuildContext context,
    String label,
    String currentValue,
  ) async {
    final controller = TextEditingController(text: currentValue);

    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit $label'),
          content: TextField(
            controller: controller,
            maxLength: 80,
            decoration: InputDecoration(
              counterStyle: TextStyle(color: Theme.of(context).primaryColor),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(controller.text.trim()),
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
  }
}
