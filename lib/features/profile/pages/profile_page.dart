import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/shared/constants.dart';
import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../../../providers/auth_provider.dart';

class UserProfile extends ConsumerWidget {
  const UserProfile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ResponsiveNav.build(
      context,
      ref,
      "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    final user = ref.watch(authProvider.select((u) => u.value));

    // For desktop version
    if (nav.isDesktop) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            nav.widget,
            
            // Main content
            Padding(
              padding: const EdgeInsets.all(30),
              child: Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow(Icons.person, user?.username ?? 'Error'),
                    const SizedBox(height: 30),
                    _infoRow(Icons.email, user?.email ?? 'Error'),
                    const SizedBox(height: 30),
                    _infoRow(Icons.numbers, user?.userId ?? 'Error'),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // For mobile/tablet version
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          nav.widget,
          
          // Main content
          Center(
            child: Column(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: BoxBorder.all(color: Colors.black26)
                  ),
                  child: Text(
                    user?.username ?? 'Error: Username is null.',
                  ),
                ),
                SizedBox(height: 5,),
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: BoxBorder.all(color: Colors.black26)
                  ),
                  child: Text(
                    user?.email ?? 'Error: E-Mail is null.',
                  ),
                ),
                SizedBox(height: 5,),
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: BoxBorder.all(color: Colors.black26)
                  ),
                  child: Text(
                    user?.userId ?? 'Error: UserID is null.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: primaryOrange,
          ),
          child: Icon(icon),
        ),
        const SizedBox(width: 14),
        Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}