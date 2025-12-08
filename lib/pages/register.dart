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
      appBar: AppBar(title: Text(title)),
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

  final _formKey = GlobalKey<FormState>();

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
                      // ---------------- USERNAME ----------------
                      TextFormField(
                        controller: _userNameController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'Username',
                          hintText: 'Enter your Username',
                          hintStyle: TextStyle(color: Colors.grey),
                        ),
                        validator: (value) {
                          // TODO check if username is unique
                          if (value == null || value.isEmpty) {
                            return 'Please enter a Username.';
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
                          if (!RegExp(r'.*@.*\..*').hasMatch(value)) {
                            return 'Please enter a valid E-Mail address.';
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
                              _userNameController.text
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
                  'A confirmation mail was sent.\n'
                  'Please check your inbox.\n'
                  'You will be automatically logged in.',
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
