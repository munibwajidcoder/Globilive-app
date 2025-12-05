import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/core/utils/validation.dart';
import 'package:provider/provider.dart';
import 'package:globilive/firebase_services/providers/auth_provider.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:globilive/widgets/custom_glass_container.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import 'package:globilive/widgets/password_textfield.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  bool obscurePassword = true;
  bool rememberMe = false;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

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
                        "Sign Up",
                        style: theme.displayLarge?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 30,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Enter your email and password to Sign Up",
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
                      const SizedBox(height: 16),
                      PasswordTextField(
                        controller: passwordController,
                        hintText: "Enter your password",
                        validator: (value) =>
                            Validation.passwordValidation(value),
                      ),
                      const SizedBox(height: 12),

                      CustomElevatedButton(
                        text: "Sign Up",
                        onPressed: auth.isLoading
                            ? null
                            : () {
                                final email = emailController.text.trim();
                                final password = passwordController.text.trim();

                                if (email.isEmpty || password.isEmpty) {
                                  showSnackbar(
                                    message: "Please fill all the fields first",
                                    isError: true,
                                  );
                                  return;
                                }

                                if (_formKey.currentState?.validate() != true) {
                                  showSnackbar(
                                    message: "Please fill the fields correctly",
                                    isError: true,
                                  );
                                  return;
                                }
                                auth
                                    .signUpWithEmail(
                                      email: email,
                                      password: password,
                                    )
                                    .then((_) async {
                                      await Future.delayed(
                                        const Duration(milliseconds: 200),
                                      );
                                      Navigator.pushReplacementNamed(
                                        context,
                                        AppRouteNames.personalDataScreen,
                                      );
                                    })
                                    .catchError((e) {
                                      showSnackbar(
                                        message: e.toString(),
                                        isError: true,
                                      );
                                    });
                              },
                      ),
                      const SizedBox(height: 20),

                      Center(
                        child: RichText(
                          text: TextSpan(
                            text: "Already have an account? ",
                            style: theme.bodyMedium?.copyWith(
                              color: colors.onSurface,
                            ),
                            children: [
                              WidgetSpan(child: SizedBox(width: 10)),
                              TextSpan(
                                text: "Sign In",
                                style: theme.bodyMedium?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    Navigator.pushReplacementNamed(
                                      context,
                                      AppRouteNames.signInScreen,
                                    );
                                  },
                              ),
                            ],
                          ),
                        ),
                      ),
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
