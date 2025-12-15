import 'package:book_tracker/models/profile.dart';
import 'package:book_tracker/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:book_tracker/pages/login_page.dart';
import 'package:book_tracker/repositories/auth_repository.dart';
import 'package:email_validator/email_validator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:book_tracker/repositories/profile_reposytory.dart';
import 'package:book_tracker/pages/main_screen.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.title});
  final String title;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final AuthRepository authRepo = AuthRepository();
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).size.height * 0.15,
              left: 40,
              right: 40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Text(
                    AppStrings.appTitle,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),

                const SizedBox(height: 100),

                Text(
                  AppStrings.registerCreateAccount,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),

                const SizedBox(height: 30),

                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: emailController,
                        decoration: InputDecoration(
                          labelText: AppStrings.emailLabel,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) return AppStrings.enterEmail;
                          if (!EmailValidator.validate(value.trim())) return AppStrings.invalidEmailFormat;
                          return null;
                        },
                      ),

                      const SizedBox(height: 25),



                      TextFormField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: AppStrings.passwordLabel,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) return AppStrings.enterPassword;
                          if (value.length < 8) return AppStrings.passwordMinLength;

                          final uppercase = RegExp(r'[A-Z]');
                          final lowercase = RegExp(r'[a-z]');
                          final digit = RegExp(r'\d');
                          final special = RegExp(r'[!@#$%^&*(),.?":{}|<>]');

                          if (!uppercase.hasMatch(value)) return AppStrings.passwordUppercase;
                          if (!lowercase.hasMatch(value)) return AppStrings.passwordLowercase;
                          if (!digit.hasMatch(value)) return AppStrings.passwordDigit;
                          if (!special.hasMatch(value)) return AppStrings.passwordSpecialChar;

                          return null;
                        },
                      ),

                      const SizedBox(height: 25),

                      TextFormField(
                        controller: confirmPasswordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: AppStrings.confirmPasswordLabel,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppStrings.confirmPasswordEmpty;
                          }
                          if (value != passwordController.text) {
                            return AppStrings.passwordsDoNotMatch;
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                TextButton(
                  onPressed: () async {
                    if (_formKey.currentState?.validate() ?? false) {
                      try {
                        setState(() => isLoading = true);
                        await authRepo.signUp(
                          email: emailController.text.trim(),
                          password: passwordController.text.trim(),
                        );

                        final user = Supabase.instance.client.auth.currentUser;
                        if (user == null) throw Exception("User creation failed");

                        final profile = ProfileCreate(
                          username: emailController.text.trim(),
                        );

                        await ProfileRepository().createProfile(profile);

                        if(!context.mounted) return;
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => const MainScreen(),
                          ),
                              (route) => false,
                        );
                      } catch (e) {
                        setState(() => isLoading = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.toString())),
                        );
                      }
                    }
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Sign up',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),

                const SizedBox(height: 20),

                Center(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginPage(title: AppStrings.registerLogin),
                        ),
                      );
                    },
                    child: RichText(
                      text: TextSpan(
                        text: AppStrings.registerAlreadyHaveAccount,
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                        children: [
                          TextSpan(
                            text: AppStrings.registerLogin,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),
          if (isLoading)
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.white,
              child: Center(
                child: CircularProgressIndicator(
                  color: Colors.orange,
                  strokeWidth: 6,
                ),
              ),
            ),
        ],
      )
    );
  }
}
