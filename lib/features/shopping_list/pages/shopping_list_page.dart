import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';

import '../../../providers/auth_provider.dart';
import '../providers/shopping_list_provider.dart';

import '../widgets/shopping_list_header.dart';
import '../widgets/shopping_list_actions.dart';
import '../widgets/shopping_list_card.dart';
import '../widgets/shopping_list_add_form.dart';

class ShoppingListPage extends ConsumerWidget {
  const ShoppingListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ResponsiveNav.build(
      context,
      ref,
      "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    final authAsync = ref.watch(authProvider);

    Widget content;

    if (authAsync.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (authAsync.hasError ||
        !(authAsync.asData?.value.isAuthenticated ?? false)) {
      // NOT AUTHENTICATED
      content = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Bitte melde dich an, um deine Einkaufsliste zu sehen.',
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              child: const Text('Login'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              child: const Text('Registrieren'),
            ),
          ],
        ),
      );
    } else {
      // AUTHENTICATED
      content = _ShoppingListContent();
    }

    // desktop
    if (nav.isDesktop) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            nav.widget,
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 24,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1000),
                      child: content,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // mobile
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: content,
      ),
    );
  }
}

class _ShoppingListContent extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ShoppingListHeader(),
        const SizedBox(height: 16),

        ShoppingListActions(
          onClear: () {
            ref.read(shoppingListProvider.notifier).clearAll();
          },
          onShare: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Teilen kommt bald 🙂'),
              ),
            );
          },
        ),

        const SizedBox(height: 24),

        // List card
        Center(child: ShoppingListCard()),

        const SizedBox(height: 24),

        // add form
        const ShoppingListAddForm(),

        const SizedBox(height: 40),
      ],
    );
  }
}
