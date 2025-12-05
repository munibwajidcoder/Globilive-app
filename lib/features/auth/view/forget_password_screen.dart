import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/core/theme/colorscheme.dart';
import 'package:globilive/core/utils/validation.dart';
import 'package:globilive/firebase_services/providers/auth_provider.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:globilive/widgets/custom_glass_container.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import 'package:provider/provider.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  @override
  Widget build(BuildContext context) {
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
                        "Forget Password",
                        style: theme.displayLarge?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 30,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Enter Your Email sould we use to rese Password",
                        style: theme.bodyMedium?.copyWith(
                          color: colors.onSurface.withOpacity(0.6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      CustomTextField(
                        controller: emailController,
                        hintText: "Enter your email",
                        prefixIcon: Icon(
                          Icons.email_outlined,
                          color: colors.outline,
                        ),
                        validator: (value) => Validation.emailValidation(value),
                      ),
                      SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.borderGreen),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: Icon(
                            Icons.email_outlined,
                            color: colorSchemeLight.onSurface,
                            size: 30,
                          ),
                          title: Text(
                            "Email",
                            style: theme.titleMedium?.copyWith(
                              color: colors.onSurface.withOpacity(0.8),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            "A verification code will be sent to your email",
                            style: theme.labelLarge?.copyWith(
                              color: colors.onSurface.withOpacity(0.6),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Consumer<AuthProvider>(
                        builder: (context, auth, _) {
                          return CustomElevatedButton(
                            text: "Continue",
                            onPressed: () {
                              final email = emailController.text.trim();

                              if (!_formKey.currentState!.validate()) {
                                showSnackbar(
                                  message:
                                      "Please fill the email field correctly",
                                  isError: true,
                                );
                              } else {
                                auth
                                    .sendPasswordResetEmail(email: email)
                                    .then((credential) async {
                                      if (context.mounted) {
                                        showSnackbar(
                                          message:
                                              'Password reset email sent! Please check your inbox.',
                                          isError: false,
                                        );
                                        Future.delayed(
                                          const Duration(seconds: 2),
                                          () {
                                            if (context.mounted) {
                                              Navigator.pop(context);
                                            }
                                          },
                                        );
                                      }
                                    })
                                    .catchError((error) {
                                      showSnackbar(
                                        message: "Error: $error",
                                        isError: true,
                                      );
                                    });
                              }
                            },
                          );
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
