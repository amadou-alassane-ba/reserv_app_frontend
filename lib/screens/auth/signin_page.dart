import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reserv_app/l10n/app_localizations.dart';
import 'package:reserv_app/providers/locale_provider.dart';
import 'package:reserv_app/routes/slide_page_route.dart';
import 'package:confetti/confetti.dart';
import 'package:reserv_app/screens/reservations/reservation_calander_page.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/shake_widget.dart';
import 'signup_page.dart';
import '../welcome_page.dart';

class SigninPage extends StatefulWidget {
  const SigninPage({super.key});

  @override
  State<SigninPage> createState() => _SigninPageState();
}

class _SigninPageState extends State<SigninPage> {
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  final phoneFocus = FocusNode();
  final passwordFocus = FocusNode();

  String? phoneError, passwordError;
  bool isLoading = false, shakeForm = false;

  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    phoneFocus.dispose();
    passwordFocus.dispose();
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
                    Colors.red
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
                          loc.welcomeBack,
                          style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                        const SizedBox(height: 40),
                        CustomTextField(
                          controller: phoneController,
                          hintText: loc.phoneNumber,
                          errorText: phoneError,
                          focusNode: phoneFocus,
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) => FocusScope.of(context)
                              .requestFocus(passwordFocus),
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          controller: passwordController,
                          hintText: loc.password,
                          isPassword: true,
                          errorText: passwordError,
                          focusNode: passwordFocus,
                          textInputAction: TextInputAction.done,
                        ),
                        const SizedBox(height: 40),
                        isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Hero(
                                tag: 'signin_button',
                                child: GradientButton(
                                  text: loc.signin,
                                  onPressed: () async {
                                    setState(() {
                                      shakeForm = false;
                                      phoneError =
                                          phoneController.text.isEmpty
                                              ? loc.phoneRequired
                                              : null;
                                      passwordError =
                                          passwordController.text.isEmpty
                                              ? loc.passwordRequired
                                              : null;
                                    });

                                    if (phoneError != null ||
                                        passwordError != null) return;

                                    setState(() => isLoading = true);
                                    bool success =
                                        await authProvider.signin(
                                      phoneController.text,
                                      passwordController.text,
                                    );
                                    setState(() => isLoading = false);

                                    if (success) {
                                      _confettiController.play();
                                      Future.delayed(
                                          const Duration(seconds: 2), () {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const WelcomePage(),
                                          ),
                                        );
                                      });
                                    } else {
                                      setState(() {
                                        shakeForm = true;
                                        passwordError = loc.signinFailed;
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
                              SlidePageRoute(page: const SignupPage()),
                            );
                          },
                          child: Text(
                            loc.signupLink,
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
