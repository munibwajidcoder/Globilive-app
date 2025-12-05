import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/utils/app_helpers.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:globilive/widgets/custom_textform_field.dart';

class CareerScreen extends StatefulWidget {
  final List<CareerModel>? initialCareer;

  const CareerScreen({super.key, this.initialCareer});

  @override
  State<CareerScreen> createState() => _CareerScreenState();
}

class _CareerScreenState extends State<CareerScreen> {
  final _companyController = TextEditingController();
  final _positionController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();

  late List<CareerModel> careerList;
  late int? editIndex;

  @override
  void initState() {
    super.initState();
    editIndex = widget.initialCareer != null && widget.initialCareer!.isNotEmpty
        ? 0
        : null;

    careerList = widget.initialCareer != null
        ? List.from(widget.initialCareer!)
        : [];

    if (editIndex != null) {
      _companyController.text = careerList[editIndex!].companyName;
      _positionController.text = careerList[editIndex!].position;
      _startDateController.text = careerList[editIndex!].startDate;
      _endDateController.text = careerList[editIndex!].endDate;
    }
  }

  void _addOrUpdateCareer() {
    if (_companyController.text.trim().isEmpty ||
        _positionController.text.trim().isEmpty ||
        _startDateController.text.trim().isEmpty ||
        _endDateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields.')),
      );
      return;
    }

    final newJob = CareerModel(
      companyName: _companyController.text.trim(),
      position: _positionController.text.trim(),
      startDate: _startDateController.text.trim(),
      endDate: _endDateController.text.trim(),
    );

    setState(() {
      if (editIndex != null) {
        careerList[editIndex!] = newJob; // Update existing entry
        editIndex = null; // Reset after editing
      } else {
        careerList.add(newJob); // Add new entry
      }

      _companyController.clear();
      _positionController.clear();
      _startDateController.clear();
      _endDateController.clear();
    });
  }

  void _removeCareer(int index) {
    setState(() {
      careerList.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: const IconThemeData(color: AppColors.offWhite),
        title: const Text('Career'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Colors.white),
            onPressed: () => Navigator.pop(context, careerList),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CustomTextField(
              backgroundColor: AppColors.offWhite,
              controller: _companyController,
              hintText: "Enter Company Name",
            ),
            const SizedBox(height: 10),
            CustomTextField(
              backgroundColor: AppColors.offWhite,
              controller: _positionController,
              hintText: "Enter Position",
            ),
            const SizedBox(height: 10),
            CustomTextField(
              backgroundColor: AppColors.offWhite,
              controller: _startDateController,
              readOnly: true,
              hintText: "Select Start Date",
              onTap: () => AppHelpers.selectDate(context, _startDateController),
            ),
            const SizedBox(height: 10),
            CustomTextField(
              backgroundColor: AppColors.offWhite,
              controller: _endDateController,
              readOnly: true,
              hintText: "Select End Date",
              onTap: () => AppHelpers.selectDate(context, _endDateController),
            ),
            const SizedBox(height: 15),
            CustomElevatedButton(
              text: editIndex != null ? "Update Career" : "Add Career",
              onPressed: _addOrUpdateCareer,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.separated(
                itemCount: careerList.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final job = careerList[index];
                  return ListTile(
                    title: Text(job.companyName),
                    subtitle: Text(
                      "${job.position}\n${job.startDate} - ${job.endDate}",
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _removeCareer(index),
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
