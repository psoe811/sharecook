import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../providers/auth_provider.dart';

/// Registration page for creating new user accounts.
class RegisterPage extends ConsumerWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    // previous and next refer to states within the provider.
    // previous is the state before and next the state after the change.
    ref.listen(authProvider, (previous, next) {
      // Same as [variable],when(...) but without the loading and error field.
      // Also not usable if you need a widget returned.
      next.whenData((auth) {
        if (auth.isAuthenticated) {
          // If the provider state changes to the user being authenticated, a replacement page gets pushed.
          // WidgetsBinding.instance.addPostFrameCallback((_) {... means the replacement gets pushed after the current build is done.
          // Without it, this would throw an exception because a new page gets built while one is already being built.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.maybePop(context);
          });
        }
        if (auth.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(auth.error.toString()),
            ),
          );
        }
      });
    });

    return Scaffold(
      appBar: AppBar(title: Text('Registrierung')),
      // [variable].when(...) is a listener to changes in the provider.
      // It automatically calls for the page to be rebuilt if changes occur.
      body: auth.when(
        // The page gets build differently depending on if the authentication mail was sent or not.
        data: (user) => user.emailSent!
          ? const _ConfirmationScreen()
          : const _RegisterForm(),
        // When the state signals loading, this gets built instead (see auth_provider).
        loading: () => const Center(child: CircularProgressIndicator()),
        // When the state encounts and reports an error, this gets built instead.
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}


class _RegisterForm extends ConsumerStatefulWidget {
  const _RegisterForm();

  @override
  ConsumerState<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends ConsumerState<_RegisterForm> {
  late TextEditingController _userNameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _repeatPasswordController;

  bool _showPassword = false;
  bool _showRepeatPassword = false;
  
  final _formKey = GlobalKey<FormState>();
  
  final Color hintStyleText = AppPalette.grey400;

  @override
  void initState() {
    super.initState();
    _userNameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _repeatPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _repeatPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Spacing variables for responsive design.
    final double hSpacing = MediaQuery.of(context).size.height * 0.02;
    final double wSpacing = MediaQuery.of(context).size.width * 0.02;
    final double maxWSpacing = MediaQuery.of(context).size.width;

    // ref.watch calls for the page to be rebuilt if the watched variable changes.
    // In this case, if the authentication information changes, the page gets rebuilt, to reflect those changes.
    final auth = ref.watch(authProvider.notifier);

    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: wSpacing * 25 < 350.0 ? maxWSpacing : wSpacing * 25,
          ),
          child: Padding(
            padding: const EdgeInsets.all(30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: hSpacing*15,
                  child: Image(
                    image: NetworkImage(isDarkTheme? "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/LogoDark10.png"
                    : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png"),
                    fit: BoxFit.fitHeight,
                  ),
                ),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // ---------------- USERNAME ----------------
                      TextFormField(
                        controller: _userNameController,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'Username',
                          hintText: 'Geben Sie Ihren Nutzernamen ein',
                          hintStyle: TextStyle(color: hintStyleText),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Bitte gib einen Nutzernamen ein';
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) {
                          if (_formKey.currentState!.validate()) {
                            auth.signUp(
                              _emailController.text,
                              _passwordController.text,
                              _userNameController.text
                            );
                          }
                        },
                      ),

                      SizedBox(height: hSpacing),

                      // ---------------- EMAIL ----------------
                      TextFormField(
                        controller: _emailController,
                        decoration:  InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'E-Mail',
                          hintText: 'Geben Sie Ihre E-Mail ein',
                          hintStyle: TextStyle(color: hintStyleText),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Bitte gib eine E-Mail ein';
                          }
                          if (!RegExp(r'.*@.*\..*').hasMatch(value)) {
                            return 'Bitte gib eine gültige E-Mail ein';
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) {
                          if (_formKey.currentState!.validate()) {
                            auth.signUp(
                              _emailController.text,
                              _passwordController.text,
                              _userNameController.text
                            );
                          }
                        },
                      ),

                      SizedBox(height: hSpacing),

                      // ---------------- PASSWORD ----------------
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _passwordController,
                              obscureText: !_showPassword,
                              enableSuggestions: false,
                              autocorrect: false,
                              decoration: InputDecoration(
                                border: const OutlineInputBorder(),
                                labelText: 'Password',
                                hintText: 'Geben Sie ein sicheres Passwort ein',
                                hintStyle: const TextStyle(color: Colors.grey),
                                suffixIcon: ExcludeFocus(
                                  child: IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _showPassword = !_showPassword;
                                      });
                                    },
                                    icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Bitte gib ein Passwort ein';
                                }
                                if (value.length < 6) {
                                  return 'Das Passwort muss mindestens 6 Zeichen lang sein';
                                }
                                if (!RegExp(r'.*[a-z].*').hasMatch(value)) {
                                  return 'Das Passwort muss mindestens einen kleinen Buchstaben enthalten';
                                }
                                if (!RegExp(r'.*[A-Z].*').hasMatch(value)) {
                                  return 'Das Passwort muss mindestens einen großen Buchstaben enthalten';
                                }
                                if (!RegExp(r'.*[0-9].*').hasMatch(value)) {
                                  return 'Das Passwort muss mindestens eine Zahl enthalten';
                                }
                                if (!RegExp(r'.*[^a-zA-Z0-9].*').hasMatch(value)) {
                                  return 'Das Passwort muss mindestens ein Sonderzeichen enthalten';
                                }
                                return null;
                              },
                              onFieldSubmitted: (_) {
                                if (_formKey.currentState!.validate()) {
                                  auth.signUp(
                                    _emailController.text,
                                    _passwordController.text,
                                    _userNameController.text
                                  );
                                }
                              },
                            ),
                          ),
                          ExcludeFocus(
                            child: PopupMenuButton(
                              icon: const Icon(Icons.info),
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  enabled: false, // damit nichts auswählbar ist
                                  child: Text(
                                    "Das Passwort braucht mindestens\n* einen Kleinbuchstaben\n* einen Großbuchstaben\n* eine Zahl\n* ein Sonderzeichen\nund muss mindestens 6 Zeichen lang sein.",
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: hSpacing),

                      // ---------------- REPEAT PASSWORD ----------------
                      TextFormField(
                        controller: _repeatPasswordController,
                        obscureText: !_showRepeatPassword,
                        enableSuggestions: false,
                        autocorrect: false,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          labelText: 'Repeat Password',
                          hintText: 'Wiederholen Sie das Passwort',
                          hintStyle: const TextStyle(color: Colors.grey),
                          suffixIcon: ExcludeFocus(
                            child: IconButton(
                              onPressed: () {
                                setState(() {
                                  _showRepeatPassword = !_showRepeatPassword;
                                });
                              },
                              icon: Icon(_showRepeatPassword ? Icons.visibility_off : Icons.visibility),
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (_passwordController.text.isNotEmpty) {
                            if (value == null || value.isEmpty) {
                              return 'Bitte wiederhole das Passwort';
                            }
                            if (value != _passwordController.text) {
                              return 'Passwörter stimmen nicht überein';
                            }
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) {
                          if (_formKey.currentState!.validate()) {
                            auth.signUp(
                              _emailController.text,
                              _passwordController.text,
                              _userNameController.text
                            );
                          }
                        },
                      ),

                      SizedBox(height: hSpacing * 2),

                      FilledButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            auth.signUp(
                              _emailController.text,
                              _passwordController.text,
                              _userNameController.text
                            );
                          }
                        },
                        child: const Text('Register'),
                      ),
                    ],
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

class _ConfirmationScreen extends ConsumerStatefulWidget {
  const _ConfirmationScreen();

  @override
  ConsumerState<_ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends ConsumerState<_ConfirmationScreen> {
  @override
  void initState() {
    super.initState();
  }
  
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double wSpacing = MediaQuery.of(context).size.width * 0.02;
    final double maxWSpacing = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: wSpacing * 25 < 350.0 ? maxWSpacing : wSpacing * 25,
          ),
          child: Padding(
            padding: const EdgeInsets.all(30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Eine Bestätigungs-Mail wurde gesendet.\n'
                  'Bitte überprüfen sie ihren Posteingang.\n'
                  'Sie werden automatisch angemeldet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
