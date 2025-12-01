import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.title});

  final String title;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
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

  Future<void> _registerWithSupaBase(String email, String pwd) async {
    await Supabase.instance.client.auth.signUp(
      email: email,
      password: pwd,
      emailRedirectTo: 'com.supabase.myapp://callback',
    );
  }

  @override
  Widget build(BuildContext context) {
    final double hSpacing = MediaQuery.of(context).size.height * 0.02;
    final double wSpacing = MediaQuery.of(context).size.width * 0.02;
    final double maxHSpacing = MediaQuery.of(context).size.height;
    final double maxWSpacing = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: wSpacing*25 < 350.0 ? maxWSpacing : wSpacing*25,
            ),
            child: Padding(
              padding: const EdgeInsets.all(30.0),
                child: Column(
                mainAxisAlignment: .center,
                children: [
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: 'E-Mail',
                            hintText: 'Enter your E-Mail',
                            hintStyle: TextStyle(color: Colors.grey),
                          ),
                          validator: (String? value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter an E-Mail address.';
                            }
                            RegExp emailExp = RegExp(r'.*@.*\..*');
                            RegExpMatch? match = emailExp.firstMatch(value);
                            if (match == null) {
                              return 'Please enter a valid E-Mail address';
                            }
                          },
                          onFieldSubmitted: (_) {
                            if (_formKey.currentState!.validate()) {
                              _registerWithSupaBase(_emailController.text, _passwordController.text);
                            }
                          },
                        ),
                        SizedBox(height: hSpacing),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          enableSuggestions: false,
                          autocorrect: false,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: 'Password',
                            hintText: 'Enter a secure Password',
                            hintStyle: TextStyle(color: Colors.grey),
                          ),
                          validator: (String? value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a Password.';
                            }
                            if (value.length < 6) {
                              return 'Password must be at least 6 characters long.';
                            }
                            String? validationWarnings;
                            RegExp lowerLetterExp = RegExp(r'.*[a-z].*');
                            RegExpMatch? match = lowerLetterExp.firstMatch(value);
                            if (match == null) {
                              validationWarnings = 'Password must contain at least one lower case letter.\n';
                            }
                            match = null;
                            RegExp upperLetterExp = RegExp(r'.*[A-Z].*');
                            match = upperLetterExp.firstMatch(value);
                            if (match == null) {
                              validationWarnings ??= '${validationWarnings}Password must contain at least one upper case letter.\n';
                            }
                            match = null;
                            RegExp digitExp = RegExp(r'.*[0-9].*');
                            match = digitExp.firstMatch(value);
                            if (match == null) {
                              validationWarnings ??= '${validationWarnings}Password must contain at least one digit.\n';
                            }
                            match = null;
                            RegExp specialCharacterExp = RegExp(r'.*[^a-zA-Z0-9].*');
                            match = specialCharacterExp.firstMatch(value);
                            if (match == null) {
                              validationWarnings ??= '${validationWarnings}Password must contain at least one special Character (eg. \$, %, &,...).';
                            }
                            return validationWarnings;
                          },
                          onFieldSubmitted: (_) {
                            if (_formKey.currentState!.validate()) {
                              _registerWithSupaBase(_emailController.text, _passwordController.text);
                            }
                          },
                        ),
                        SizedBox(height: hSpacing),
                        TextFormField(
                          controller: _repeatPasswordController,
                          obscureText: true,
                          enableSuggestions: false,
                          autocorrect: false,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: 'Repeat Password',
                            hintText: 'Re-enter your Password',
                            hintStyle: TextStyle(color: Colors.grey),
                          ),
                          validator: (String? value) {
                            if (_passwordController.text.isNotEmpty) {
                              if (value == null || value.isEmpty) {
                                return 'Please repeat the Password';
                              }
                              if (value != _passwordController.text) {
                                return 'Passwords don\'t match.';
                              }
                            }
                            return null;
                          },
                          onFieldSubmitted: (_) {
                            if (_formKey.currentState!.validate()) {
                              _registerWithSupaBase(_emailController.text, _passwordController.text);
                            }
                          },
                        ),
                        SizedBox(height: hSpacing*2),
                        FilledButton(
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              _registerWithSupaBase(_emailController.text, _passwordController.text);
                            }
                          },
                          child: const Text('Register')
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}