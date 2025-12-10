import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../features/homepage/home_page.dart';
import '../pages/my_homepage.dart';


class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authProvider);

    return authAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),

      error: (err, st) => Scaffold(
        body: Center(child: Text("Auth error: $err")),
      ),

      data: (authState) {
        if (authState.isAuthenticated) {
          return const HomePage();   // ← ТВОЙ новый HomePage
        } else {
          return const MyHomePage(title: "ShareCook Home Page");
          // ← КОЛЛЕГИНА главная страница с Login/Register
        }
      },
    );
  }
}

