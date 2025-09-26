import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reserv_app/l10n/app_localizations.dart';
import 'package:reserv_app/providers/locale_provider.dart';
import 'package:reserv_app/routes/slide_page_route.dart';
import 'package:confetti/confetti.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/shake_widget.dart';
import '../../widgets/password_strength_indicator.dart';
import '../../widgets/custom_dropdown.dart';
import 'signin_page.dart';
import '../welcome_page.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  String? phoneError, passwordError, roleError;
  bool isLoading = false, shakeForm = false;

  late ConfettiController _confettiController;

  String? selectedRole;
  final List<String> roles = ['player', 'owner']; // you may localize later

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));

    passwordController.addListener(() {
      setState(() {}); // refresh password strength indicator
    });
  }

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Theme(
              data: Theme.of(context).copyWith(
                canvasColor: Colors.transparent,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<Locale>(
                  icon: const Icon(Icons.language, color: Colors.white),
                  items: const [
                    DropdownMenuItem(
                      value: Locale('en'),
                      child: Text("🇬🇧 English"),
                    ),
                    DropdownMenuItem(
                      value: Locale('fr'),
                      child: Text("🇫🇷 Français"),
                    ),
                  ],
                  onChanged: (locale) {
                    if (locale != null) {
                      context.read<LocaleProvider>().setLocale(locale);
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      body: AnimatedBackground(
        child: Center(
          child: SingleChildScrollView(
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  shouldLoop: false,
                  colors: const [
                    Colors.blue,
                    Colors.green,
                    Colors.orange,
                    Colors.purple,
                    Colors.red,
                  ],
                ),
                ShakeWidget(
                  shake: shakeForm,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 100),
                        Text(
                          loc.createAccount,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 40),
                        CustomTextField(
                          controller: phoneController,
                          hintText: loc.phoneNumber,
                          errorText: phoneError,
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          controller: passwordController,
                          hintText: loc.password,
                          isPassword: true,
                          errorText: passwordError,
                        ),
                        if (passwordController.text.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0, bottom: 16),
                            child: PasswordStrengthIndicator(
                              password: passwordController.text,
                            ),
                          )
                        else
                          const SizedBox(height: 16),
                        CustomDropdownOverlay(
                          items: roles,
                          value: selectedRole,
                          hint: loc.role,
                          onChanged: (value) {
                            setState(() {
                              selectedRole = value;
                              roleError = null;
                            });
                          },
                        ),
                        if (roleError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0, left: 8),
                            child: Text(
                              roleError!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        const SizedBox(height: 40),
                        isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Hero(
                                tag: 'signup_button',
                                child: GradientButton(
                                  text: loc.signup,
                                  onPressed: () async {
                                    setState(() {
                                      shakeForm = false;
                                      phoneError = phoneController.text.isEmpty
                                          ? loc.phoneRequired
                                          : null;
                                      passwordError =
                                          passwordController.text.isEmpty
                                              ? loc.passwordRequired
                                              : null;
                                      roleError = selectedRole == null
                                          ? loc.roleRequired
                                          : null;
                                    });

                                    if (phoneError != null ||
                                        passwordError != null ||
                                        roleError != null) return;

                                    setState(() => isLoading = true);
                                    bool success = await authProvider.signup(
                                      phoneController.text,
                                      passwordController.text,
                                      selectedRole!,
                                    );
                                    setState(() => isLoading = false);

                                    if (success) {
                                      _confettiController.play();
                                      Future.delayed(
                                        const Duration(seconds: 2),
                                        () {
                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const WelcomePage(),
                                            ),
                                          );
                                        },
                                      );
                                    } else {
                                      setState(() {
                                        shakeForm = true;
                                        passwordError = loc.signupFailed;
                                      });
                                    }
                                  },
                                ),
                              ),
                        const SizedBox(height: 20),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              SlidePageRoute(page: const SigninPage()),
                            );
                          },
                          child: Text(
                            loc.signinLink,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
