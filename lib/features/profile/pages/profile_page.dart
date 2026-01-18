import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/shared/constants.dart';
import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../../../providers/auth_provider.dart';

/// User information display page.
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
            SizedBox(height: 30),
            Center(
              child: _buildAvatar(user?.profilePicture, 200)
            ),
            SizedBox(height: 30),
            Center(
              child: SizedBox(
                width: 400,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow(Icons.person, user?.username ?? 'Username Error'),
                    const SizedBox(height: 30),
                    _infoRow(Icons.email, user?.email ?? 'E-Mail Error'),
                    const SizedBox(height: 30),
                    _infoRow(Icons.numbers, user?.userId ?? 'ID Error'),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pushNamed('/profile/edit'),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit),
                    SizedBox(width: 5),
                    Text('Profil bearbeiten')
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
          // Main content
          SizedBox(height: 20),
          Center(
            child: _buildAvatar(user?.profilePicture, 150)
          ),
          SizedBox(height: 20),
          Center(
            child: SizedBox(
              width: 400,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow(Icons.person, user?.username ?? 'Error'),
                  const SizedBox(height: 20),
                  _infoRow(Icons.email, user?.email ?? 'Error'),
                  const SizedBox(height: 20),
                  _infoRow(Icons.numbers, user?.userId ?? 'Error'),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pushNamed('/profile/edit'),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit),
                  SizedBox(width: 5),
                  Text('Profil bearbeiten')
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Creates a new Row starting with an icon and provided text.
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

  Widget _buildAvatar(Widget? avatar, double size) {
    if (avatar == null) {
      return Text('Avatar Error');
    }
    if (avatar is Icon) {
      return ClipOval(
        child: Container(
          width: size,
          height: size,
          color: Colors.black26,
          child: Icon(
            avatar.icon,
            size: size*0.8
          ),
        ),
      );
    } else {
      return ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: avatar
        ),
      );
    }
  }
}