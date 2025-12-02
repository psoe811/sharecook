import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/auth_provider.dart';
import 'dart:async';

class RegisterPage extends ConsumerWidget {
  const RegisterPage({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: auth.when(
        data: (data) => data.emailSent
          ? const _ConfirmationScreen()
          : const _RegisterForm(),
      loading: () => const Center(child: CircularProgressIndicator()),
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
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _repeatPasswordController;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _repeatPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _repeatPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double hSpacing = MediaQuery.of(context).size.height * 0.02;
    final double wSpacing = MediaQuery.of(context).size.width * 0.02;
    final double maxWSpacing = MediaQuery.of(context).size.width;

    final auth = ref.watch(authProvider.notifier);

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
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // ---------------- EMAIL ----------------
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'E-Mail',
                          hintText: 'Enter your E-Mail',
                          hintStyle: TextStyle(color: Colors.grey),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter an E-Mail address.';
                          }
                          final exp = RegExp(r'.*@.*\..*');
                          if (!exp.hasMatch(value)) {
                            return 'Please enter a valid E-Mail address.';
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) {
                          if (_formKey.currentState!.validate()) {
                            auth.signUp(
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
                        obscureText: true,
                        enableSuggestions: false,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'Password',
                          hintText: 'Enter a secure Password',
                          hintStyle: TextStyle(color: Colors.grey),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a Password.';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters long.';
                          }
                          if (!RegExp(r'.*[a-z].*').hasMatch(value)) {
                            return 'Password must contain at least one lower case letter.';
                          }
                          if (!RegExp(r'.*[A-Z].*').hasMatch(value)) {
                            return 'Password must contain at least one upper case letter.';
                          }
                          if (!RegExp(r'.*[0-9].*').hasMatch(value)) {
                            return 'Password must contain at least one digit.';
                          }
                          if (!RegExp(r'.*[^a-zA-Z0-9].*').hasMatch(value)) {
                            return 'Password must contain at least one special character.';
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) {
                          if (_formKey.currentState!.validate()) {
                            auth.signUp(
                              _emailController.text,
                              _passwordController.text,
                            );
                          }
                        },
                      ),

                      SizedBox(height: hSpacing),

                      // ---------------- REPEAT PASSWORD ----------------
                      TextFormField(
                        controller: _repeatPasswordController,
                        obscureText: true,
                        enableSuggestions: false,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'Repeat Password',
                          hintText: 'Re-enter your Password',
                          hintStyle: TextStyle(color: Colors.grey),
                        ),
                        validator: (value) {
                          if (_passwordController.text.isNotEmpty) {
                            if (value == null || value.isEmpty) {
                              return 'Please repeat the Password.';
                            }
                            if (value != _passwordController.text) {
                              return 'Passwords don\'t match.';
                            }
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) {
                          if (_formKey.currentState!.validate()) {
                            auth.signUp(
                              _emailController.text,
                              _passwordController.text,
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

    ref.listen(authProvider, (previous, next) {
      next.whenData((auth) {
        if (auth.isAuthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacementNamed(context, '/');
          });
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
                Text(
                  'Eine Bestätigungs-Mail wurde gesendet.\n'
                  'Bitte prüfe deinen Posteingang.',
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
