import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../providers/auth_provider.dart';

/// Login page to authenticate users.
class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: const _LoginForm(),
    );
  }
}

class _LoginForm extends ConsumerStatefulWidget {
  const _LoginForm();

  @override
  ConsumerState<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<_LoginForm> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;

  bool _showPassword = false;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Spacing variables for responsive design.
    final double hSpacing = MediaQuery.of(context).size.height * 0.02;
    final double wSpacing = MediaQuery.of(context).size.width * 0.02;
    final double maxWSpacing = MediaQuery.of(context).size.width;

    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final Color hintStyleText = AppPalette.grey400;

    final auth = ref.watch(authProvider);
    final authNotifier = ref.watch(authProvider.notifier);

    ref.listen(authProvider, (previous, next) {
      next.whenData((auth) {
        if (auth.isAuthenticated) {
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
                      // ---------------- EMAIL ----------------
                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'E-Mail',
                          hintText: 'Geben Sie Ihre E-Mail ein',
                          hintStyle: TextStyle(color: hintStyleText),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Bitte gib eine E-Mail ein';
                          }
                          final exp = RegExp(r'.*@.*\..*');
                          if (!exp.hasMatch(value)) {
                            return 'Bitte gib eine gültige E-Mail ein';
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) {
                          if (_formKey.currentState!.validate()) {
                            authNotifier.login(
                              _emailController.text,
                              _passwordController.text,
                            );
                          }
                        },
                      ),

                      SizedBox(height: hSpacing),

                      // ---------------- PASSWORD ----------------
                      TextFormField(
                        controller: _passwordController,
                        obscureText: !_showPassword,
                        enableSuggestions: false,
                        autocorrect: false,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          labelText: 'Password',
                          hintText: 'Geben Sie Ihr Passwort ein',
                          hintStyle:  TextStyle(color: hintStyleText),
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
                          return null;
                        },
                        onFieldSubmitted: (_) {
                          if (_formKey.currentState!.validate()) {
                            authNotifier.login(
                              _emailController.text,
                              _passwordController.text,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),

                SizedBox(height: hSpacing * 2),

                auth.when(
                  data: (_) => FilledButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        authNotifier.login(
                          _emailController.text,
                          _passwordController.text,
                        );
                      }
                    },
                    child: const Text('Log in'),
                  ),
                  loading: () => const CircularProgressIndicator(),
                  error: (err, stack) => Center(child: Text('Error: $err')),
                ),
              ],
            ),
          ),
        ),
      ),
    );     
  }
}