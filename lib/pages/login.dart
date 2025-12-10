import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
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
                            return 'Please enter your E-Mail address.';
                          }
                          final exp = RegExp(r'.*@.*\..*');
                          if (!exp.hasMatch(value)) {
                            return 'Please enter a valid E-Mail address.';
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
                        obscureText: true,
                        enableSuggestions: false,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'Password',
                          hintText: 'Enter your Password',
                          hintStyle: TextStyle(color: Colors.grey),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a Password.';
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