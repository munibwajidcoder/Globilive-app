import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/core/utils/validation.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/firebase_services/providers/user_manager.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class HostApplicationScreen extends StatefulWidget {
  const HostApplicationScreen({super.key});

  @override
  State<HostApplicationScreen> createState() => _HostApplicationScreenState();
}

class _HostApplicationScreenState extends State<HostApplicationScreen> {
  final TextEditingController idCardController = TextEditingController();
  final TextEditingController agencyCodeController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  String? _frontImagePath;
  String? _backImagePath;
  bool isAgreed = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isFrontPicked = false;
  bool _isBackPicked = false;
  String? _selfieImagePath;

  Future<void> _pickImage({required String type}) async {
    final picker = ImagePicker();
    XFile? pickedFile;
    if (type == 'front') {
      pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _frontImagePath = pickedFile!.path;
          _isFrontPicked = true;
        });
      } else {
        showSnackbar(message: "No Image Selected", isError: true);
      }
    } else if (type == 'back') {
      pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _backImagePath = pickedFile!.path;
          _isBackPicked = true;
        });
      } else {
        showSnackbar(message: "No Image Selected", isError: true);
      }
    } else if (type == 'selfie') {
      pickedFile = await picker.pickImage(source: ImageSource.camera);
      if (pickedFile != null) {
        setState(() {
          _selfieImagePath = pickedFile!.path;
        });
      } else {
        showSnackbar(message: "No Image Captured", isError: true);
      }
    }
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      dobController.text = DateFormat('dd-MM-yyyy').format(picked);
    }
  }

  Future<void> checkUserStatusLevel() async {
    final querySnapShot = await FirebaseFirestore.instance
        .collection('globiliveUsers')
        .doc(UserManager().currentUser!.userId)
        .get();
    if (querySnapShot.exists) {
      final userData = querySnapShot.data();
      final userModel = UserModel.fromMap(userData!);
      if (userModel.level != '5') {
        showSnackbar(
          message:
              'You are not eligible to apply as a host \n Note: Required Level 5',
          isError: true,
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    checkUserStatusLevel();
  }

  @override
  Widget build(BuildContext context) {
    final user = UserManager().currentUser!;
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: AppColors.deepBlue,
        backgroundColor: AppColors.deepBlue,
        title: Text(
          'Host Application',
          style: textTheme(context).headlineSmall?.copyWith(
            color: colorScheme(context).surface,
            fontSize: 23,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            size: 24,
            color: colorScheme(context).surface,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF150A44),
              Color(0xFFF17557),
              Color(0xFF9C4BD4),
              Color(0xFF5701FF),
            ],
            stops: [0.0, 0.45, 0.75, 1.0],
          ),
        ),
        child: user.isHost!
            ? Center(
                child: Text(
                  "You are already a Host!",
                  textAlign: TextAlign.center,
                  style: textTheme(context).bodyMedium?.copyWith(
                    color: colorScheme(context).surface,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
            : SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20),
                      Text(
                        "Host Application Form",
                        style: textTheme(context).headlineSmall?.copyWith(
                          color: colorScheme(context).surface,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Enter your details below to proceed",
                        style: textTheme(context).bodyMedium?.copyWith(
                          color: colorScheme(context).surface,
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 25),
                      Text(
                        "Enter CNIC details",
                        style: textTheme(context).bodyMedium?.copyWith(
                          color: colorScheme(context).surface,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        "CNIC Number",
                        style: textTheme(context).bodyMedium?.copyWith(
                          color: colorScheme(context).surface,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      CustomTextField(
                        controller: idCardController,
                        backgroundColor: Colors.transparent,
                        borderColor: colorScheme(context).surface,
                        height: 50,
                        hintText: "xxxxxxxxxxxxx",
                        hintTextStyle: TextStyle(
                          fontSize: 18,
                          color: colorScheme(context).surface,
                        ),
                        textColor: colorScheme(context).surface,
                        textSize: 16,

                        keyboardType: TextInputType.number,

                        validator: (p0) {
                          return Validation.cnicValidation(p0);
                        },
                      ),
                      SizedBox(height: 20),
                      Text(
                        "Agency Code",
                        style: textTheme(context).bodyMedium?.copyWith(
                          color: colorScheme(context).surface,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      CustomTextField(
                        controller: agencyCodeController,
                        backgroundColor: Colors.transparent,
                        borderColor: colorScheme(context).surface,
                        height: 50,
                        hintText: "Enter Agency Code",
                        hintTextStyle: TextStyle(
                          fontSize: 15,
                          color: colorScheme(context).surface,
                        ),
                        textColor: colorScheme(context).surface,
                        textSize: 15,

                        keyboardType: TextInputType.number,

                        validator: (p0) {
                          return Validation.fieldValidation(p0, "agency Code");
                        },
                      ),
                      SizedBox(height: 20),
                      Container(
                        height: _frontImagePath != null ? 200 : 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: colorScheme(context).surface.withOpacity(.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: _frontImagePath != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  File(_frontImagePath!),
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Center(
                                child: ListTile(
                                  isThreeLine: true,
                                  minLeadingWidth: 40,
                                  leading: CachedNetworkImage(
                                    imageUrl:
                                        "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
                                    height: 55,
                                    width: 55,
                                  ),
                                  title: Text(
                                    "CNIC Front",
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          color: colorScheme(context).surface,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  subtitle: Text(
                                    "Upload a clear image\nof the front of your CNIC",
                                    maxLines: 2,
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          color: colorScheme(context).surface,
                                          fontSize: 15,
                                        ),
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: true,
                                  ),
                                  trailing: CustomElevatedButton(
                                    backgroundColor: colorScheme(
                                      context,
                                    ).tertiary,
                                    textColor: colorScheme(context).surface,
                                    height: 45,
                                    width: 90,
                                    borderColor: Colors.transparent,
                                    text: "Upload",
                                    onPressed: () {
                                      _pickImage(type: 'front');
                                    },
                                  ),
                                ),
                              ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        height: _backImagePath != null ? 200 : 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: colorScheme(context).surface.withOpacity(.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: _backImagePath != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  File(_backImagePath!),
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Center(
                                child: ListTile(
                                  isThreeLine: true,
                                  minLeadingWidth: 40,
                                  leading: CachedNetworkImage(
                                    imageUrl:
                                        "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
                                    height: 55,
                                    width: 55,
                                  ),
                                  title: Text(
                                    "CNIC Back",
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          color: colorScheme(context).surface,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  subtitle: Text(
                                    "Upload a clear image\nof the front of your CNIC",
                                    maxLines: 2,
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          color: colorScheme(context).surface,
                                          fontSize: 15,
                                        ),
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: true,
                                  ),
                                  trailing: CustomElevatedButton(
                                    backgroundColor: colorScheme(
                                      context,
                                    ).tertiary,
                                    textColor: colorScheme(context).surface,
                                    height: 45,
                                    width: 90,
                                    borderColor: Colors.transparent,
                                    text: "Upload",
                                    onPressed: () {
                                      _pickImage(type: 'back');
                                    },
                                  ),
                                ),
                              ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        height: _selfieImagePath != null ? 300 : 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: colorScheme(context).surface.withOpacity(.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: _selfieImagePath != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  File(_selfieImagePath!),
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Center(
                                child: ListTile(
                                  isThreeLine: true,
                                  minLeadingWidth: 40,
                                  leading: CachedNetworkImage(
                                    imageUrl:
                                        "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
                                    height: 55,
                                    width: 55,
                                  ),
                                  title: Text(
                                    "Selfie",
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          color: colorScheme(context).surface,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  subtitle: Text(
                                    "Capture a clear image\nof your face",
                                    maxLines: 2,
                                    style: textTheme(context).bodyMedium
                                        ?.copyWith(
                                          color: colorScheme(context).surface,
                                          fontSize: 15,
                                        ),
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: true,
                                  ),
                                  trailing: CustomElevatedButton(
                                    backgroundColor: colorScheme(
                                      context,
                                    ).tertiary,
                                    textColor: colorScheme(context).surface,
                                    height: 45,
                                    width: 90,
                                    borderColor: Colors.transparent,
                                    text: "Capture",
                                    onPressed: () {
                                      _pickImage(type: 'selfie');
                                    },
                                  ),
                                ),
                              ),
                      ),

                      SizedBox(height: 35),
                      Text(
                        "Additional Details",
                        style: textTheme(context).bodyMedium?.copyWith(
                          color: colorScheme(context).surface,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        "Full Name",
                        style: textTheme(context).bodyMedium?.copyWith(
                          color: colorScheme(context).surface,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      CustomTextField(
                        controller: nameController,
                        backgroundColor: Colors.transparent,
                        borderColor: colorScheme(context).surface,
                        height: 50,
                        hintText: "Enter Your Full Name",
                        hintTextStyle: TextStyle(
                          fontSize: 18,
                          color: colorScheme(context).surface,
                        ),
                        textColor: colorScheme(context).surface,
                        textSize: 16,

                        keyboardType: TextInputType.text,

                        validator: (p0) {
                          return Validation.fieldValidation(p0, "Full Name");
                        },
                      ),
                      SizedBox(height: 15),
                      Text(
                        "Date of Birth",
                        style: textTheme(context).bodyMedium?.copyWith(
                          color: colorScheme(context).surface,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      CustomTextField(
                        controller: dobController,
                        backgroundColor: Colors.transparent,
                        borderColor: colorScheme(context).surface,
                        height: 50,
                        suffixIcon: Icon(
                          Icons.calendar_month,
                          color: colorScheme(context).surface,
                          size: 24,
                        ),
                        readOnly: true,
                        hintText: "MM/DD/YYYY",
                        hintTextStyle: TextStyle(
                          fontSize: 18,
                          color: colorScheme(context).surface,
                        ),
                        textColor: colorScheme(context).surface,
                        textSize: 16,

                        keyboardType: TextInputType.number,

                        validator: (p0) {
                          return Validation.fieldValidation(
                            p0,
                            "Date of Birth",
                          );
                        },
                        onTap: () => selectDate(context),
                      ),
                      SizedBox(height: 15),
                      Text(
                        "Address(Optional)",
                        style: textTheme(context).bodyMedium?.copyWith(
                          color: colorScheme(context).surface,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      CustomTextField(
                        controller: addressController,
                        backgroundColor: Colors.transparent,
                        borderColor: colorScheme(context).surface,
                        height: 50,
                        hintText: "Enter Your Address",
                        hintTextStyle: TextStyle(
                          fontSize: 18,
                          color: colorScheme(context).surface,
                        ),
                        textColor: colorScheme(context).surface,
                        textSize: 16,

                        keyboardType: TextInputType.text,
                      ),
                      SizedBox(height: 25),
                      SizedBox(
                        child: Row(
                          children: [
                            Checkbox(
                              value: isAgreed,
                              onChanged: (value) {
                                setState(() {
                                  isAgreed = value ?? false;
                                });
                              },
                            ),
                            Expanded(
                              child: Text(
                                "I agree That my information \nI provided is accurate and complete",
                                style: textTheme(context).bodyMedium?.copyWith(
                                  color: colorScheme(context).surface,
                                  fontSize: 16,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                                softWrap: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 25),
                      CustomElevatedButton(
                        text: "Submit",
                        onPressed: () {
                          // validate form fields first
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            if (!(_formKey.currentState?.validate() ?? false)) {
                              showSnackbar(
                                message: 'Please Fix errors in the Form',
                                isError: true,
                              );
                              return;
                            }

                            if (!_isFrontPicked || !_isBackPicked) {
                              showSnackbar(
                                message: 'Please upload CNIC images',
                                isError: true,
                              );
                              return;
                            }

                            if (_selfieImagePath == null) {
                              showSnackbar(
                                message: 'Please capture a selfie',
                                isError: true,
                              );
                              return;
                            }

                            if (!isAgreed) {
                              showSnackbar(
                                message: 'Please agree to the terms',
                                isError: true,
                              );
                              return;
                            }
                            // All validations passed — submit the form (replace with real submit)
                            showSnackbar(
                              message: 'Application submitted',
                              isError: false,
                            );
                            Navigator.pop(context);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  @override
  void dispose() {
    idCardController.dispose();
    nameController.dispose();
    addressController.dispose();
    dobController.dispose();
    super.dispose();
  }
}
