import 'package:flutter/material.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/firebase_services/providers/edit_profile_provider.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:provider/provider.dart';

class AddableFieldWidget extends StatelessWidget {
  final String section;
  final VoidCallback onTap;

  const AddableFieldWidget({
    super.key,
    required this.section,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EditProfileProvider>(context);
    final entries = section == 'Education'
        ? provider.educationEntries
        : provider.careerEntries;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            section,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          onTap: onTap,
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: entries.length,
          itemBuilder: (context, index) {
            String title = '';
            String subtitle = '';

            if (section == 'Education') {
              final entry = entries[index] as EducationModel;
              title = entry.schoolName;
              subtitle = entry.graduationYear;
            } else {
              final entry = entries[index] as CareerModel;
              title = entry.companyName;
              subtitle = entry.position;
            }

            return ListTile(
              title: Text(title),
              subtitle: Text(subtitle),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showOptionsDialog(context, provider, index),
            );
          },
        ),
        const Divider(thickness: 1, height: 20),
        Align(
          alignment: Alignment.center,
          child: TextButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.add, color: Colors.blue),
            label: Text(
              'Add',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showOptionsDialog(
    BuildContext context,
    EditProfileProvider provider,
    int index,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Edit'),
                onTap: () async {
                  Navigator.pop(context);

                  if (section == 'Education') {
                    final updatedEducationList = await Navigator.pushNamed(
                      context,
                      AppRouteNames.educationScreen,
                      arguments: {
                        'educationEntries': provider.educationEntries,
                      },
                    );

                    if (updatedEducationList != null &&
                        updatedEducationList is List<EducationModel>) {
                      provider.updateEducationEntry(
                        index,
                        updatedEducationList[index],
                      );
                    }
                  } else {
                    final updatedCareerList = await Navigator.pushNamed(
                      context,
                      AppRouteNames.careerScreen,
                      arguments: {'careerEntries': provider.careerEntries},
                    );

                    if (updatedCareerList != null &&
                        updatedCareerList is List<CareerModel>) {
                      provider.updateCareerEntry(
                        index,
                        updatedCareerList[index],
                      );
                    }
                  }
                },
              ),
              ListTile(
                title: const Text('Delete'),
                onTap: () {
                  Navigator.pop(context);
                  if (section == 'Education') {
                    provider.removeEducationEntry(index);
                  } else {
                    provider.removeCareerEntry(index);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
