import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/core/theme/colorscheme.dart';
import 'package:globilive/core/theme/text_theme.dart';
import 'package:globilive/core/utils/app_helpers.dart';
import 'package:globilive/features/user_profile/view/preference_screen.dart';
import 'package:globilive/features/user_profile/widgets/addable_field_widget.dart';
import 'package:globilive/features/user_profile/widgets/edit_profile_header.dart';
import 'package:globilive/features/user_profile/widgets/preference_section_widget.dart';
import 'package:globilive/features/user_profile/widgets/section_chips_widget.dart';
import 'package:globilive/firebase_services/model/user_model.dart';
import 'package:globilive/firebase_services/providers/edit_profile_provider.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import 'package:provider/provider.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel userModel;
  const EditProfileScreen({super.key, required this.userModel});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late EditProfileProvider provider;
  late UserModel user;
  @override
  void initState() {
    super.initState();
    provider = Provider.of<EditProfileProvider>(context, listen: false);
    user = widget.userModel;
    provider.nameController.text = user.name ?? '';
    provider.bioController.text = user.bio ?? '';
    provider.dobController.text = user.dateOfBirth ?? '';
    provider.countryController.text = user.country ?? '';
    provider.yeahLiveIdController.text = user.yeahLiveId ?? '';
    provider.selectedInterests = List.from(user.interests ?? []);
    provider.selectedSkills = List.from(user.skills ?? []);
    provider.preferences = List.from(user.preferrences ?? []);
    provider.educationEntries = List.from(user.education ?? []);
    provider.careerEntries = List.from(user.career ?? []);
    provider.socialLinks = List.from(user.socialLinks ?? []);
    final g = user.gender;
    provider.gender = (g == 'Male' || g == 'Female' || g == 'Other') ? g : null;
    provider.coverImageUrl = user.coverPicture ?? '';
    provider.profileImageUrl = user.profilePicture ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<EditProfileProvider>(
        builder: (context, provider, child) {
          return ListView(
            padding: const EdgeInsets.all(0),
            children: [
              EditProfileHeader(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    _buildNameField('Name'),
                    const SizedBox(height: 9),
                    CustomTextField(
                      backgroundColor: AppColors.offWhite,
                      controller: provider.nameController,
                      hintText: "Enter your Name",
                      onChanged: (value) {
                        provider.name = value;
                      },
                    ),
                    const SizedBox(height: 5),
                    _buildNameField('Bio'),
                    const SizedBox(height: 5),
                    CustomTextField(
                      backgroundColor: AppColors.offWhite,
                      controller: provider.bioController,
                      hintText: "Enter your Bio",

                      onChanged: (value) {
                        provider.bio = value;
                      },
                    ),
                    const SizedBox(height: 5),
                    _buildNameField('Date of Birth'),
                    const SizedBox(height: 5),
                    CustomTextField(
                      backgroundColor: AppColors.offWhite,
                      controller: provider.dobController,
                      readOnly: true,
                      hintText: "Date of Birth",

                      onChanged: (value) {
                        provider.dateOfBirth = value;
                      },
                      onTap: () => AppHelpers.selectDate(
                        context,
                        provider.dobController,
                      ),
                    ),
                    const SizedBox(height: 5),
                    _buildNameField('Country'),
                    const SizedBox(height: 9),
                    GestureDetector(
                      onTap: () {
                        AppHelpers.selectCountry(
                          provider.countryController,
                          context,
                        );
                      },
                      child: AbsorbPointer(
                        child: CustomTextField(
                          backgroundColor: AppColors.offWhite,
                          controller: provider.countryController,
                          readOnly: true,
                          hintText: "Select Country",
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),

                    _buildNameField('YeahLive ID'),
                    const SizedBox(height: 9),
                    CustomTextField(
                      backgroundColor: AppColors.offWhite,
                      controller: provider.yeahLiveIdController,
                      hintText: "Enter your YeahLive ID",
                      maxLength: 6,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (value) {
                        provider.yeahLiveId = value;
                      },
                    ),

                    const SizedBox(height: 5),
                    _buildNameField('Gender'),
                    const SizedBox(height: 9),
                    DropdownButtonFormField<String>(
                      value: provider.gender,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: colorScheme(context).surface,
                        prefixIcon: Icon(Icons.male_outlined),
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
                      onChanged: (value) => provider.gender = value,
                    ),
                    const SizedBox(height: 5),
                    SectionWithChipsWidget(
                      title: 'Interests',
                      chips: provider.selectedInterests,
                      onAddChip: provider.addInterest,
                      onDeleteChip: provider.removeInterest,
                    ),
                    SectionWithChipsWidget(
                      title: 'Skills',
                      chips: provider.selectedSkills,
                      onAddChip: provider.addSkill,
                      onDeleteChip: provider.removeSkill,
                    ),
                    PreferenceSectionWidget(
                      subtitle: provider.preferences.isNotEmpty
                          ? provider.preferences.join(', ')
                          : 'Countries & Regions',
                      onTap: () async {
                        final updatedPrefs = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PreferenceScreen(
                              existingRegions: provider.preferences,
                            ),
                          ),
                        );

                        if (updatedPrefs != null &&
                            updatedPrefs is List<String>) {
                          provider.updatePreference(updatedPrefs);
                        }
                      },
                    ),
                    AddableFieldWidget(
                      section: 'Education',
                      onTap: () async {
                        final updatedEducation = await Navigator.pushNamed(
                          context,
                          AppRouteNames.educationScreen,
                          arguments: {
                            'educationEntries': provider.educationEntries,
                          },
                        );

                        if (updatedEducation != null &&
                            updatedEducation is List<EducationModel>) {
                          provider.setEducationEntries(updatedEducation);
                        }
                      },
                    ),

                    AddableFieldWidget(
                      section: 'Career',
                      onTap: () async {
                        final updateCareer = await Navigator.pushNamed(
                          context,
                          AppRouteNames.careerScreen,
                          arguments: {'careerEntries': provider.careerEntries},
                        );

                        if (updateCareer != null &&
                            updateCareer is List<CareerModel>) {
                          provider.setCareerEntries(updateCareer);
                        }
                      },
                    ),
                    const SizedBox(height: 32),
                    ListTile(
                      contentPadding: EdgeInsets.all(0),
                      leading: Text(
                        'Social links',
                        style: textTheme(
                          context,
                        ).titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      onTap: () async {
                        final updatedLinks = await Navigator.pushNamed(
                          context,
                          AppRouteNames.socialLinksScreen,
                          arguments: {
                            'existingLinks': {
                              for (var e in provider.socialLinks) e.name: e.url,
                            },
                          },
                        );

                        if (updatedLinks != null &&
                            updatedLinks is Map<String, String>) {
                          final linksList = updatedLinks.entries
                              .map(
                                (e) =>
                                    SocialLinkModel(name: e.key, url: e.value),
                              )
                              .toList();

                          provider.setSocialLinks(linksList);
                        }
                      },
                      trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16),
                    ),
                    if (provider.socialLinks.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: provider.socialLinks
                            .map(
                              (link) => Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${link.name}: ${link.url}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),

                    SizedBox(height: 100),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomSheet: SizedBox(
        width: double.infinity,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 22, vertical: 8),
          width: 250,
          height: 50,
          child: CustomElevatedButton(
            text: "Submit",
            onPressed: () async {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => Center(
                  child: SpinKitSpinningLines(
                    color: colorScheme(context).secondary,
                    size: 50,
                  ),
                ),
              );

              await provider.editUserProfile(user.userId!);
              await provider.clearData();

              if (!mounted) return;
              Navigator.pop(context);
              Navigator.pop(context);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNameField(String title) {
    return Align(
      alignment: Alignment.topLeft,
      child: Text(
        title,
        style: appTextTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
