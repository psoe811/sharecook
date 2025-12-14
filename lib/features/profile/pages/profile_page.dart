import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

    // For desktop version
    if (nav.isDesktop) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            nav.widget,
            
            // Main content
            Expanded(
              child: Center(
                child: Text(
                  'Hallo, ich bin die "UserProfil" – ich muss noch implementiert werden.',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey[600],
                  ),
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
      body: Center(
        child: Text(
          'Hallo, ich bin die "UserProfil" – ich muss noch implementiert werden.',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w400,
            color: Colors.grey[600],
          ),
        ),
      ),
    );
  }
}