import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/utils/app_helpers.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:globilive/widgets/custom_textform_field.dart';

class EducationScreen extends StatefulWidget {
  final List<EducationModel>? initialEducation;

  const EducationScreen({super.key, this.initialEducation});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  final _schoolController = TextEditingController();
  final _yearController = TextEditingController();
  late List<EducationModel> educationList;

  late int? editIndex;

  @override
  void initState() {
    super.initState();
    editIndex =
        widget.initialEducation != null && widget.initialEducation!.isNotEmpty
        ? 0
        : null;

    educationList = widget.initialEducation != null
        ? List.from(widget.initialEducation!)
        : [];

    if (editIndex != null) {
      _schoolController.text = educationList[editIndex!].schoolName;
      _yearController.text = educationList[editIndex!].graduationYear;
    }
  }

  void _addOrUpdateEducation() {
    if (_schoolController.text.trim().isEmpty ||
        _yearController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields.')));
      return;
    }

    setState(() {
      final newEntry = EducationModel(
        schoolName: _schoolController.text.trim(),
        graduationYear: _yearController.text.trim(),
      );

      if (editIndex != null) {
        educationList[editIndex!] = newEntry;
      } else {
        educationList.add(newEntry);
      }

      _schoolController.clear();
      _yearController.clear();
      editIndex = null;
    });
  }

  void _removeEducation(int index) {
    setState(() {
      educationList.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: const IconThemeData(color: AppColors.offWhite),
        title: const Text('Education'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Colors.white),
            onPressed: () => Navigator.pop(context, educationList),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CustomTextField(
              backgroundColor: AppColors.offWhite,
              controller: _schoolController,
              hintText: "Enter your School Name",
            ),
            const SizedBox(height: 10),
            CustomTextField(
              backgroundColor: AppColors.offWhite,
              controller: _yearController,
              readOnly: true,
              hintText: "Select your Graduation Year",
              onTap: () => AppHelpers.selectDate(context, _yearController),
            ),
            const SizedBox(height: 15),
            CustomElevatedButton(
              text: editIndex != null ? "Update Education" : "Add Education",
              onPressed: _addOrUpdateEducation,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.separated(
                itemCount: educationList.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final edu = educationList[index];
                  return ListTile(
                    title: Text(edu.schoolName),
                    subtitle: Text("Graduation Year: ${edu.graduationYear}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _removeEducation(index),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
