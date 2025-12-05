import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/core/utils/share_preference_helper.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

class TermsServicesScreen extends StatefulWidget {
  const TermsServicesScreen({super.key});

  @override
  State<TermsServicesScreen> createState() => _TermsServicesScreenState();
}

class _TermsServicesScreenState extends State<TermsServicesScreen> {
  bool isChecked = false;
  Future<void> handleAgreeButton() async {
    if (!isChecked) {
      showSnackbar(
        message: "Please accept the terms and conditions to proceed.",
        isError: true,
      );
      return;
    }
    await SharePreferenceHelper.setNotFirstTime();
    Navigator.pushReplacementNamed(context, AppRouteNames.signInScreen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        title: Text(
          "Terms & Conditions",
          style: textTheme(context).headlineLarge?.copyWith(
            color: colorScheme(context).surface,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Effective Date: 10/19/2025",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Last Updated: 1/20/2025",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "Welcome to [Globi live], operated by [Globi Tech] (“we,” “our,” “us”), By accessing or using our mobile application (“App”), you agree to comply with and be bound by these Terms & Conditions. If you do not agree, please do not use the App.",
                  style: textTheme(
                    context,
                  ).titleMedium?.copyWith(color: colorScheme(context).surface),
                ),

                Divider(
                  color: colorScheme(context).surface.withOpacity(0.8),

                  thickness: 1,
                ),
                const SizedBox(height: 20),
                Text(
                  "1. Eligibility",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "You must be at least [18] years old to use this App. By using it, you confirm that you meet the minimum age and have the legal capacity to agree to these Terms.",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),
                const SizedBox(height: 20),
                Text(
                  "2. Account Registration",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "•	You must register using accurate and up-to-date information. \n•	You are responsible for maintaining the confidentiality of your account credentials. \n•	You must immediately notify us of any unauthorized use of your account.",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),
                const SizedBox(height: 20),
                Text(
                  "3. User Content",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "You may upload, post, or share videos, photos, and comments (“User Content”). By posting, you grant [Globi Tech] a non-exclusive, worldwide, royalty-free license to use and display your content for the operation and promotion of the App. \n\nHowever, you must not post content that: \n\n•	  Contains nudity, sexual content, or suggestive material \n•	  Promotes or engages in scams, fraud, or illegal activities \n•	  Harasses, bullies, or threatens any individual or group \n•	  Violates intellectual property or privacy rights \n•	  Includes hate speech, violence, or discriminatory behavior",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),
                const SizedBox(height: 15),
                Text(
                  "Warning Policy",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "•	1st Violation → Warning issued \n•	2nd Violation → Final warning \n•	3rd Violation → Permanent account deactivation \n\nRepeated or severe violations (including nudity, fraud, or scam activity) may result in immediate suspension without warning.",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),
                const SizedBox(height: 20),
                Text(
                  "4. Prohibited Activities",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "You agree not to: \n  •	Engage in any fraudulent, scam, or deceptive behavior \n  •	Post adult, obscene, or pornographic content \n  •	Impersonate others or create fake accounts \n  •	Use bots or scripts to manipulate engagement metrics \n  •	Exploit or attempt to hack the App’s security \n  •	Promote political or religious extremism",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),
                const SizedBox(height: 20),
                Text(
                  "5. In-App Purchases and Gifts",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "•	All purchases of virtual coins, gifts, or upgrades are final and non-refundable.   \n•	Prices and virtual item values may change at any time without prior notice.",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),

                const SizedBox(height: 20),
                Text(
                  "6. Account Suspension and Termination",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "We reserve the right to suspend, restrict, or terminate any account found in violation of our Terms or Community Guidelines. Accounts involved in nudity, scams, or fraud will be permanently deactivated after two warnings.",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),

                const SizedBox(height: 20),
                Text(
                  "7. Intellectual Property",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "All content, software, and materials available on the App are the property of [Globi Tech] and protected under intellectual property laws.",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),

                const SizedBox(height: 20),
                Text(
                  "8. Disclaimer and Limitation of Liability",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "The App is provided “as is” and “as available.” We are not liable for any user-generated content, loss of data, or damages resulting from misuse of the App.",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),

                const SizedBox(height: 20),
                Text(
                  "9. Changes to Terms",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "We may update these Terms at any time. Updates will be effective once posted within the App or on our website.",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),

                const SizedBox(height: 20),
                Text(
                  "10. Contact Us",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "For any questions or concerns, please contact:\n 📧 globilive777@gmail.com",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),
                const SizedBox(height: 20),
                Divider(
                  color: colorScheme(context).surface.withOpacity(0.8),
                  thickness: 1,
                ),
                Text(
                  "Privacy Policy",
                  style: textTheme(context).headlineLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Effective Date: 10/19/2025",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Last Updated: 1/20/2025",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "[Globi Live], operated by [Globi Tech], values your privacy. This Privacy Policy explains what data we collect, how we use it, and your rights regarding that data.",
                  style: textTheme(
                    context,
                  ).titleMedium?.copyWith(color: colorScheme(context).surface),
                ),

                const SizedBox(height: 15),
                Text(
                  "1. Information We Collect",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "We collect the following types of information: \n•	Account Data: Name, username, email, phone number, profile image \n•	Device Data: IP address, device type, operating system, usage logs \n•	Media Data: Videos, photos, and messages uploaded by you \n•	Transaction Data: Payment or in-app purchase information \n•	Location Data: When you enable location-based features",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),
                const SizedBox(height: 20),

                Text(
                  "2. How We Use Your Information",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "We use your information to: \n•	Operate and improve the App \n•	Personalize recommendations and content \n•	Detect and prevent fraud, scams, and security breaches \n•	Enforce our two-warning and deactivation policy for violations \n•	Communicate important updates or changes",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),
                const SizedBox(height: 20),
                Text(
                  "3. Data Sharing",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "We may share limited information with: \n•	Service providers (e.g., payment processors, hosting providers) \n•	Law enforcement agencies when required by law \n•	Analytics and security partners to improve performance and protect users \nWe never sell your personal data.",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),
                const SizedBox(height: 20),
                Text(
                  "4. Data Security",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "Your data is stored on [hosting provider e.g., AWS/Firebase] with strong encryption and access controls. Although we take every precaution, no platform can guarantee absolute security.",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),
                const SizedBox(height: 20),
                Text(
                  "5. Your Rights",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "You have the right to: \n•	Access or edit your personal data \n•	Delete your account and request data removal \n•	Opt out of certain analytics or marketing uses \nContact us at 📧 globilive777@gmail.com for requests.",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),
                const SizedBox(height: 20),
                Text(
                  "6. Children’s Privacy",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "This App is not intended for users under [18] years. If we discover such accounts, they will be removed immediately.",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),
                const SizedBox(height: 20),
                Text(
                  "7. Policy Updates",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "We may update this Privacy Policy periodically. You will be notified of significant changes within the App or by email.",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),
                const SizedBox(height: 20),
                Text(
                  "8. Contact Us",
                  style: textTheme(context).titleLarge?.copyWith(
                    color: colorScheme(context).surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "For privacy-related queries, reach out to:\n 📧 globilive777@gmail.com",
                  style: textTheme(
                    context,
                  ).titleSmall?.copyWith(color: colorScheme(context).surface),
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Theme(
                      data: Theme.of(context).copyWith(
                        checkboxTheme: CheckboxThemeData(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(2),
                          ),
                          side: WidgetStateBorderSide.resolveWith((states) {
                            if (states.contains(WidgetState.selected)) {
                              return BorderSide(color: AppColors.buttontPink);
                            }
                            return BorderSide(
                              color: AppColors.buttontPink,
                              width: 2,
                            );
                          }),
                          fillColor: WidgetStateProperty.resolveWith((states) {
                            if (states.contains(WidgetState.selected)) {
                              return AppColors.buttontPink;
                            }
                            return Colors.transparent;
                          }),
                          checkColor: WidgetStateProperty.all(
                            colorScheme(context).surface,
                          ),
                        ),
                      ),
                      child: Checkbox(
                        value: isChecked,
                        onChanged: (value) {
                          setState(() {
                            isChecked = value ?? false;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "I have read the terms and conditions",
                        style: textTheme(context).titleSmall?.copyWith(
                          color: colorScheme(context).surface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                CustomElevatedButton(
                  borderColor: AppColors.buttontPink,
                  backgroundColor: AppColors.buttontPink,
                  textColor: colorScheme(context).onSurface,
                  text: "Agree & Continue",
                  onPressed: handleAgreeButton,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
