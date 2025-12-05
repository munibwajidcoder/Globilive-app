import 'package:flutter/material.dart';

class PreferenceSectionWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const PreferenceSectionWidget({
    super.key,
    this.title = 'Preferences',
    this.subtitle = '',
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: onTap,
        ),
        const Divider(thickness: 1, height: 20),
      ],
    );
  }
}
