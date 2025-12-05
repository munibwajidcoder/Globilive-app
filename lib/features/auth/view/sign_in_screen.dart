import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/core/theme/colorscheme.dart';
import 'package:globilive/core/utils/share_preference_helper.dart';
import 'package:globilive/core/utils/validation.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:provider/provider.dart';
import 'package:globilive/firebase_services/providers/auth_provider.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:globilive/widgets/custom_glass_container.dart';
import 'package:globilive/widgets/custom_snackbar.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import 'package:globilive/widgets/password_textfield.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  bool obscurePassword = true;
  bool rememberMe = false;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  @override
  void initState() {
    super.initState();
    _loadRememberedCredentials();
  }

  Future<void> _loadRememberedCredentials() async {
    final remember = await SharePreferenceHelper.getRememberMe();
    final creds = await SharePreferenceHelper.getSavedCredentials();

    setState(() {
      rememberMe = remember;
      if (remember) {
        emailController.text = creds["email"] ?? '';
        passwordController.text = creds["password"] ?? '';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = textTheme(context);
    final colors = colorScheme(context);
    return Scaffold(
      backgroundColor: const Color(0xFF5701FF),
      resizeToAvoidBottomInset: true,
      body: Container(
        height: double.infinity,
        width: double.infinity,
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
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
            child: GlassContainer(
              isGradient: true,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Login",
                      style: theme.displayLarge?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: 30,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Enter your email and password to log in",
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
                    Row(
                      children: [
                        Checkbox(
                          activeColor: colors.primary,
                          value: rememberMe,
                          onChanged: (value) {
                            setState(() {
                              rememberMe = value ?? false;
                            });
                          },
                        ),
                        Text(
                          "Remember me",
                          style: theme.bodyMedium?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRouteNames.forgetPasswordScreen,
                            );
                          },
                          child: Text(
                            "Forgot Password ?",
                            style: theme.bodyMedium?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Consumer<AuthProvider>(
                      builder: (context, AuthProvider auth, _) {
                        return CustomElevatedButton(
                          text: 'Log In',
                          onPressed: auth.isLoading
                              ? null
                              : () async {
                                  final email = emailController.text.trim();
                                  final password = passwordController.text
                                      .trim();

                                  if (email.isEmpty || password.isEmpty) {
                                    showSnackbar(
                                      message:
                                          "Please fill all the fields first",
                                      isError: true,
                                    );
                                    return;
                                  }

                                  if (_formKey.currentState?.validate() !=
                                      true) {
                                    showSnackbar(
                                      message:
                                          "Please fill the fields correctly",
                                      isError: true,
                                    );
                                    return;
                                  }

                                  final result = await auth.signInWithEmail(
                                    email: emailController.text.trim(),
                                    password: passwordController.text.trim(),
                                    rememberMe: rememberMe,
                                    context: context,
                                  );
                                  if (result != null && context.mounted) {
                                    final uid = auth.currentUser!.userId;

                                    if (rememberMe) {
                                      await SharePreferenceHelper.setRememberMe(
                                        true,
                                      );
                                      await SharePreferenceHelper.saveCredentials(
                                        email: email,
                                        password: password,
                                      );
                                      await SharePreferenceHelper.setSignedIn(
                                        value: true,
                                        uid: uid,
                                      );
                                      await SharePreferenceHelper.setUserId(
                                        uid!,
                                      );
                                    } else {
                                      await SharePreferenceHelper.setRememberMe(
                                        false,
                                      );
                                      await SharePreferenceHelper.clearCredentials();
                                      await SharePreferenceHelper.setSignedIn(
                                        value: false,
                                      );
                                    }
                                    showSnackbar(
                                      message: "Login Successful",
                                      isError: false,
                                    );

                                    Navigator.pushReplacementNamed(
                                      context,
                                      AppRouteNames.bottomNavScreen,
                                    );
                                  }
                                },
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Divider(color: colorSchemeLight.surface),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            "Or login with",
                            style: theme.bodyMedium?.copyWith(
                              color: Colors.black54,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(color: colorSchemeLight.surface),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(child: buildSocialIcon(AppIcon.googleIcon)),
                        const SizedBox(width: 20),
                        Expanded(child: buildSocialIcon(AppIcon.facebookIcon)),
                      ],
                    ),
                    const SizedBox(height: 24),

                    Center(
                      child: RichText(
                        text: TextSpan(
                          text: "Don't have an account? ",
                          style: theme.bodyMedium?.copyWith(
                            color: colors.onSurface,
                          ),
                          children: [
                            WidgetSpan(child: SizedBox(width: 10)),
                            TextSpan(
                              text: "Sign Up",
                              style: theme.bodyMedium?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRouteNames.signUpScreen,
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
    );
  }

  Widget buildSocialIcon(String path) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: SvgPicture.asset(path, height: 24, width: 24),
    );
  }
}
