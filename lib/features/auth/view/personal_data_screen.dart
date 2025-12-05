import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/core/theme/colorscheme.dart';
import 'package:globilive/core/theme/text_theme.dart';
import 'package:globilive/firebase_services/providers/auth_provider.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:globilive/widgets/custom_glass_container.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:country_picker/country_picker.dart';
import 'package:provider/provider.dart';

class PersonalDataScreen extends StatefulWidget {
  const PersonalDataScreen({super.key});
  @override
  State<PersonalDataScreen> createState() => _PersonalDataScreenState();
}

class _PersonalDataScreenState extends State<PersonalDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final dobController = TextEditingController();
  final countryController = TextEditingController();
  String? selectedGender;
  File? pickedImage;

  Future<void> pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked != null) {
      setState(() {
        pickedImage = File(picked.path);
      });
    }
  }

  void showImagePickerDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.image, size: 48, color: colorSchemeLight.primary),
              const SizedBox(height: 12),
              Text(
                'Select Image Source',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: Icon(Icons.photo_library_outlined),
                label: Text("Gallery"),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 48),
                  backgroundColor: colorSchemeLight.primary,
                  foregroundColor: colorSchemeLight.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: Icon(Icons.camera_alt_outlined),
                label: Text("Camera"),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 48),
                  backgroundColor: colorSchemeLight.primary,
                  foregroundColor: colorSchemeLight.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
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

  void selectCountry() {
    showCountryPicker(
      context: context,
      showPhoneCode: false,
      countryListTheme: CountryListThemeData(
        backgroundColor: colorSchemeLight.surface,
        textStyle: TextStyle(color: colorSchemeLight.onSurface),
        inputDecoration: InputDecoration(
          labelText: 'Search',
          hintText: 'Search country',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      onSelect: (Country country) {
        countryController.text = country.name;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final theme = textTheme(context);
    final colors = colorScheme(context);
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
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
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GlassContainer(
                isGradient: true,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 30,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        "Personal Data",
                        style: theme.displayLarge?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 30,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Let Everyone know you better",
                        style: theme.bodyMedium?.copyWith(
                          color: colors.onSurface.withOpacity(0.6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      GestureDetector(
                        onTap: showImagePickerDialog,
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: colors.primary.withOpacity(0.3),
                          backgroundImage: pickedImage != null
                              ? FileImage(pickedImage!)
                              : null,
                          child: pickedImage == null
                              ? Icon(
                                  Icons.camera_alt_outlined,
                                  color: colors.primary,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 24),
                      CustomTextField(
                        controller: nameController,
                        hintText: "Enter your name",
                        prefixIcon: Icon(
                          Icons.person_outline,
                          color: colors.outline,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Name is required";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: dobController,
                        readOnly: true,
                        hintText: "Date of Birth",
                        prefixIcon: Icon(
                          Icons.calendar_today_outlined,
                          color: colors.outline,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Date of birth is required";
                          }
                          return null;
                        },
                        onTap: () => selectDate(context),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: selectCountry,
                        child: AbsorbPointer(
                          child: CustomTextField(
                            controller: countryController,
                            readOnly: true,
                            hintText: "Select Country",
                            prefixIcon: Icon(
                              Icons.public,
                              color: colors.outline,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Country is required";
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedGender,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: colorScheme(context).surface,
                          prefixIcon: Icon(
                            Icons.male_outlined,
                            color: colors.outline,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        hint: Text(
                          "Select Gender",
                          style: appTextTheme.bodyMedium?.copyWith(
                            color: colorSchemeLight.outline,
                          ),
                        ),
                        items: ['Male', 'Female', 'Other'].map((gender) {
                          return DropdownMenuItem(
                            value: gender,
                            child: Text(gender),
                          );
                        }).toList(),
                        onChanged: (value) =>
                            setState(() => selectedGender = value),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Gender is required";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      CustomElevatedButton(
                        text: "Continue",
                        onPressed: () async {
                          final name = nameController.text.trim();
                          final country = countryController.text.trim();
                          final gender = selectedGender;
                          final dateOfBirth = dobController.text.trim();
                          String uid =
                              auth.currentUser?.userId ??
                              FirebaseAuth.instance.currentUser?.uid ??
                              '';
                          if (uid.isEmpty) {
                            showSnackbar(
                              message: "Error: Could not fetch user ID",
                              isError: true,
                            );
                            return;
                          }

                          if (_formKey.currentState?.validate() != true ||
                              pickedImage == null) {
                            showSnackbar(
                              message: pickedImage == null
                                  ? "Please upload your image"
                                  : "Please fill all the fields correctly",
                              isError: true,
                            );
                            return;
                          }
                          auth
                              .updateUserProfile(
                                uid: uid,
                                name: name,
                                country: country,
                                gender: gender!,
                                dateOfBirth: dateOfBirth,
                                profileImage: pickedImage!,
                              )
                              .then((_) {
                                showSnackbar(
                                  message: "Account Created Successfully",
                                  isError: false,
                                );
                                Navigator.pushReplacementNamed(
                                  context,
                                  AppRouteNames.bottomNavScreen,
                                );
                              })
                              .catchError((error) {
                                showSnackbar(
                                  message: "Error: $error",
                                  isError: true,
                                );
                              });
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
