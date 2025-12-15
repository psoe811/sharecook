import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:sharecook/providers/auth_provider.dart';
import 'package:sharecook/shared/widgets/app_navigation/mobile_drawer.dart';
import 'package:sharecook/shared/widgets/app_navigation/responsive_nav.dart';
import '../../my_recipes_page/widgets/image_uploader.dart';
import 'package:uuid/constants.dart';

class EditUser extends ConsumerWidget {
  const EditUser({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ResponsiveNav.build(
      context,
      ref,
      "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    final auth = ref.watch(authProvider);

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